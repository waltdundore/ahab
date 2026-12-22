#!/usr/bin/env bash
# Usage: bash scripts/ci/scan-secrets.sh
# ==============================================================================
# Secret Scanning Check
# ==============================================================================
# Scans for hardcoded credentials, API keys, and passwords in code.
# Scope (ticket 24429): the working tree INCLUDING *.md and docs/ (both were
# excluded, proven blind to the #24305 credentials), a git history pass over
# every branch and tag tip (the tree scan never read history), and markdown
# table-row detection (plain grep is table-blind).
# 
# Requirements: 3.1
# Property: 9 - Secret detection
# ==============================================================================

set -euo pipefail

# Get script directory for sourcing common library
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

# Source common library
# shellcheck source=../lib/common.sh
source "$PROJECT_ROOT/scripts/lib/common.sh"

# Initialize counters
init_counters

# Path to check (default to current directory)
CHECK_PATH="${1:-.}"

print_section "Secret Scanning Check"
print_info "Scanning for hardcoded secrets in: $CHECK_PATH"
echo ""

# Secret patterns to detect (name|pattern pairs)
# These patterns match common secret formats
SECRET_PATTERNS=(
    "AWS_Access_Key|AKIA[0-9A-Z]{16}"
    "AWS_Secret_Key|[Aa][Ww][Ss]_[Ss][Ee][Cc][Rr][Ee][Tt]_[Aa][Cc][Cc][Ee][Ss][Ss]_[Kk][Ee][Yy][[:space:]]*=[[:space:]]*[\"'][A-Za-z0-9/+=]{40}[\"']"
    "Generic_API_Key|[Aa][Pp][Ii][_-]?[Kk][Ee][Yy][[:space:]]*[=:][[:space:]]*[\"'][A-Za-z0-9_\-]{20,}[\"']"
    "Generic_Secret|[Ss][Ee][Cc][Rr][Ee][Tt][[:space:]]*[=:][[:space:]]*[\"'][A-Za-z0-9_\-]{20,}[\"']"
    "Auth_Credential|[Pp][Aa][Ss][Ss][Ww][Oo][Rr][Dd][[:space:]]*[=:][[:space:]]*[\"'][^\"']{8,}[\"']"
    # Ticket 24429 defect 3: unquoted values (yaml/conf/table-free forms).
    # Value must not start with a quote, ${, or {{ so env-var and template
    # references are not flagged; placeholder lines are stripped by the noise
    # filter below.
    "Auth_Credential_Unquoted|[Pp][Aa][Ss][Ss][Ww][Oo][Rr][Dd][[:space:]]*[=:][[:space:]]*[A-Za-z0-9!@#%^&*_\-][A-Za-z0-9!@#%^&*_\-]{7,}"
    # Anchor to line start: a PEM header only counts at the beginning of a
    # line (real key files), so docs that explain the header shape inline are
    # not flagged. Ticket 24429 false-positive cleanup.
    "Private_Key_Header|^-+BEGIN (RSA |DSA |EC |OPENSSH |ENCRYPTED )?PRIVATE KEY"
    "GitHub_Token|gh[pousr]_[A-Za-z0-9_]{36,}"
    "Generic_Token|[Tt][Oo][Kk][Ee][Nn][[:space:]]*[=:][[:space:]]*[\"'][A-Za-z0-9_\-]{20,}[\"']"
    "Slack_Token|xox[baprs]-[0-9]{10,13}-[0-9]{10,13}-[A-Za-z0-9]{24,}"
    "Stripe_Key|sk_live_[0-9a-zA-Z]{20,}"
    "Google_API_Key|AIza[0-9A-Za-z\-_]{35}"
    "Heroku_API_Key|[Hh][Ee][Rr][Oo][Kk][Uu].*[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}"
    "MailChimp_API_Key|[0-9a-f]{32}-us[0-9]{1,2}"
    "Twilio_API_Key|SK[0-9a-fA-F]{32}"
)

