#!/usr/bin/env bash
# Shellcheck ratchet: fail ONLY on findings above .shellcheck-baseline; existing
# debt is grandfathered, new violations break the build. Pattern mirrored from
# dundore-homelab .github/workflows/hygiene.yml leg 2 (ahab audit 2026-12-12).
# Baseline format: sorted unique "file:SCcode" pairs — regenerate with
# `make shellcheck-baseline`. Parse failures are flagged by CHECK CODE, not
# message text: shellcheck 0.11 emits SC1072/SC1073 (never "syntax error"),
# and those codes are hard failures that can never be baselined.
set -uo pipefail

BASELINE=".shellcheck-baseline"
REGEN=0
if [ "${1:-}" = "--regen" ]; then REGEN=1; fi

if ! command -v shellcheck >/dev/null 2>&1; then
	echo "❌ shellcheck not installed — ratchet refuses to run without it (CI installs it)" >&2
	exit 1
fi

if [ "$REGEN" -eq 0 ] && [ ! -f "$BASELINE" ]; then
	echo "❌ $BASELINE missing — regenerate from a clean tree: make shellcheck-baseline" >&2
	exit 1
fi

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
	echo "❌ not a git work tree — cannot enumerate tracked scripts" >&2
	exit 1
fi

# Enumerate TRACKED scripts (git ls-files skips untracked scratch dirs);
# ':!:modules/*' keeps the old find-based scope, which excluded modules/.
mapfile -d '' files < <(git ls-files -z -- '*.sh' ':!:modules/*')
raw=""
rc=0
if [ "${#files[@]}" -gt 0 ]; then
	raw=$(shellcheck --severity=warning --format=gcc "${files[@]}" 2>/dev/null)
	rc=$?
fi

# A shellcheck crash (exit >=2 with no parseable findings) is a hard failure.
if [ "$rc" -ge 2 ] && ! printf '%s\n' "$raw" | grep -qE '\.sh:[0-9]+:[0-9]+:'; then
	echo "❌ shellcheck crashed (exit $rc, no parseable findings) — hard failure" >&2
	exit 1
fi

# Parse failures by code (SC1072/SC1073 pair) — never baselineable, either mode.
parse_fatal=$(printf '%s\n' "$raw" | grep -E 'SC(1072|1073)' || true)
if [ -n "$parse_fatal" ]; then
	echo "❌ parse error (not baselineable):" >&2
	printf '%s\n' "$parse_fatal" >&2
	exit 1
fi

cur=$(printf '%s\n' "$raw" | grep -E '\.sh:[0-9]+:[0-9]+:' \
	| awk -F: '{f=$1; if (match($0, /SC[0-9]+/)) print f":SC" substr($0, RSTART+2, RLENGTH-2)}' \
	| grep . | sort -u || true)

if [ "$REGEN" -eq 1 ]; then
	# Parse-fatal and shellcheck-internal codes are excluded from baseline output.
	# Keep the committed "./file:SCcode" format — it is shared with
	# scripts/lib/security-validation-common.sh, which greps it verbatim.
	printf '%s\n' "$cur" | grep -vE 'SC(1001|1072|1073|1090)' | grep . \
		| sed 's|^|./|' | sort -u > "$BASELINE" || true
	echo "✅ $BASELINE regenerated: $(grep -c . "$BASELINE") file:code pairs (SC1001/SC1072/SC1073/SC1090 excluded — parse errors always hard-fail)"
	exit 0
fi

# Normalize the committed "./" path prefix (git ls-files paths are unprefixed).
new=$(comm -13 <(sort "$BASELINE" | sed 's|^\./||') <(printf '%s\n' "$cur") | grep . || true)
if [ -n "$new" ]; then
	n=$(printf '%s\n' "$new" | grep -c .)
	echo "❌ $n NEW shellcheck finding(s) above $BASELINE:" >&2
	printf '%s\n' "$new" >&2
	echo "   Fix them, or if intentional regenerate the baseline: make shellcheck-baseline" >&2
	exit 1
fi

gone=$(comm -23 <(sort "$BASELINE" | sed 's|^\./||') <(printf '%s\n' "$cur") | grep . || true)
if [ -n "$gone" ]; then
	echo "⚠️  baseline stale: $(printf '%s\n' "$gone" | grep -c .) grandfathered finding(s) fixed —"
	echo "   debt-down is fine; shrink the baseline: make shellcheck-baseline"
fi

echo "✅ shellcheck ratchet holds: no new findings (baseline: $(grep -c . "$BASELINE") pairs)"
