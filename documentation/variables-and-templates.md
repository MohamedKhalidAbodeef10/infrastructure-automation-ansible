# Ansible Variables and Jinja2 Templates

## Overview

This phase demonstrates configuration management using Ansible Variables and Jinja2 Templates.

The objective is to generate SSH server configuration files dynamically, making infrastructure settings reusable, centralized, and easier to maintain.

## Project Components

| Component | File | Purpose |
|---|---|---|
| Variables | `inventory/group_vars/local.yml` | Defines SSH configuration values |
| Jinja2 Template | `templates/sshd_config.j2` | Defines the SSH configuration structure |
| Playbook | `playbooks/configure-ssh.yml` | Generates and validates the configuration |
| Generated File | `/tmp/ansible-sshd_config` | Stores the rendered configuration |

## Configuration Variables

The configuration is controlled through variables, including:

- SSH listening port.
- Root login policy.
- Password authentication.
- Public key authentication.
- Maximum authentication attempts.
- Client connection timeout settings.

## Implementation

The Ansible `template` module renders the Jinja2 template using the variables defined in the inventory.

The generated configuration is written to:

`/tmp/ansible-sshd_config`

The playbook then validates the generated file using:

`sshd -t -f /tmp/ansible-sshd_config`

Privilege escalation is used for validation because SSH host private keys are accessible only to root.

## Validation Results

The implementation was tested through:

- Ansible syntax validation.
- Successful template generation.
- SSH configuration syntax validation.
- Repeated playbook execution to verify idempotency.

The final execution completed successfully:

- `ok=2`
- `changed=0`
- `failed=0`

## Safety Considerations

The generated configuration is stored in `/tmp` for testing.

The actual SSH server configuration under `/etc/ssh/` was not modified, and the SSH service was not restarted.

## Skills Demonstrated

- Ansible Variables.
- Jinja2 Templating.
- Ansible Template Module.
- SSH Configuration Validation.
- Privilege Escalation.
- Idempotent Configuration Management.
