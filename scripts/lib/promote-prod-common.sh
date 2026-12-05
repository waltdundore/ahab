#!/usr/bin/env bash
# Usage: source scripts/lib/promote-prod-common.sh (library; sourced by promote-to-prod.sh)
# ==============================================================================
# promote-to-prod common gates (extracted from promote-to-prod.sh — ticket 313)
# ==============================================================================
# Functions are called by scripts/promote-to-prod.sh after it has parsed
# arguments and run gate 1 (safe starting point) and gate 2 (refs resolve).
# They read the caller's globals — $root, $TARGET_BRANCH, $source_ref,
# $source_sha, $target_sha, $ALLOWLIST — and share its die/note/warn helpers
# and exit codes, so behavior is identical to the pre-extraction inline code:
#   3  source is not a fast-forward of prod
#   4  submodule pin on prod would move backwards
#   5  a commit in <target>..<source> has a non-allowlisted author or committer
#   6  --push failed (merge, tag, ledger write/commit, or push)
#
# Gate 5 doctrine: the gate allowlists the AUTHOR and COMMITTER of every commit
# in <target>..<source>, not the identity running the script: `merge --ff-only`
# creates no commit, so `git config user.email` at push time says nothing about
# what reaches prod. PROMOTE_ALLOWED_EMAILS is the operator's override.
#
# Rollback doctrine: rollback is a TREE RESTORE, not a revert. Neither revert
# form works as a primitive: `git revert -m 1 <tag>` undoes the tag's own commit
# only (measured 2026-09-28: a 3-commit fast-forward left 2 of 3 commits in
# place and still exited 0); `git revert A..B` aborts when the range contains a
# merge commit (auditor A-21, 2026-09-28, on ahab's real 41edb51..c03adb6 range).
# Restoring the tree states the intent directly — one new commit that makes
# prod's tree equal the pre-promotion tree — so it needs no force, no -m, and no
# assumption about what the range held. The tag stays as the identifier only.
# ==============================================================================

# Gate 1 dirty-state probe. Keys on TRACKED changes: those are what a branch
# switch can clobber. Untracked files are a warning — a checkout cannot overwrite
# them unless a tracked file of the same name arrives, and git refuses outright
# in that case. Counting `??` as dirty would deadlock --push on any scratch file,
# including promote-to-prod.sh before it is committed.
check_dirty_state() {
dirty_block=0
tracked="$(git -C "$root" diff --stat; git -C "$root" diff --cached --stat)"
tracked_files="$(printf '%s\n' "$tracked" | awk -F'|' '/\|/ { gsub(/^ +/, "", $1); print $1 }' | tr '\n' ' ')"
untracked="$(git -C "$root" status --porcelain | sed -n 's/^?? //p')"
if [ -n "$tracked" ]; then
  dirty_block=1
  if [ "$do_push" -eq 0 ]; then
    warn "tracked changes present (${tracked_files:-see git status}) — dry-run reads only; --push would stop here"
  fi
fi
if [ -n "$untracked" ]; then
  warn "untracked files, left in place: $(printf '%s\n' "$untracked" | tr '\n' ' ')"
fi
}

# ------------------------------------------- gate 3: fast-forward only, never merge
gate3_check_fast_forward() {
if ! git -C "$root" merge-base --is-ancestor "$target_sha" "$source_sha"; then
  if git -C "$root" merge-base --is-ancestor "$source_sha" "$target_sha"; then
    die 3 "3" "${source_ref} is already contained in ${TARGET_BRANCH} — nothing to promote" \
      "source: $(git -C "$root" log -1 --format='%h %ad %s' --date=short "$source_sha")"
  fi
  printf 'GATE 3 — %s is not a fast-forward of %s; this script never merges, rebases or forces\n' \
    "$source_ref" "$TARGET_BRANCH" >&2
  gain_total="$(git -C "$root" rev-list --count "${target_sha}..${source_sha}")"
  behind_total="$(git -C "$root" rev-list --count "${source_sha}..${target_sha}")"
  printf '  to gain (%s..%s): %s total\n' "$TARGET_BRANCH" "$source_ref" "$gain_total" >&2
  git -C "$root" log --oneline "${target_sha}..${source_sha}" | head -20 >&2 || true
  if [ "$gain_total" -gt 20 ]; then
    printf '  (sample: 20 of %s)\n' "$gain_total" >&2
  fi
  printf '  %s holds that %s lacks (%s..%s): %s total\n' \
    "$TARGET_BRANCH" "$source_ref" "$source_ref" "$TARGET_BRANCH" "$behind_total" >&2
  git -C "$root" log --oneline "${source_sha}..${target_sha}" | head -20 >&2 || true
  if [ "$behind_total" -gt 20 ]; then
    printf '  (sample: 20 of %s)\n' "$behind_total" >&2
  fi
  printf '  next: git fetch origin && git log --oneline %s..%s | head\n' "$source_ref" "$TARGET_BRANCH" >&2
  exit 3
fi

count="$(git -C "$root" rev-list --count "${target_sha}..${source_sha}")"
if [ "$count" -eq 0 ]; then
  die 3 "3" "${source_ref} adds nothing to ${TARGET_BRANCH} — there is nothing to promote" \
    "both are $(git -C "$root" rev-parse --short "$source_sha")"
fi
}

