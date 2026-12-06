#!/usr/bin/env bash
# Usage: bash tests/unit/test-campaign-fix-guards.sh
# ==============================================================================
# Regression guards for the audit-campaign fixes (tickets 24309/24310/24311/
# 24313/24315/24318).
# ==============================================================================
# Per the STANDING WORKFLOW DOCTRINE (operator ruling 2026-12-06, permanent),
# a fix is not done until a test/probe proves it with observable behavior and
# that test stays in the tree as a regression guard. These assertions lock the
# invariants established by the campaign fixes so a later change cannot silently
# regress them. Wired into `make test-unit` (and therefore CI via `make test`).
#
# Guarded fixes:
#   24309 — retired 5 zero-caller reusable workflow_call workflows
#   24310 — removed 3 broken orphaned sub-Makefiles
#   24311 — removed dead orphan scripts; inventory real rows -> .example policy
#   24313 — chrony reachable via deploy-service allowlist; mysql/chrony metadata
#   24315 — retired stale + destructive bootstrap.sh and its make target
#   24318 — public front door no longer links to private estate repos
# ==============================================================================

set -euo pipefail

# Cleanup trap — repo convention (zero-tolerance across test scripts; enforced
# by scripts/lib/audit-common.sh). This guard only reads the tree and creates
# no temporary artifacts, so the trap is a deliberate no-op kept for
# defense-in-depth and to satisfy the audit's cleanup requirement.
cleanup_on_exit() { :; }
trap cleanup_on_exit EXIT

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/test-helpers.sh
source "$SCRIPT_DIR/../lib/test-helpers.sh"

REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
cd "$REPO_ROOT"

test_failures=0

# check <desc> <command...> — pass when the command exits 0.
check() {
    local desc="$1"; shift
    if "$@" >/dev/null 2>&1; then
        print_success "$desc"
    else
        print_error "$desc"
        test_failures=$(( test_failures + 1 ))
    fi
}

# check_absent <desc> <path...> — pass when NONE of the paths exist.
check_absent() {
    local desc="$1"; shift
    local p
    for p in "$@"; do
        if [ -e "$p" ]; then
            print_error "$desc (found $p)"
            test_failures=$(( test_failures + 1 ))
            return 0
        fi
    done
    print_success "$desc"
    return 0
}

# check_present <desc> <path...> — pass when ALL of the paths exist.
check_present() {
    local desc="$1"; shift
    local p
    for p in "$@"; do
        if [ ! -e "$p" ]; then
            print_error "$desc (missing $p)"
            test_failures=$(( test_failures + 1 ))
            return 0
        fi
    done
    print_success "$desc"
    return 0
}

# check_no_match <desc> <extended-regex> <file...> — pass when NO file matches.
check_no_match() {
    local desc="$1" re="$2"; shift 2
    if grep -qE "$re" "$@" >/dev/null 2>&1; then
        print_error "$desc"
        test_failures=$(( test_failures + 1 ))
    else
        print_success "$desc"
    fi
    return 0
}

main() {
    print_section "Campaign Fix Regression Guards (24309/24310/24311/24313/24315/24318)"

    # -- 24309: dead reusable workflows stay retired -------------------------
    check_absent "24309: .github/workflows/reusable/ stays retired" \
                 .github/workflows/reusable

    # -- 24310: broken orphaned sub-Makefiles stay removed -------------------
    check_absent "24310: config/Makefile stays removed"             config/Makefile
    check_absent "24310: inventory/Makefile stays removed"          inventory/Makefile
    check_absent "24310: inventory/Makefile.client stays removed"   inventory/Makefile.client

    # -- 24311: dead orphan scripts stay removed; inventory examples-only ----
    check_absent  "24311: scripts/needs-refactoring/ stays removed"        scripts/needs-refactoring
    check_absent  "24311: scripts/setup-secrets-repository.sh stays removed" scripts/setup-secrets-repository.sh
    check_absent  "24311: inventory real rows stay out of git" \
                  inventory/dev/raspberry-pi.yml inventory/dev/rpi-test.yml
    check_present "24311: inventory .example placeholders present" \
                  inventory/dev/raspberry-pi.yml.example inventory/dev/rpi-test.yml.example

    # -- 24313: chrony reachable + role metadata present ---------------------
    check "24313: chrony in deploy-service.yml allowlist" \
          grep -q "'chrony'" playbooks/deploy-service.yml
    check_present "24313: mysql/chrony role metadata + defaults present" \
                  roles/mysql/meta/main.yml roles/chrony/meta/main.yml roles/mysql/defaults/main.yml

    # -- 24315: destructive bootstrap stays retired --------------------------
    check_absent   "24315: bootstrap.sh stays retired"          bootstrap.sh
    check_no_match "24315: no 'bootstrap:' make target remains" '^bootstrap:' Makefile

    # -- 24318: public front door does not link to private estate repos ------
    local private_link_re='\]\((\.\./|https://github\.com/waltdundore/)dundore-(homelab|dnscontrol)'
    check_no_match "24318: START_HERE.md has no private-repo links" "$private_link_re" START_HERE.md
    check_no_match "24318: README.md has no private-repo links"     "$private_link_re" README.md

    print_section "Guard Summary"
    if [ "$test_failures" -eq 0 ]; then
        print_success "All campaign-fix regression guards passed"
        return 0
    fi
    print_error "$test_failures regression guard(s) failed"
    return 1
}

main "$@"
