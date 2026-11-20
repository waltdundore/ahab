#!/bin/bash
# ==============================================================================
# Promote-to-Prod Common Functions
# ==============================================================================
# Output helpers, ref resolution, gate 1 (safe starting point) and gate 2
# (refs resolve) for scripts/promote-to-prod.sh, kept under the 200-line
# script rule. Sourced, never executed: the entry point owns the CLI,
# `set -euo pipefail`, and the exit codes.
#
# These functions read and write the entry point's globals (root, source_ref,
# target_sha, dirty_block, ...) so the promotion sequence stays one linear
# data flow rather than a chain of return-value plumbing.
# ==============================================================================

usage() {
  printf 'usage: %s [--source <ref>] [--push] [--repo <path>]\n' "${0##*/}" >&2
  printf '       source defaults to origin/dev, else origin/development\n' >&2
  printf '       dry-run by default; --push is required to mutate anything\n' >&2
}

die() { # die <exit-code> <gate-label> <line> [<line>...]
  local code="$1" gate="$2" line
  shift 2
  printf 'GATE %s — %s\n' "$gate" "$1" >&2
  shift
  for line in "$@"; do printf '  %s\n' "$line" >&2; done
  exit "$code"
}

note() { printf '%s\n' "$*"; }
warn() { printf 'WARNING: %s\n' "$*"; }
count_lines() { printf '%s\n' "$1" | grep -c . || true; }

resolve_ref() { # <ref> → prints the ref that resolves, or nothing
  local r="$1"
  if git -C "$root" rev-parse --verify --quiet "${r}^{commit}" >/dev/null 2>&1; then
    printf '%s\n' "$r"
  elif git -C "$root" rev-parse --verify --quiet "origin/${r}^{commit}" >/dev/null 2>&1; then
    printf '%s\n' "origin/$r"
  fi
}

list_remote_branches() { git -C "$root" branch -r | sed 's/^ *//' | head -40 | tr '\n' ' '; }

# ------------------------------------------------- gate 1: safe starting point
check_starting_point() {
  root="$(git -C "$repo" rev-parse --show-toplevel 2>/dev/null || true)"
  if [ -z "$root" ]; then
    die 2 "1" "not a git repository: $repo" "next: pass --repo <path> to a git work tree"
  fi

  gitdir="$(git -C "$root" rev-parse --absolute-git-dir)"
  for marker in MERGE_HEAD CHERRY_PICK_HEAD REVERT_HEAD BISECT_LOG; do
    if [ -e "$gitdir/$marker" ]; then
      die 2 "1" "a $marker operation is in progress" "next: finish or abort it, then re-run"
    fi
  done
  for redir in rebase-merge rebase-apply; do
    if [ -d "$gitdir/$redir" ]; then
      die 2 "1" "an interactive operation is in progress ($redir)" \
        "next: finish or abort it, then re-run"
    fi
  done

  # Gate 1 keys on TRACKED changes: those are what a branch switch can clobber. Untracked files are
  # a warning — a checkout cannot overwrite them unless a tracked file of the same name arrives, and
  # git refuses outright in that case. Counting `??` as dirty would deadlock --push on any scratch
  # file, including this script before it is committed.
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

  if ! git -C "$root" remote get-url origin >/dev/null 2>&1; then
    die 2 "1" "no origin remote" "next: git -C $root remote add origin <url>"
  fi
  if ! git -C "$root" ls-remote origin >/dev/null 2>&1; then
    die 2 "1" "origin is not reachable: $(git -C "$root" remote get-url origin)" \
      "next: restore access to origin, then re-run (this script never fetches)"
  fi
}

# ---------------------------------------------------- gate 2a: pick the source ref
# Each name is tried as <ref>, then as origin/<ref> — the operator types `--source dev` whether or
# not a local dev branch exists, and neither repo is required to carry one.
resolve_source_ref() {
  if [ -n "$source_ref" ]; then
    requested="$source_ref"
    source_ref="$(resolve_ref "$requested" || true)"
    if [ -z "$source_ref" ]; then
      die 2 "2" "source ref does not resolve: $requested (tried $requested and origin/$requested)" \
        "remote branches: $(list_remote_branches)" \
        "next: $0 --source <ref>"
    fi
    if [ "$source_ref" != "$requested" ]; then
      note "source: $source_ref (resolved from --source $requested)"
    fi
  else
    for cand in dev development; do
      source_ref="$(resolve_ref "$cand" || true)"
      if [ -n "$source_ref" ]; then break; fi
    done
    if [ -z "$source_ref" ]; then
      die 2 "2" "no default source: neither dev nor development resolves locally or on origin" \
        "remote branches: $(list_remote_branches)" \
        "next: $0 --source <ref>"
    fi
    note "source: $source_ref (default — override with --source <ref>)"
  fi
}

# ------------------------------------------------------ gate 2: refs resolve
resolve_promotion_refs() {
  source_sha="$(git -C "$root" rev-parse --verify --quiet "${source_ref}^{commit}" || true)"
  if [ -z "$source_sha" ]; then
    die 2 "2" "source ref does not resolve to a commit: $source_ref" \
      "next: git -C $root rev-parse --verify $source_ref; fetching is yours to run"
  fi

  target_sha="$(git -C "$root" rev-parse --verify --quiet "refs/heads/${TARGET_BRANCH}^{commit}" || true)"
  if [ -z "$target_sha" ]; then
    die 2 "2" "local branch ${TARGET_BRANCH} does not exist" \
      "next: git -C $root branch ${TARGET_BRANCH} origin/${TARGET_BRANCH}"
  fi

  repo_name="$(basename "$root")"
  origin_target="$(git -C "$root" rev-parse --verify --quiet "refs/remotes/origin/${TARGET_BRANCH}" || true)"
}
