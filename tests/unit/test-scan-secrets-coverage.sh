#!/usr/bin/env bash
# ==============================================================================
# Unit Test: scan-secrets.sh coverage (ticket 24429)
# ==============================================================================
# Canary fixtures for the secret scanner. Plants known-bad secrets in several
# file shapes (markdown prose, markdown table row, unquoted value, .yml,
# .conf) plus one in git history, and asserts the scanner detects every one.
# If coverage regresses — e.g. someone re-adds *.md or docs/* to
# EXCLUDE_PATTERNS, or drops the table-row detector — the canaries stop
# firing and this test fails. Also asserts placeholder-only shapes are NOT
# flagged (noise filter) and that secret values are never printed.
# Runs under `make test-unit` (tests/unit/test-*.sh) and therefore in CI.
# ==============================================================================

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
SCANNER="$REPO_ROOT/scripts/ci/scan-secrets.sh"

WORK_DIR="$(mktemp -d)"
trap 'rm -rf "$WORK_DIR"' EXIT

failures=0
pass() { echo "  ✓ $1"; }
fail() { echo "  ✗ $1"; failures=$((failures + 1)); }

if [ ! -f "$SCANNER" ]; then
    echo "❌ Scanner not found: $SCANNER"
    exit 1
fi

echo "→ scan-secrets.sh coverage canaries (ticket 24429)"

#------------------------------------------------------------------------------
# Guard: the exclusions that caused the #24305 blindness must not come back.
#------------------------------------------------------------------------------
if grep -Eq '^[[:space:]]*"\*\.md"' "$SCANNER"; then
    fail "*.md is back in EXCLUDE_PATTERNS — coverage regression"
else
    pass "*.md not in EXCLUDE_PATTERNS"
fi
if grep -Eq '^[[:space:]]*"docs/\*"' "$SCANNER"; then
    fail "docs/* is back in EXCLUDE_PATTERNS — coverage regression"
else
    pass "docs/* not in EXCLUDE_PATTERNS"
fi

#------------------------------------------------------------------------------
# Canary 1: working-tree shapes (.md prose/table/unquoted, .yml, .conf) plus a
# placeholder-only file that must NOT fire. History scan is pointed at an
# empty repo so the exit code reflects the tree scan alone.
#------------------------------------------------------------------------------
EMPTYGIT="$WORK_DIR/emptygit"
mkdir -p "$EMPTYGIT"
git -C "$EMPTYGIT" init -q 2>/dev/null

FIX="$WORK_DIR/tree"
mkdir -p "$FIX"
cat > "$FIX/plant.md" <<'EOF'
# Canary doc — fake secret shapes for ticket 24429

    password = "CanaryMdQuoted123!"

| Host | Username | Password |
|------|----------|----------|
| canary-01 | admin | CanaryTable456! |

    password: CanaryUnquoted789!
EOF
cat > "$FIX/plant.yml" <<'EOF'
db_password: "CanaryYml999!"
EOF
cat > "$FIX/plant.conf" <<'EOF'
password = CanaryConf246!
EOF
cat > "$FIX/clean.md" <<'EOF'
# Placeholder-only shapes — none of these may be flagged

| Host | Username | Password |
|------|----------|----------|
| sw-01 | admin | {{ vault_password }} |

    password: ${VAULT_PASSWORD}
    password: REPLACE_ME_SWITCH_PASSWORD
EOF

out="$(SCAN_SECRETS_GIT_ROOT="$EMPTYGIT" bash "$SCANNER" "$FIX" 2>&1)"
rc=$?

if [ $rc -ne 0 ]; then
    pass "scanner exits non-zero on canary tree"
else
    fail "scanner exited 0 on canary tree"
fi
for planted in plant.md plant.yml plant.conf; do
    if grep -q "Location: $FIX/$planted" <<< "$out"; then
        pass "detected in $planted"
    else
        fail "MISSING detection in $planted"
    fi
done
if grep -q "Markdown_Table_Credential" <<< "$out"; then
    pass "markdown table-row detection fired"
else
    fail "markdown table-row detection missing"
fi
if grep -q "Location: $FIX/clean.md" <<< "$out"; then
    fail "false positive on placeholder-only clean.md"
else
    pass "no false positive on clean.md"
fi

#------------------------------------------------------------------------------
# Canary 2: git history. Secret committed on a branch; the scanned tree is an
# empty directory, so only the history scan can catch it.
#------------------------------------------------------------------------------
HREPO="$WORK_DIR/histrepo"
EMPTYTREE="$WORK_DIR/emptytree"
mkdir -p "$HREPO" "$EMPTYTREE"
git -C "$HREPO" init -q 2>/dev/null
cat > "$HREPO/hist-secret.md" <<'EOF'
    password: "CanaryHistory135!"
EOF
git -C "$HREPO" add -A 2>/dev/null
git -C "$HREPO" -c user.email=canary@example.invalid -c user.name=canary commit -qm "canary secret (fake)" 2>/dev/null

out2="$(SCAN_SECRETS_GIT_ROOT="$HREPO" bash "$SCANNER" "$EMPTYTREE" 2>&1)"
rc2=$?

if [ $rc2 -ne 0 ]; then
    pass "scanner exits non-zero on history-only secret"
else
    fail "scanner exited 0 on history-only secret"
fi
if grep -q "git history" <<< "$out2"; then
    pass "history scan reported"
else
    fail "history scan silent"
fi
if grep -q "hist-secret.md" <<< "$out2"; then
    pass "history finding names hist-secret.md"
else
    fail "history finding missing hist-secret.md"
fi
if grep -q "CanaryHistory135" <<< "$out2"; then
    fail "secret value leaked into scanner report"
else
    pass "secret value not printed in report"
fi

#------------------------------------------------------------------------------
echo ""
if [ $failures -eq 0 ]; then
    echo "✅ scan-secrets.sh coverage canaries passed"
    exit 0
else
    echo "❌ scan-secrets.sh coverage canaries: $failures failure(s)"
    exit 1
fi