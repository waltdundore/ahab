#!/usr/bin/env bash
# Usage: test fixture for duplicate-code detection tests (not run directly)
# Fixture: intentionally duplicated deploy_mysql() for the DRY checker

# Cleanup on exit
cleanup_on_exit() { :; }
trap cleanup_on_exit EXIT

function deploy_mysql() {
    echo "Deploying MySQL"
    systemctl start mysql
    systemctl enable mysql
}