# Files to exclude from scanning
# NOTE: "*.md" and "docs/*" used to be excluded here — that exclusion was the
# proven blind spot behind #24305 / ticket 24429 (both leaked files were .md
# under docs/). Do not re-add them without a replacement that keeps docs
# covered; tests/unit/test-scan-secrets-coverage.sh fails if they come back.
EXCLUDE_PATTERNS=(
    "*.txt"
    "*.log"
    "*.json.example"
    "*.yml.template"
    "*.yaml.template"
    "*.env.example"
    "*.template"
    "*.example"
    ".git/*"
    "node_modules/*"
    "__pycache__/*"
    "*.pyc"
    "vendor/*"
    "dist/*"
    "build/*"
    "tests/*"
    "test-*"
    "*test*.sh"
    "scripts/audit-self.sh"
    "scripts/ci/*"
    "*.rst"
    "CHANGELOG*"
    "*.backup"
    "*.bak"
    "*backup*"
    "*/backup/*"
    "*/backups/*"
    "config-roles/*.yml"
    "README*"
    "*SUMMARY*"
    "*COMPLETE*"
    "*PROGRESS*"
    "*ANALYSIS*"
    "*PLAN*"
    "*STATUS*"
)

# Build find exclude arguments
FIND_EXCLUDES=()
for pattern in "${EXCLUDE_PATTERNS[@]}"; do
    FIND_EXCLUDES+=(-not -path "*/$pattern" -not -name "$pattern")
done

# Scan for secrets
print_info "Scanning for secret patterns..."
echo ""

