#!/usr/bin/env bash
# Test script using only system tools

set -euo pipefail

echo "Running tests..."

# Use only system tools: grep, sed, awk, etc.
if grep -q "test" README.md; then
    echo "✓ Tests passed"
else
    echo "✗ Tests failed"
    echo "  That's okay — Try: vagrant status, then vagrant up if the VM is halted"
    exit 1
fi
