#!/usr/bin/env bash
# Usage: test fixture for duplicate-code detection tests (not run directly)
# Fixture: intentionally duplicated deploy_apache() for the DRY checker

# Cleanup on exit
cleanup_on_exit() { :; }
trap cleanup_on_exit EXIT

function deploy_apache() {
    echo "Deploying Apache"
    systemctl start apache2
    systemctl enable apache2
}

