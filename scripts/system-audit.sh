#!/usr/bin/env bash

set -euo pipefail

echo "======================================"
echo "       Linux System Audit"
echo "======================================"

echo
echo "[SYSTEM INFORMATION]"
echo "Hostname: $(hostname)"
echo "OS: $(. /etc/os-release && echo "$PRETTY_NAME")"
echo "Kernel: $(uname -r)"
echo "Architecture: $(uname -m)"
echo "Uptime: $(uptime -p)"

echo
echo "[CPU INFORMATION]"
lscpu | grep -E 'Model name|CPU\(s\):' | head -n 2

echo
echo "[MEMORY USAGE]"
free -h

echo
echo "[DISK USAGE]"
df -h -x tmpfs -x devtmpfs

echo
echo "[NETWORK INFORMATION]"
ip -brief address show

echo
echo "======================================"
echo "       System Audit Completed"
echo "======================================"
