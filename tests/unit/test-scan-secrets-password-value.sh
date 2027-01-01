#!/usr/bin/env bash
# ==============================================================================
# Unit Test: scan-secrets.sh Password_Value rule (ticket 24305)
# ==============================================================================
# Validates that the secret scanner fails on planted credential-shaped values
# in markdown/YAML, and still passes on the clean repository tree.
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
SCANNER="$REPO_ROOT/scripts/ci/scan-secrets.sh"

# Source test helpers
source "$SCRIPT_DIR/../lib/test-helpers.sh"
source "$SCRIPT_DIR/../lib/assertions.sh"

print_test "scan-secrets.sh Password_Value rule (ticket 24305)"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

# 1. Planted fixture: credential-shaped values in a markdown doc (the 24305
#    shape: switch tables carrying passwords) must fail the scan.
printf '| Console password | T3stFixture!9 |\n| RADIUS secret | S3cr3tPass77 |\n' > "$TMP_DIR/creds.md"

if OUT="$(bash "$SCANNER" "$TMP_DIR" 2>&1)"; then
    print_error "Scanner exited 0 on planted credential-shaped values"
    exit 1
fi
case "$OUT" in
    *Password_Value*) print_pass "Planted fixture caught by Password_Value rule" ;;
    *)
        print_error "Fixture was caught, but not by the Password_Value rule"
        exit 1
        ;;
esac

# 2. The clean repository tree must still pass (no false positives).
if ! OUT="$(bash "$SCANNER" "$REPO_ROOT" 2>&1)"; then
    print_error "Scanner failed on the repository tree (false positive):"
    echo "$OUT" | grep -B1 -A3 "Secret detected" | head -20 || true
    exit 1
fi
print_pass "Repository tree scanned clean"

print_success "Password_Value rule: fixture caught, tree clean"
