#!/usr/bin/env bash
# Usage: bash tests/unit/test-script-tool-usage.sh
# ==============================================================================
# Property Test: Script Tool Usage Validation
# ==============================================================================
# Feature: dependency-minimization-audit
# Property 15: Script tool usage validation
#
# For any script file, all tools used should be either system tools or 
# Docker-containerized applications.
#
# Validates: Requirements 9.4
# ==============================================================================

set -euo pipefail

# Cleanup on exit (random test scripts are generated under /tmp)
cleanup_on_exit() { rm -rf "/tmp/audit-test-$$"; }
trap cleanup_on_exit EXIT

# Source test helpers
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/test-helpers.sh"

# Test configuration
readonly TEST_NAME="Script Tool Usage Validation"
readonly PROPERTY_NUMBER="15"

# System tools that are allowed (POSIX-compatible)
readonly SYSTEM_TOOLS=(
    bash sh echo cat grep sed awk cut tr sort uniq wc head tail
    find xargs test mkdir rm cp mv chmod chown ls pwd cd touch
    date sleep true false printf read expr bc tee diff patch
    tar gzip gunzip zip unzip curl wget ssh scp rsync git make
)

# Package managers that should NOT be in scripts
readonly PACKAGE_MANAGERS=(
    dnf yum apt apt-get pip pip3 npm yarn gem cargo go python
)

# Docker commands (should be wrapped in Make targets)
readonly DOCKER_COMMANDS=(
    docker docker-compose podman
)

#------------------------------------------------------------------------------
# Helper Functions
#------------------------------------------------------------------------------

is_system_tool() {
    local cmd="$1"
    for tool in "${SYSTEM_TOOLS[@]}"; do
        if [ "$cmd" = "$tool" ]; then
            return 0
        fi
    done
    return 1
}

is_package_manager() {
    local cmd="$1"
    for pm in "${PACKAGE_MANAGERS[@]}"; do
        if [ "$cmd" = "$pm" ]; then
            return 0
        fi
    done
    return 1
}

is_docker_command() {
    local cmd="$1"
    for dc in "${DOCKER_COMMANDS[@]}"; do
        if [ "$cmd" = "$dc" ]; then
            return 0
        fi
    done
    return 1
}