# Find all text files (excluding binaries and excluded patterns)
while IFS= read -r -d '' file; do
    increment_check
    
    # Skip binary files (but include PEM files which are text-based)
    if file "$file" | grep -qE "text|PEM|ASCII"; then
        # Check each secret pattern
        for pattern_entry in "${SECRET_PATTERNS[@]}"; do
            pattern_name="${pattern_entry%%|*}"
            pattern="${pattern_entry#*|}"
            
            # Search for pattern in file
            while IFS=: read -r line_num match; do
                if [ -n "$line_num" ] && [ -n "$match" ]; then
                    print_error "Secret detected: $pattern_name"
                    echo "  Let's figure this out — Check: re-run this check locally via make test"
                    echo "  Location: $file:$line_num"
                    echo "  Rule Violated: Security Best Practice (No Hardcoded Secrets)"
                    echo "  Problem: Hardcoded secret found in code"
                    echo ""
                    echo "  Match preview:"
                    # Mask the actual secret value for security
                    masked_match=$(echo "$match" | sed 's/[=:][[:space:]]*["\047][^"\047]*["\047]/=***REDACTED***/g')
                    echo "    $masked_match"
                    echo ""
                    echo "  Fix:"
                    echo "    1. Remove the hardcoded secret from the file"
                    echo "    2. Store secrets in environment variables or secret management system"
                    echo "    3. Use configuration templates with .template or .example suffix"
                    echo ""
                    echo "  Example:"
                    echo "    # Bad (hardcoded)"
                    echo "    API_KEY=\"sk_live_EXAMPLE_NOT_REAL\""
                    echo ""
                    echo "    # Good (environment variable)"
                    echo "    API_KEY=\"\${API_KEY}\""
                    echo ""
                    echo "    # Good (from secret manager)"
                    echo "    API_KEY=\$(aws secretsmanager get-secret-value --secret-id my-api-key --query SecretString --output text)"
                    echo ""
                    increment_error
                fi
            done < <(grep -nE "$pattern" "$file" 2>/dev/null | grep -Ev "REPLACE_WITH|REPLACE_ME|EXAMPLE|TODO|PLACEHOLDER|your-.*-here|<.*>|secret_patterns|pattern.*=|[$][{]|[{][{]|_here|[Cc][Hh][Aa][Nn][Gg][Ee][Mm][Ee]|[Ff][Aa][Kk][Ee]|\*{4,}" || true)
        done

        # Markdown table rows: plain grep is table-blind (ticket 24429,
        # defect 3). A table header cell names the credential field; the same
        # column index in a data row then holds the secret. Detect with awk:
        # flag 8+ char values mixing letters and digits in sensitive columns.
        case "$file" in
            *.md|*.markdown)
                while IFS=: read -r line_num col_num; do
                    if [ -n "$line_num" ] && [ -n "$col_num" ]; then
                        print_error "Secret detected: Markdown_Table_Credential"
                        echo "  Let's figure this out — Check: re-run this check locally via make test"
                        echo "  Location: $file:$line_num"
                        echo "  Rule Violated: Security Best Practice (No Hardcoded Secrets)"
                        echo "  Problem: Table column headed as a credential field holds a secret-shaped value (column $col_num)"
                        echo ""
                        echo "  Fix:"
                        echo "    1. Remove the value from the table or replace it with a placeholder"
                        echo "    2. Store secrets in environment variables or a secret manager"
                        echo ""
                        increment_error
                    fi
                done < <(awk '
                    function trim(s){ gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
                    function is_placeholder(v){
                        return v ~ /REPLACE_WITH|REPLACE_ME|EXAMPLE|TODO|PLACEHOLDER|your-.*-here|<.*>|[$][{]|[{][{]|_here|[Cc][Hh][Aa][Nn][Gg][Ee][Mm][Ee]|[Ff][Aa][Kk][Ee]|\*{4,}/
                    }
                    {
                        row = $0
                        sub(/^[ \t]+/, "", row)
                        if (row !~ /^\|/) { hdr_active = 0; next }
                        n = split(row, cells, "|")
                        sep = 1
                        for (i = 1; i <= n; i++) {
                            c = trim(cells[i])
                            if (c != "" && c !~ /^:?-+:?$/) { sep = 0; break }
                        }
                        if (sep && prev != "" && prev ~ /^\|/ && !prev_sep) {
                            nh = split(prev, hcells, "|")
                            split("", sens)
                            for (i = 1; i <= nh; i++) {
                                lc = tolower(trim(hcells[i]))
                                if (lc ~ /password|passwd|pwd|secret|token|api[-_ ]?key|credential/) sens[i] = 1
                            }
                            hdr_active = 1
                            prev = row; prev_sep = sep
                            next
                        }
                        if (hdr_active && !sep) {
                            for (i = 1; i <= n; i++) {
                                if (!(i in sens)) continue
                                v = trim(cells[i])
                                if (length(v) < 8) continue
                                if (v !~ /[A-Za-z]/ || v !~ /[0-9]/) continue
                                if (is_placeholder(v)) continue
                                printf "%d:%d\n", NR, i
                            }
                        }
                        prev = row; prev_sep = sep
                    }
                ' "$file" 2>/dev/null || true)
                ;;
        esac
    fi
done < <(find "$CHECK_PATH" -type f "${FIND_EXCLUDES[@]}" -print0 2>/dev/null)

# --- Git history scan (branch + tag tips) --------------------------------
# Ticket 24429 defect 1: the working-tree scan above never reads git history.
# In a public repo a secret deleted from the tree yesterday is still
# world-readable in history today, and a tree-only scan calls that clean
# forever. This step greps every branch and tag tip with the same patterns
# and the same exclusion/noise rules.
# LIMITATION, stated plainly: branch and tag TIPS only. A secret added and
# later deleted in an intermediate commit is missed — and is still in
# history, still public; rotation is mandatory regardless of this scan.
# SCAN_SECRETS_GIT_ROOT overrides the scanned repository (used by
# tests/unit/test-scan-secrets-coverage.sh).
GIT_ROOT="${SCAN_SECRETS_GIT_ROOT:-$PROJECT_ROOT}"
print_info "Scanning git history (branch + tag tips) from: $GIT_ROOT"

if git -C "$GIT_ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    HIST_TMP="$(mktemp)"
    trap 'rm -f "$HIST_TMP"' EXIT

    # Apply the same exclusion rules as the working-tree scan; git grep
    # paths are repo-root relative, so test both the raw path and a
    # "*/"-prefixed form, plus the basename against name globs.
    is_excluded_history_path() {
        local p="$1" b pat
        b="${p##*/}"
        for pat in "${EXCLUDE_PATTERNS[@]}"; do
            # shellcheck disable=SC2254
            case "$p" in
                $pat|*/$pat) return 0 ;;
            esac
            # shellcheck disable=SC2254
            case "$b" in
                $pat) return 0 ;;
            esac
        done
        return 1
    }

    while read -r oid refname; do
        [ -n "$oid" ] || continue
        for pattern_entry in "${SECRET_PATTERNS[@]}"; do
            pattern_name="${pattern_entry%%|*}"
            pattern="${pattern_entry#*|}"
            while IFS= read -r hit; do
                [ -n "$hit" ] || continue
                # hit format: <oid>:<path>:<line>:<content>
                hit="${hit#"$oid":}"
                hit_path="${hit%%:*}"
                hit_rest="${hit#*:}"
                hit_line="${hit_rest%%:*}"
                case "$hit_line" in
                    (""|*[!0-9]*) continue ;;
                esac
                if is_excluded_history_path "$hit_path"; then
                    continue
                fi
                # Same placeholder/noise filter as the working-tree scan.
                if grep -Eq "REPLACE_WITH|REPLACE_ME|EXAMPLE|TODO|PLACEHOLDER|your-.*-here|<.*>|secret_patterns|pattern.*=|[$][{]|[{][{]|_here|[Cc][Hh][Aa][Nn][Gg][Ee][Mm][Ee]|[Ff][Aa][Kk][Ee]|\*{4,}" <<< "$hit"; then
                    continue
                fi
                printf '%s:%s|%s|%s\n' "$hit_path" "$hit_line" "$refname" "$pattern_name" >> "$HIST_TMP"
            done < <(git -C "$GIT_ROOT" grep -IinE "$pattern" "$oid" 2>/dev/null || true)
        done
    done < <(git -C "$GIT_ROOT" for-each-ref --format='%(objectname) %(refname)' refs/heads refs/tags)

    # One finding per path:line — the same secret on several refs is one
    # leak, not many. Values are never printed.
    while IFS='|' read -r key ref_label rule_name; do
        [ -n "$key" ] || continue
        print_error "Secret detected (git history): $rule_name"
        echo "  Check: re-run this check locally via make test"
        echo "  Location: $ref_label -> $key"
        echo "  Rule Violated: Security Best Practice (No Hardcoded Secrets)"
        echo "  Problem: Secret-shaped value found in git history. If this repository is public, treat the value as leaked: rotate it and record the exposure."
        echo "  Note: branch/tag tip scan only; intermediate commits are not covered."
        echo ""
        increment_error
    done < <(sort -u -t'|' -k1,1 "$HIST_TMP" 2>/dev/null || true)
else
    print_info "Not a git work tree at $GIT_ROOT — history scan skipped"
fi

# Additional check for common secret file names
print_info "Checking for common secret file names..."
echo ""

COMMON_SECRET_FILES=(
    ".env"
    "secrets.yml"
    "secrets.yaml"
    "credentials.yml"
    "credentials.yaml"
    "api-keys.yml"
    "api-keys.yaml"
    ".aws/credentials"
    ".ssh/id_rsa"
    ".ssh/id_dsa"
    ".ssh/id_ecdsa"
    ".ssh/id_ed25519"
)

for secret_file in "${COMMON_SECRET_FILES[@]}"; do
    if [ -f "$CHECK_PATH/$secret_file" ]; then
        # Check if it's a template or example
        if [[ ! "$secret_file" =~ \.(template|example)$ ]]; then
            increment_check
            print_error "Secret file found: $CHECK_PATH/$secret_file"
            echo "  Check: re-run this check locally via make test"
            echo "  Rule Violated: Security Best Practice (No Secret Files in Repository)"
            echo "  Problem: Common secret file name detected"
            echo "  Fix: Remove file and add to .gitignore"
            echo ""
            echo "  Steps:"
            echo "    1. git rm --cached $secret_file"
            echo "    2. echo '$secret_file' >> .gitignore"
            echo "    3. Create ${secret_file}.template with placeholder values"
            echo ""
            increment_error
        fi
    fi
done

# Print summary
print_summary "Secret Scanning Check"
exit_code=$?

if [ $exit_code -eq 0 ]; then
    print_success "No hardcoded secrets detected"
fi

exit $exit_code
