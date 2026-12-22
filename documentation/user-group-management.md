# Automated User & Group Management

## Overview

This phase implements automated Linux user and group management using Ansible.

The playbook ensures that required system groups and user accounts exist with their intended IDs, primary groups, supplementary group memberships, login shells, and home directories.

## Objectives

- Automate Linux group management.
- Automate Linux user management.
- Maintain consistent UID and GID assignments.
- Configure primary and supplementary groups.
- Ensure repeatable and idempotent execution.

## Managed Groups

| Group | GID |
|---|---:|
| sysadmins | 1001 |
| developers | 1002 |
| webadmins | 1003 |
| backupops | 1004 |
| sysadmin1 | 1005 |
| developer1 | 1006 |
| webadmin1 | 1007 |
| backup1 | 1008 |
| developer2 | 1009 |

## Managed Users

| User | UID | Primary Group | Supplementary Group |
|---|---:|---|---|
| sysadmin1 | 1001 | sysadmin1 | sysadmins |
| developer1 | 1002 | developer1 | developers |
| developer2 | 1005 | developer2 | developers |
| webadmin1 | 1003 | webadmin1 | webadmins |
| backup1 | 1004 | backup1 | backupops |

## Implementation

The automation uses:

- `ansible.builtin.group` to manage Linux groups.
- `ansible.builtin.user` to manage Linux users.
- YAML variables to define the desired configuration.
- Loops to process multiple users and groups.
- Privilege escalation with `become: true`.

## Validation

The following checks were performed:

1. Ansible playbook syntax validation.
2. Group existence and GID verification using `getent`.
3. User UID and group membership verification using `id`.
4. Successful playbook execution.
5. Repeated execution to verify idempotency.

## Idempotency

The playbook was executed repeatedly.

The final execution reported:

- `changed=0`
- `failed=0`

This confirms that the managed users and groups already matched the desired configuration.

## Result

Automated user and group management was successfully implemented and validated on the Ubuntu Linux environment.

The playbook maintains the existing account structure, including private primary groups and functional supplementary groups.
