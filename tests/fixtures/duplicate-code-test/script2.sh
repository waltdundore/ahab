#!/usr/bin/env bash

# Cleanup on exit
cleanup_on_exit() { :; }
trap cleanup_on_exit EXIT

function deploy_mysql() {
    echo "Deploying MySQL"
    systemctl start mysql
    systemctl enable mysql
}