# --------------------------------------------- gate 4: submodule pins never regress
# The comparison set comes from the two REFS via ls-tree, never from the index: a dirty index must
# not decide what this gate looks at. .gitmodules is not consulted either (it can be absent/stale).
gate4_check_submodule_pins() {
list_gitlinks() {
  git -C "$root" ls-tree -r "$1" \
    | awk -F'\t' '$1 ~ /^160000 commit / { split($1, f, " "); print $2, f[3] }'
}
prod_gitlinks="$(list_gitlinks "$target_sha")"
source_gitlinks="$(list_gitlinks "$source_sha")"
links="$(printf '%s\n' "$prod_gitlinks" | awk 'NF { print $1 }')"
regressions=""
while IFS= read -r path; do
  if [ -z "$path" ]; then continue; fi
  t_pin="$(printf '%s\n' "$prod_gitlinks" | awk -v p="$path" '$1 == p { print $2; exit }')"
  s_pin="$(printf '%s\n' "$source_gitlinks" | awk -v p="$path" '$1 == p { print $2; exit }')"
  if [ -n "$t_pin" ] && [ "$t_pin" = "$s_pin" ]; then continue; fi
  contained=0
  if [ -n "$t_pin" ] && [ -n "$s_pin" ] && [ -e "$root/$path/.git" ]; then
    if git -C "$root/$path" cat-file -e "$t_pin" 2>/dev/null \
       && git -C "$root/$path" cat-file -e "$s_pin" 2>/dev/null \
       && git -C "$root/$path" merge-base --is-ancestor "$t_pin" "$s_pin"; then
      contained=1
    fi
  fi
  if [ "$contained" -eq 0 ]; then
    regressions="${regressions}  ${path}: ${TARGET_BRANCH} pins ${t_pin:-<none>}, ${source_ref} pins ${s_pin:-<none>} (source does not contain the ${TARGET_BRANCH} pin)"$'\n'
  fi
done <<< "$links"
if [ -n "$regressions" ]; then
  printf 'GATE 4 — promoting %s would move a submodule pin backwards or off a known commit\n' "$source_ref" >&2
  printf '%s' "$regressions" >&2
  printf '  next: re-point %s at the %s gitlink (cherry-pick the pin commit), then re-run\n' "$source_ref" "$TARGET_BRANCH" >&2
  printf '  why: a dev->prod sync deleted the submodule pins once already (2133f7d, 3eb3c54)\n' >&2
  exit 4
fi
}

# --------------------------- gate 5: every promoted commit has an allowlisted author
gate5_check_author_allowlist() {
local DEFAULT_ALLOWED="walt@dundore.org walt@dundore.net wdundore@d701.dundore.net wdundore@localhost.localdomain"
local ALLOWLIST="${PROMOTE_ALLOWED_EMAILS:-$DEFAULT_ALLOWED}"
bad_file="$(mktemp)"
trap 'rm -f "$bad_file"' EXIT
git -C "$root" log --format='%ae%x09%ce' "${target_sha}..${source_sha}" | sort -u \
| while IFS=$'\t' read -r a c; do
    for e in "$a" "$c"; do
      if [ -n "$e" ]; then
        case " $ALLOWLIST " in
          *" $e "*) ;;
          *) printf '%s\n' "$e" ;;
        esac
      fi
    done
  done | sort -u > "$bad_file"
if [ -s "$bad_file" ]; then
  printf 'GATE 5 — a commit in %s..%s has a non-allowlisted author or committer\n' "$TARGET_BRANCH" "$source_ref" >&2
  printf '  offending addresses:\n' >&2
  sed 's/^/    /' "$bad_file" >&2
  printf '  allowlist: %s\n' "$ALLOWLIST" >&2
  printf '  commits involved:\n' >&2
  git -C "$root" log --format='    %h %ae %ce %s' "${target_sha}..${source_sha}" \
    | grep -F -f "$bad_file" >&2 || true
  printf "  next: rewrite or drop those commits; PROMOTE_ALLOWED_EMAILS is the operator's override\n" >&2
  exit 5
