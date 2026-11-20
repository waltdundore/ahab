#!/usr/bin/env bash
#
# promote-to-prod.sh — the sole mechanism for moving a source ref onto prod.
# Doctrine: docs/standards/gitops-2026-09-10.md rule 11 (Promotion).
#
# Fast-forward only. Tagged. Append-only ledger. Never merges, never rebases,
# never forces. Dry-run is the default and mutates nothing.
#
# This file is the CLI and the gate sequence; the gate implementations live in
# scripts/lib/promote-prod-{common,gates,apply}.sh (kept under the 200-line
# script rule). Exit codes and output are unchanged.
#
# Usage: promote-to-prod.sh [--source <ref>] [--push] [--repo <path>]
#   --source  ref to promote, tried as <ref> then origin/<ref>. Omit it and the source defaults to
#             dev then development (same two-step); if none resolve, exit 2 lists `git branch -r`.
#   --push    promote for real: switch, ff-merge, tag, append + commit the ledger, one push.
#             Valid on its own — the default source is resolved and every gate still runs.
#   --repo    repo to operate on (default: the repo containing this script)
#   PROMOTE_ALLOWED_EMAILS   space-separated allowlist, overrides the default
#
# Gate 5 allowlists the AUTHOR and COMMITTER of every commit in <target>..<source>,
# not the identity running the script: `merge --ff-only` creates no commit, so
# `git config user.email` at push time says nothing about what reaches prod. The
# guard stops agent-authored commits from riding into prod from now on; it cannot
# undo the four already in homelab prod history (pm@dundore.net x2,
# ahab-pm@dundore.net x2).
#
# Rollback is a TREE RESTORE, not a revert. Neither revert form works as a primitive:
#   `git revert -m 1 <tag>`   undoes the tag's own commit only — measured 2026-09-28, a 3-commit
#                             fast-forward left 2 of 3 commits in place and still exited 0.
#   `git revert A..B`         aborts when the range contains a merge commit — auditor A-21,
#                             2026-09-28, on ahab's real 41edb51..c03adb6 range (merge c03adb6).
# Restoring the tree states the intent directly — one new commit that makes prod's tree equal the
# pre-promotion tree — so it needs no force, no -m, and no assumption about what the range held.
# The tag stays as the identifier only.
#
# Exit codes
#   0  dry-run completed, or --push completed
#   2  usage / in-progress operation / unreachable origin / unresolvable ref /
#      dirty tree when --push was asked for
#   3  source is not a fast-forward of prod
#   4  submodule pin on prod would move backwards
#   5  a commit in <target>..<source> has a non-allowlisted author or committer
#   6  --push failed (merge, tag, ledger write/commit, or push)
#
# shellcheck disable=SC2034 # TARGET_BRANCH, ALLOWLIST and the parsed arguments are read by the sourced gate libraries, which shellcheck does not follow here
set -euo pipefail

TARGET_BRANCH="prod"
DEFAULT_ALLOWED="walt@dundore.org walt@dundore.net wdundore@d701.dundore.net wdundore@localhost.localdomain"
ALLOWLIST="${PROMOTE_ALLOWED_EMAILS:-$DEFAULT_ALLOWED}"

# Source the gate implementations (they read the globals above and the ones set here)
promote_lib_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib"
# shellcheck source=./lib/promote-prod-common.sh
source "$promote_lib_dir/promote-prod-common.sh"
# shellcheck source=./lib/promote-prod-gates.sh
source "$promote_lib_dir/promote-prod-gates.sh"
# shellcheck source=./lib/promote-prod-apply.sh
source "$promote_lib_dir/promote-prod-apply.sh"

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

# ------------------------------------------------------------- gate sequence
check_starting_point        # gate 1: safe starting point, clean tree, origin reachable
resolve_source_ref          # gate 2a: pick the source ref (explicit, else dev, else development)
resolve_promotion_refs      # gate 2:  source and prod both resolve to commits
check_fast_forward          # gate 3:  fast-forward only, never merge (sets count)
check_submodule_pins        # gate 4:  submodule pins never regress
check_author_allowlist      # gate 5:  every promoted commit has an allowlisted author

# -------------------------------------------------------- gate 6: report, then maybe act
prepare_promotion
report_promotion

if [ "$do_push" -eq 0 ]; then
  note ""
  note "DRY RUN — nothing was changed. Re-run with --push to promote."
  exit 0
fi

push_promotion
