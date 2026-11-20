#!/bin/bash
# ==============================================================================
# Promote-to-Prod Report and Apply
# ==============================================================================
# Gate 6 (the report, then the --push path) for scripts/promote-to-prod.sh,
# kept under the 200-line script rule. Sourced, never executed: the entry point
# owns the CLI, `set -euo pipefail`, and the exit codes.
#
# Reads the globals set by scripts/lib/promote-prod-common.sh and
# scripts/lib/promote-prod-gates.sh and sets the tag, ledger path, UTC stamp,
# rollback command, and acting identity.
# ==============================================================================

prepare_promotion() {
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
}

report_promotion() {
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