fi
}

# -------------------------------------------------------- gate 6: report, then maybe act
# Computes the tag/ledger/rollback plan (globals consumed by push_promotion)
# and prints the dry-run report.
prepare_promotion_plan() {
repo_name="$(basename "$root")"
origin_target="$(git -C "$root" rev-parse --verify --quiet "refs/remotes/origin/${TARGET_BRANCH}" || true)"
utc_human="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
tag_base="promote-${repo_name}-$(date -u +%Y%m%dT%H%M%SZ)"
tag="$tag_base"
tag_n=1
while git -C "$root" rev-parse --verify --quiet "refs/tags/${tag}^{commit}" >/dev/null 2>&1; do
  tag_n=$((tag_n + 1)); tag="${tag_base}-${tag_n}"
done
ledger="docs/PROMOTIONS.md"
rollback_cmd="git -C ${root} restore --source=${target_sha} --staged --worktree -- :/ && git commit -m \"rollback prod to ${target_sha}\""
actor="$(git -C "$root" config user.email || echo '<unset>')"

note "repo:    $repo_name ($root)"
note "target:  $TARGET_BRANCH $(git -C "$root" rev-parse --short "$target_sha") ${target_sha}"
if [ -n "$origin_target" ]; then
  note "origin:  origin/$TARGET_BRANCH $(git -C "$root" rev-parse --short "$origin_target")"
fi
note "source:  $source_ref $(git -C "$root" rev-parse --short "$source_sha") ${source_sha}"
note "commits: $count, identities: $(git -C "$root" log --format='%ae' "${target_sha}..${source_sha}" | sort -u | tr '\n' ' ')"
note "would tag: $tag"
note "promotes:"
git -C "$root" log --oneline "${target_sha}..${source_sha}" | sed 's/^/  /' || true
note "diff:"
git -C "$root" diff --stat "${target_sha}..${source_sha}" | sed 's/^/  /' || true
note "rollback: $rollback_cmd"
note "          (restores the whole tree in one commit; revert-to-tag would undo 1 of $count, and a range revert fails if $count contains a merge)"
}

# ------------------------------------------------------------------ --push path
push_promotion() {
if [ "$dirty_block" -eq 1 ]; then
  die 2 "1" "working tree is not clean; --push refuses to switch branches over it" \
    "tracked files: ${tracked_files}" \
    "next: commit or stash them, then re-run"
fi
note ""
note "PROMOTING $repo_name: $TARGET_BRANCH $target_sha -> $source_sha"
if ! git -C "$root" switch "$TARGET_BRANCH"; then
  die 6 "6" "could not switch to $TARGET_BRANCH" "next: resolve the worktree state, then re-run"
fi
if ! git -C "$root" merge --ff-only "$source_sha"; then
  die 6 "6" "fast-forward merge failed" "next: nothing was pushed; inspect the merge output"
fi
if ! git -C "$root" tag -a "$tag" -m "promote ${repo_name} ${source_ref} ${source_sha} (rollback: ${target_sha}..${source_sha})"; then
  die 6 "6" "could not create annotated tag $tag" "next: the ff merge already happened; tag it by hand"
fi

if [ ! -f "$root/$ledger" ]; then
  die 6 "6" "ledger $ledger is missing" "next: recreate it with its header, then re-run — nothing has been pushed"
fi
promoted_sha="$(git -C "$root" rev-parse --short HEAD)"
if ! printf '%s | %s | %s %s → %s | %s (%s) | %s | rollback: %s\n' \
  "$utc_human" "$repo_name" "$source_ref" "$(git -C "$root" rev-parse --short "$source_sha")" \
  "$promoted_sha" "$actor" "$(whoami)" "$tag" "$rollback_cmd" \
  >> "$root/$ledger"; then
  die 6 "6" "could not append to $ledger" "next: append the line by hand; the promotion is local and NOT yet pushed"
fi
if ! git -C "$root" add -- "$ledger"; then
  die 6 "6" "could not stage $ledger" "next: stage and commit it by hand, then push — nothing is pushed yet"
fi
if ! git -C "$root" commit -m "promote: ${repo_name} ${tag}"; then
  die 6 "6" "could not commit the ledger line" "next: commit $ledger by hand, then push — nothing is pushed yet"
fi
if ! git -C "$root" push origin "$TARGET_BRANCH" --follow-tags; then
  die 6 "6" "push failed after local commit" "next: push once origin is reachable, or undo locally: $rollback_cmd"
fi

note "pushed $TARGET_BRANCH to origin with the ledger line and tag $tag"
note "ledger: $ledger (one line appended and committed with the promotion)"
note "rollback: $rollback_cmd"
}
