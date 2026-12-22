# Package Management Automation

## Overview

This phase implements automated package management using Ansible on an Ubuntu Linux system.

The objective is to ensure that essential infrastructure packages are installed and that package management tasks are repeatable and idempotent.

## Managed Packages

| Package | Purpose |
|---|---|
| docker-ce | Container runtime |
| openssh-server | Remote server administration |
| firewalld | Firewall management |

## Implementation

The automation is implemented in:

`playbooks/package-management.yml`

The playbook uses the Ansible `apt` module with:

- `state: present` to ensure packages are installed.
- `update_cache: false` to avoid unnecessary package index updates.
- `become: true` to execute package management tasks with administrative privileges.

## Validation

The playbook was validated using:

- Ansible syntax check.
- Ansible check mode.
- Actual playbook execution.
- Repeated execution to verify idempotency.

## Results

All three packages were already installed.

Repeated playbook executions completed successfully with:

- `changed=0`
- `failed=0`

This confirms that the playbook maintains the desired package state without unnecessary changes.

## Lessons Learned

- Ansible privilege escalation must be configured correctly.
- The `become` mechanism provides administrative access when required.
- The `apt` module supports declarative package management.
- Idempotency is essential for reliable infrastructure automation.
