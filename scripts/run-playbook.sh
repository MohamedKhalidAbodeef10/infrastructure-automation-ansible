#!/usr/bin/env bash

set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

cd "$PROJECT_DIR"

if [[ $# -lt 1 ]]; then
    echo "Usage: $0 <playbook.yml> [ansible-playbook options]"
    echo
    echo "Available playbooks:"
    find playbooks -maxdepth 1 -name '*.yml' -printf '  %f\n'
    exit 1
fi

PLAYBOOK="$1"
shift

if [[ ! -f "playbooks/$PLAYBOOK" ]]; then
    echo "[ERROR] Playbook not found: $PLAYBOOK"
    exit 1
fi

echo "[INFO] Running playbook: $PLAYBOOK"

ansible-playbook "playbooks/$PLAYBOOK" "$@"
