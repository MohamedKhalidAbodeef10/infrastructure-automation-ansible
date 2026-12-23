#!/usr/bin/env bash

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

cd "$PROJECT_DIR"

echo "======================================"
echo " Ansible Infrastructure Project Check"
echo "======================================"

if ! command -v ansible-playbook >/dev/null 2>&1; then
    echo "[ERROR] Ansible is not installed or not in PATH."
    exit 1
fi

echo "[INFO] Ansible version:"
ansible --version | head -n 1

echo
echo "[TEST 1] Validating Ansible Inventory..."

ansible-inventory --list >/dev/null

echo "[PASS] Inventory validation successful."

echo
echo "[TEST 2] Validating Playbook Syntax..."

for playbook in playbooks/*.yml; do
    echo "[INFO] Checking: $playbook"

    ansible-playbook --syntax-check "$playbook"

    echo "[PASS] $playbook"
done

echo
echo "======================================"
echo " All Project Checks Passed!"
echo "======================================"
