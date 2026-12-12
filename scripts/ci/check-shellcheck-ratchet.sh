#!/usr/bin/env bash
# Shellcheck ratchet: fail ONLY on findings above .shellcheck-baseline; existing
# debt is grandfathered, new violations break the build. Pattern mirrored from
# dundore-homelab .github/workflows/hygiene.yml leg 2 (ahab audit 2026-12-12).
# Baseline format: sorted unique "file:SCcode" pairs — regenerate with
# `make shellcheck-baseline`. Syntax errors are never baselined: they always fail.
set -uo pipefail

BASELINE=".shellcheck-baseline"

if ! command -v shellcheck >/dev/null 2>&1; then
	echo "❌ shellcheck not installed — ratchet refuses to run without it (CI installs it)" >&2
	exit 1
fi

if [ ! -f "$BASELINE" ]; then
	echo "❌ $BASELINE missing — regenerate from a clean tree: make shellcheck-baseline" >&2
	exit 1
fi

raw=$(find . -name '*.sh' -type f -not -path './.git/*' -not -path './modules/*' -print0 \
	| xargs -0 -n 1 shellcheck --severity=warning --format=gcc 2>/dev/null || true)

syn=$(printf '%s\n' "$raw" | grep 'syntax error' || true)
if [ -n "$syn" ]; then
	echo "❌ shellcheck syntax errors (never baselined):" >&2
	printf '%s\n' "$syn" >&2
	exit 1
fi

cur=$(printf '%s\n' "$raw" | grep -E '\.sh:[0-9]+:[0-9]+:' \
	| awk -F: '{f=$1; if (match($0, /SC[0-9]+/)) print f":SC" substr($0, RSTART+2, RLENGTH-2)}' \
	| grep . | sort -u || true)

new=$(comm -13 <(sort "$BASELINE") <(printf '%s\n' "$cur") | grep . || true)
if [ -n "$new" ]; then
	n=$(printf '%s\n' "$new" | grep -c .)
	echo "❌ $n NEW shellcheck finding(s) above $BASELINE:" >&2
	printf '%s\n' "$new" >&2
	echo "   Fix them, or if intentional regenerate the baseline: make shellcheck-baseline" >&2
	exit 1
fi

gone=$(comm -23 <(sort "$BASELINE") <(printf '%s\n' "$cur") | grep . || true)
if [ -n "$gone" ]; then
	echo "⚠️  baseline stale: $(printf '%s\n' "$gone" | grep -c .) grandfathered finding(s) fixed —"
	echo "   debt-down is fine; shrink the baseline: make shellcheck-baseline"
fi

echo "✅ shellcheck ratchet holds: no new findings (baseline: $(grep -c . "$BASELINE") pairs)"
