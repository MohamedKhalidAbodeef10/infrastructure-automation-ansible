# Project Scripts

## Overview

This directory contains utility scripts designed to simplify project operations, validate the Ansible environment, test connectivity, and collect Linux system information.

All scripts are located in the `scripts/` directory and should be executed from the project root or through their relative paths.

## Available Scripts

### 1. Environment Health Check

**File:** `check-environment.sh`

Checks whether the required Ansible commands are available and verifies that the main project configuration and directories exist.

Usage:

```bash
./scripts/check-environment.sh
```

### 2. Project Validation

**File:** `validate-project.sh`

Performs basic project validation by checking the Ansible inventory and validating the syntax of all YAML playbooks.

Usage:

```bash
./scripts/validate-project.sh
```

### 3. Playbook Runner

**File:** `run-playbook.sh`

Provides a convenient way to execute project playbooks while passing additional Ansible options.

Usage:

```bash
./scripts/run-playbook.sh system-information.yml
```

Examples:

Run a playbook with privilege escalation:

```bash
./scripts/run-playbook.sh firewall-management.yml -K
```

Run a playbook in check mode:

```bash
./scripts/run-playbook.sh user-group-management.yml -K --check --diff
```

### 4. Connectivity Test

**File:** `test-connectivity.sh`

Tests connectivity to all hosts defined in the Ansible inventory using the Ansible Ping module.

Usage:

```bash
./scripts/test-connectivity.sh
```

The script returns a successful status if all inventory hosts respond and a failure status if any host is unreachable.

### 5. Linux System Audit

**File:** `system-audit.sh`

Collects basic system information from the local Linux machine, including:

- Hostname and operating system.
- Kernel version and architecture.
- CPU information.
- Memory and swap usage.
- Disk usage.
- Network interfaces and IP addresses.

Usage:

```bash
./scripts/system-audit.sh
```

## Requirements

- Linux operating system.
- Bash shell.
- Ansible installed and available in PATH for Ansible-related scripts.
- Executable permissions on the scripts.

If necessary, grant executable permissions:

```bash
chmod +x scripts/*.sh
```

## Design Notes

- Scripts use strict Bash settings where appropriate.
- Project paths are resolved relative to each script's location.
- Scripts provide clear status messages.
- Validation and connectivity scripts return non-zero exit codes when checks fail.
- The system audit script performs read-only information gathering.

## Scope and Limitations

The connectivity test currently targets the hosts defined in the project inventory. The current configuration uses localhost, while the inventory can be extended with remote Linux servers.

The system audit script collects information from the machine where it is executed; it does not perform a remote audit.
