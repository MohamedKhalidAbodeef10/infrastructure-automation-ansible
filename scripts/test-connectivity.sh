#!/usr/bin/env bash

set -uo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_DIR"

echo "======================================"
echo " Ansible Connectivity Test"
echo "======================================"

if ! command -v ansible >/dev/null 2>&1; then
    echo "[ERROR] Ansible is not installed or not in PATH."
    exit 1
fi

echo "[INFO] Testing connectivity to all inventory hosts..."
echo

if ansible all -m ansible.builtin.ping; then
    echo
    echo "[PASS] All inventory hosts are reachable."
else
    echo
    echo "[FAIL] One or more inventory hosts are unreachable."
    exit 1
fi
