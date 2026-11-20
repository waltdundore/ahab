#!/bin/bash
# ==============================================================================
# Promote-to-Prod Promotion Gates
# ==============================================================================
# Gate 3 (fast-forward only), gate 4 (submodule pins never regress) and gate 5
# (allowlisted author/committer) for scripts/promote-to-prod.sh, kept under the
# 200-line script rule. Sourced, never executed: the entry point owns the CLI,
# `set -euo pipefail`, and the exit codes.
#
# Reads the globals set by scripts/lib/promote-prod-common.sh (root, target_sha,
# source_sha, source_ref, TARGET_BRANCH, ALLOWLIST) and sets `count`, the number
# of commits the promotion would gain.
# ==============================================================================

# ------------------------------------------- gate 3: fast-forward only, never merge
check_fast_forward() {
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
list_gitlinks() {
  git -C "$root" ls-tree -r "$1" \
    | awk -F'\t' '$1 ~ /^160000 commit / { split($1, f, " "); print $2, f[3] }'
}

check_submodule_pins() {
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
check_author_allowlist() {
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
