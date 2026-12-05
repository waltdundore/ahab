#!/usr/bin/env bash

# Cleanup on exit
cleanup_on_exit() { :; }
trap cleanup_on_exit EXIT

function deploy_apache() {
    echo "Deploying Apache"
    systemctl start apache2
    systemctl enable apache2
}

