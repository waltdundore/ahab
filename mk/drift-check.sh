#!/usr/bin/env bash
# ==============================================================================
# mk/drift-check.sh — has a repo's vendored mk/common.mk drifted from ahab?
# ==============================================================================
# Usage:
#   bash mk/drift-check.sh <repo>/mk/common.mk <ahab-checkout-path> [ref]
#
# Compares the vendored copy against `git show <ref>:mk/common.mk` taken from
# the ahab checkout. If <ref> has no committed mk/common.mk (e.g. a fresh,
# uncommitted slice) it falls back to the ahab working-tree copy and says so.
#
# Exit codes: 0 = no drift, 1 = drift (diff summary on stderr), 2 = usage.
set -euo pipefail

if [ "$#" -lt 2 ] || [ "$#" -gt 3 ]; then
	echo "usage: $0 <repo>/mk/common.mk <ahab-checkout-path> [ref=HEAD]" >&2
	exit 2
fi

vendored="$1"
ahab="$2"
ref="${3:-HEAD}"

if [ ! -f "$vendored" ]; then
	echo "drift-check: no such file: $vendored" >&2
	exit 2
fi
if [ ! -d "$ahab" ]; then
	echo "drift-check: no such directory: $ahab" >&2
	exit 2
fi

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT

if git -C "$ahab" cat-file -e "$ref:mk/common.mk" 2>/dev/null; then
	git -C "$ahab" show "$ref:mk/common.mk" >"$tmp"
elif [ -f "$ahab/mk/common.mk" ]; then
	echo "note: ref '$ref' has no committed mk/common.mk; comparing against the ahab working tree instead." >&2
	cp "$ahab/mk/common.mk" "$tmp"
else
	echo "drift-check: cannot find mk/common.mk at ref '$ref' in $ahab (and no working-tree copy either)" >&2
	exit 2
fi

if cmp -s "$tmp" "$vendored"; then
	echo "OK: vendored mk/common.mk matches ahab ($ref, $(wc -l <"$tmp" | tr -d ' ') lines)."
	exit 0
fi

echo "DRIFT: $vendored differs from ahab ($ref)." >&2
diff_lines=$(diff -u --label "ahab:$ref" --label "vendored:$vendored" "$tmp" "$vendored" | wc -l | tr -d ' ')
echo "diff summary: $diff_lines lines of unified diff:" >&2
diff -u --label "ahab:$ref" --label "vendored:$vendored" "$tmp" "$vendored" >&2 || true
echo "" >&2
echo "Fix: re-vendor from ahab (cp <ahab>/mk/common.mk $vendored); never patch the copy." >&2
exit 1