extract_commands_from_script() {
    local script_file="$1"

    # Extract package-manager install patterns from lines that are REAL
    # invocations. Ticket 24317 false-positive classes excluded (each was
    # verified at d882d93): comments (# ...), guidance output (echo /
    # print_* strings telling HUMANS what to install), and heredoc bodies
    # (content this script WRITES for another system — e.g.
    # nested-test-common.sh generating a disposable-VM provision script).
    # A bare invocation line still matches.
    # NOTE: the awk program is single-quoted by bash, so the single-quote
    # character is written as the octal escape \047 inside awk regexes.
    awk '
        BEGIN { in_heredoc = 0; delim = "" }
        in_heredoc {
            line = $0
            sub(/^[ \t]+/, "", line)
            if (line == delim) { in_heredoc = 0 }
            next
        }
        {
            line = $0
            stripped = line
            sub(/^[ \t]+/, "", stripped)
            if (stripped ~ /^#/) next
            if (stripped ~ /^(echo|printf|print_info|print_error|print_warning|print_success|print_debug|print_section|print_header|print_pass|print_fail|print_test)([ \t]|$)/) next
            if (index(line, "<<") > 0) {
                if (match(line, /<<-?[ \t]*["\047]?[A-Za-z_][A-Za-z0-9_]*/)) {
                    h = substr(line, RSTART, RLENGTH)
                    gsub(/<<-?/, "", h)
                    gsub(/[ \t]/, "", h)
                    gsub(/["\047]/, "", h)
                    in_heredoc = 1; delim = h
                    rest = substr(line, RSTART + RLENGTH)
                    if (rest ~ /[^ \t]/) print rest
                    next
                }
            }
            print line
        }
    ' "$script_file" 2>/dev/null | \
        grep -oE '\b(dnf|yum|apt|apt-get|pip|pip3|npm|yarn|gem|cargo|go)[ \t]+(install|get|add)\b' 2>/dev/null | \
        awk '{print $1}' | sort -u || true
}

check_script_for_violations() {
    local script_file="$1"
    local violations=0
    
    # Check for package manager calls
    local package_managers
    package_managers=$(extract_commands_from_script "$script_file")
    
    if [ -n "$package_managers" ]; then
        while IFS= read -r cmd; do
            if is_package_manager "$cmd"; then
                print_error "VIOLATION: Package manager '$cmd' found in $script_file"
                echo "  No worries — Try: vagrant status, then vagrant up if the VM is halted"
                violations=$(( violations + 1 ))
            fi
        done <<< "$package_managers"
    fi
    
    if [ $violations -gt 0 ]; then
        return 1
    fi
    return 0
}

#------------------------------------------------------------------------------
# Property Test: No Package Managers in Scripts
#------------------------------------------------------------------------------

test_property_no_package_managers() {
    print_section "Property $PROPERTY_NUMBER: Script Tool Usage Validation"
    
    print_info "Testing: Scripts should not contain package manager calls"
    echo ""
    
    local total_violations=0
    local scripts_checked=0
    
    # Find all shell scripts
    while IFS= read -r -d '' script; do
        # Skip test scripts, audit scripts (they search for patterns), and certain directories
        if [[ "$script" =~ /tests/ ]] || \
           [[ "$script" =~ /audit-dependencies\.sh ]] || \
           [[ "$script" =~ /.git/ ]] || \
           [[ "$script" =~ /.vagrant/ ]]; then
            continue
        fi
        # Skip scripts/ci/scan-dependencies.sh ONLY (ticket 24317): verified
        # CI-only (invoked solely from .github/workflows/reusable/security-
        # checks.yml; no Makefile target runs it on a host) and it bootstraps
        # its own scan tools (pip-audit, trivy) on the ephemeral runner when
        # missing — the same sanctioned pattern as test.yml's own "apt-get
        # install shellcheck" / "pip3 install ansible-lint" runner steps. The
        # no-package-manager property guards MANAGED-HOST scripts; it does not
        # apply to CI runner tooling. DELIBERATELY NARROW: the other
        # scripts/ci/*.sh (validate-security-patterns.sh, check-file-refs.sh)
        # ARE host-run via make targets (Makefile:202,277) and stay fully in
        # scope — a blanket scripts/ci/ exclusion would hide them.
        if [[ "$script" == ./scripts/ci/scan-dependencies.sh ]]; then
            continue
        fi
        
        scripts_checked=$(( scripts_checked + 1 ))
        
        if ! check_script_for_violations "$script"; then
            total_violations=$(( total_violations + 1 ))
        fi
    done < <(find . -name "*.sh" -type f -print0 2>/dev/null)
    
    echo ""
    print_info "Checked $scripts_checked scripts"
    
    if [ $total_violations -eq 0 ]; then
        print_success "Property holds: No package managers found in scripts"
        return 0
    else
        print_error "Property violated: Found $total_violations package manager calls"
        echo ""
        print_info "Fix: Remove package manager calls, use Docker containers instead"
        return 1
    fi
}

#------------------------------------------------------------------------------
# Property Test: Specific Script Validation
#------------------------------------------------------------------------------

test_bootstrap_uses_system_tools() {
    print_section "Specific Test: bootstrap.sh uses only system tools"
    
    if [ ! -f "bootstrap.sh" ]; then
        print_warning "bootstrap.sh not found, skipping"
        return 0
    fi
    
    print_info "Checking bootstrap.sh for violations..."
    echo ""
    
    if check_script_for_violations "bootstrap.sh"; then
        print_success "bootstrap.sh uses only system tools"
        return 0
    else
        print_error "bootstrap.sh contains violations"
        echo "  Try: vagrant status, then vagrant up if the VM is halted"
        return 1
    fi
}

#------------------------------------------------------------------------------
# Property Test: Random Script Generation
#------------------------------------------------------------------------------

test_property_with_random_scripts() {
    print_section "Property Test: Random Script Validation"
    
    print_info "Generating random test scripts..."
    echo ""
    
    local test_dir="/tmp/audit-test-$$"
    mkdir -p "$test_dir"
    
    local iterations=10
    local failures=0
    
    for i in $(seq 1 $iterations); do
        local script_file="$test_dir/test-script-$i.sh"
        
        # Generate random script with various patterns
        cat > "$script_file" << 'EOF'
#!/bin/bash
# Test script
echo "Hello"
grep pattern file.txt
sed 's/old/new/' file.txt
make test
EOF
        
        # Randomly add violations
        if [ $((RANDOM % 3)) -eq 0 ]; then
            echo "dnf install python3" >> "$script_file"
        fi
        
        if [ $((RANDOM % 3)) -eq 0 ]; then
            echo "pip install requests" >> "$script_file"
        fi
        
        # Check for violations
        if ! check_script_for_violations "$script_file"; then
            failures=$(( failures + 1 ))
        fi
    done
    
    # Cleanup
    rm -rf "$test_dir"
    
    echo ""
    print_info "Tested $iterations random scripts"
    
    if [ $failures -gt 0 ]; then
        print_warning "Found $failures scripts with violations (expected for random test)"
    else
        print_success "All random scripts passed"
    fi
    
    return 0
}

#------------------------------------------------------------------------------
# Main Test Execution
#------------------------------------------------------------------------------

main() {
    print_section "$TEST_NAME"
    
    local test_failures=0
    
    # Run property tests
    if ! test_property_no_package_managers; then
        test_failures=$(( test_failures + 1 ))
    fi
    
    echo ""
    
    if ! test_bootstrap_uses_system_tools; then
        test_failures=$(( test_failures + 1 ))
    fi
    
    echo ""
    
    if ! test_property_with_random_scripts; then
        test_failures=$(( test_failures + 1 ))
    fi
    
    # Summary
    echo ""
    print_section "Test Summary"
    
    if [ $test_failures -eq 0 ]; then
        print_success "All property tests passed"
        echo ""
        return 0
    else
        print_error "$test_failures property test(s) failed"
        echo "  Try: vagrant status, then vagrant up if the VM is halted"
        echo ""
        return 1
    fi
}

# Run tests
main "$@"
