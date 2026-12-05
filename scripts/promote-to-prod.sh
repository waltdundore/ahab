#!/usr/bin/env bash
#
# promote-to-prod.sh — the sole mechanism for moving a source ref onto prod.
# Doctrine: docs/standards/gitops-2026-09-10.md rule 11 (Promotion).
#
# Fast-forward only. Tagged. Append-only ledger. Never merges, never rebases,
# never forces. Dry-run is the default and mutates nothing.
#
# Usage: promote-to-prod.sh [--source <ref>] [--push] [--repo <path>]
#   --source  ref to promote, tried as <ref> then origin/<ref>. Omit it and the source defaults to
#             dev then development (same two-step); if none resolve, exit 2 lists `git branch -r`.
#   --push    promote for real: switch, ff-merge, tag, append + commit the ledger, one push.
#             Valid on its own — the default source is resolved and every gate still runs.
#   --repo    repo to operate on (default: the repo containing this script)
#   PROMOTE_ALLOWED_EMAILS   space-separated allowlist, overrides the default
#
# Gate 5 allowlist doctrine and rollback-is-a-tree-restore rationale: see the
# header of scripts/lib/promote-prod-common.sh (where those gates now live).
#
# Exit codes
#   0  dry-run completed, or --push completed
#   2  usage / in-progress operation / unreachable origin / unresolvable ref /
#      dirty tree when --push was asked for
#   3  source is not a fast-forward of prod
#   4  submodule pin on prod would move backwards
#   5  a commit in <target>..<source> has a non-allowlisted author or committer
#   6  --push failed (merge, tag, ledger write/commit, or push)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
# shellcheck source=./lib/promote-prod-common.sh
source "$SCRIPT_DIR/lib/promote-prod-common.sh"

TARGET_BRANCH="prod"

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

# ---------------------------------------------------------------- arguments
source_ref=""
do_push=0
repo=""
while [ "$#" -gt 0 ]; do
  case "$1" in
    --source)
      if [ "$#" -lt 2 ] || [ -z "${2#-}" ]; then usage; exit 2; fi
      source_ref="$2"; shift 2 ;;
    --source=*) source_ref="${1#*=}"; shift ;;
    --push)     do_push=1; shift ;;
    --repo)
      if [ "$#" -lt 2 ] || [ -z "${2#-}" ]; then usage; exit 2; fi
      repo="$2"; shift 2 ;;
    --repo=*)   repo="${1#*=}"; shift ;;
    -h|--help)  usage; exit 0 ;;
    *) printf 'unknown argument: %s\n' "$1" >&2; usage; exit 2 ;;
  esac
done
if [ -z "$repo" ]; then
  script_dir="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
  repo="$script_dir"
fi

# ------------------------------------------------- gate 1: safe starting point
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

# Gate 1 keys on TRACKED changes (rationale: lib/promote-prod-common.sh, check_dirty_state).
check_dirty_state

if ! git -C "$root" remote get-url origin >/dev/null 2>&1; then
  die 2 "1" "no origin remote" "next: git -C $root remote add origin <url>"
fi
if ! git -C "$root" ls-remote origin >/dev/null 2>&1; then
  die 2 "1" "origin is not reachable: $(git -C "$root" remote get-url origin)" \
    "next: restore access to origin, then re-run (this script never fetches)"
fi

# ---------------------------------------------------- gate 2a: pick the source ref
# Each name is tried as <ref>, then as origin/<ref> — the operator types `--source dev` whether or
# not a local dev branch exists, and neither repo is required to carry one.
resolve_ref() { # <ref> → prints the ref that resolves, or nothing
  local r="$1"
  if git -C "$root" rev-parse --verify --quiet "${r}^{commit}" >/dev/null 2>&1; then
    printf '%s\n' "$r"
  elif git -C "$root" rev-parse --verify --quiet "origin/${r}^{commit}" >/dev/null 2>&1; then
    printf '%s\n' "origin/$r"
  fi
}
list_remote_branches() { git -C "$root" branch -r | sed 's/^ *//' | head -40 | tr '\n' ' '; }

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

# ------------------------------------------------------ gate 2: refs resolve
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


# gate 3: fast-forward only, never merge (lib/promote-prod-common.sh)
gate3_check_fast_forward

# gate 4: submodule pins never regress (lib/promote-prod-common.sh)
gate4_check_submodule_pins

# gate 5: every promoted commit has an allowlisted author (lib/promote-prod-common.sh)
gate5_check_author_allowlist

# gate 6: report, then maybe act (lib/promote-prod-common.sh)
prepare_promotion_plan

if [ "$do_push" -eq 0 ]; then
  note ""
  note "DRY RUN — nothing was changed. Re-run with --push to promote."
  exit 0
fi

# --push path (lib/promote-prod-common.sh)
push_promotion
