#!/usr/bin/env bash

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$PROJECT_DIR"

echo "======================================"
echo " Ansible Environment Health Check"
echo "======================================"

check_command() {
    if command -v "$1" >/dev/null 2>&1; then
        echo "[PASS] $1 is installed."
    else
        echo "[FAIL] $1 is not installed."
        exit 1
    fi
}

check_command ansible
check_command ansible-playbook
check_command ansible-inventory

echo
echo "[INFO] Ansible version:"
ansible --version | head -n 1

echo
echo "[INFO] Checking Ansible configuration..."

if [[ -f ansible.cfg ]]; then
    echo "[PASS] ansible.cfg found."
else
    echo "[FAIL] ansible.cfg is missing."
    exit 1
fi

echo
echo "[INFO] Checking project directories..."

for dir in inventory playbooks roles documentation scripts files; do
    if [[ -d "$dir" ]]; then
        echo "[PASS] $dir/"
    else
        echo "[FAIL] $dir/ is missing."
        exit 1
    fi
done

echo
echo "======================================"
echo " Environment Check Completed!"
echo "======================================"
