# Infrastructure Automation with Ansible

A practical IT infrastructure automation project built with Ansible to automate Linux system administration, package management, user and group provisioning, firewall configuration, and SSH security hardening.

The project follows reusable automation practices using Ansible Playbooks, Roles, Variables, Jinja2 Templates, and Bash utility scripts.

---

## Project Overview

This project demonstrates how common Linux system administration tasks can be automated and managed consistently using Ansible.

It was developed as part of a practical IT Infrastructure and System Administration portfolio.

The current implementation targets a local Ubuntu Linux environment and provides an inventory structure that can be extended to manage remote Linux servers.

### Project Objectives

- Automate repetitive Linux administration tasks.
- Standardize user and group management.
- Automate essential package installation.
- Manage firewall services using Firewalld.
- Implement reusable SSH security configuration through Ansible Roles.
- Validate configuration changes before deployment.
- Apply Ansible testing and idempotency checks.
- Develop utility scripts to simplify project operations.

---

## Technologies Used

| Technology | Purpose |
|---|---|
| Ubuntu Linux | Target operating system |
| Ansible Core | Infrastructure automation |
| YAML | Playbook and variable configuration |
| Jinja2 | Dynamic configuration templates |
| Bash | Automation utility scripts |
| OpenSSH | SSH server configuration |
| Firewalld | Firewall management |
| Docker Engine | Container engine package management |
| Git | Version control |

### Ansible Dependencies

- Ansible Core 2.21.7
- `ansible.posix` Collection 2.2.2

---

## Implemented Features

### 1. System Information Gathering

**Playbook:** `system-information.yml`

Collects and displays system information, including:

- Operating system and version.
- Hostname.
- Kernel version.
- CPU architecture.
- System uptime.
- Root filesystem usage.
- Memory and swap information.

Uses Ansible Facts and Linux system commands.

### 2. Automated Package Management

**Playbook:** `package-management.yml`

Ensures the following infrastructure packages are installed:

- Docker CE
- OpenSSH Server
- Firewalld

Uses the Ansible APT module.

**Note:** Docker CE must be available through a configured APT repository on the target system.

### 3. Package Verification

**Playbook:** `package-check.yml`

Uses Ansible Package Facts to detect the installed Docker CE package and display its version.

### 4. User and Group Management

**Playbook:** `user-group-management.yml`

Automates Linux user and group provisioning.

Managed functional groups:

- sysadmins
- developers
- webadmins
- backupops

Managed accounts:

- sysadmin1
- developer1
- developer2
- webadmin1
- backup1

Features:

- Explicit UID and GID assignments.
- Private primary groups.
- Functional supplementary group membership.
- Home directory creation.
- Configurable login shell.

All user and group definitions are maintained in:

`inventory/group_vars/local.yml`

### 5. Firewall Management

**Playbook:** `firewall-management.yml`

Automates Firewalld configuration.

Features:

- Ensures Firewalld is running.
- Enables the service at system startup.
- Manages allowed firewall services.
- Supports runtime and permanent configuration.

Current public zone services:

- SSH
- DHCPv6 Client

Uses the `ansible.posix.firewalld` module.

### 6. SSH Security Hardening

**Playbook:** `ssh-hardening.yml`

Implements reusable SSH configuration management through a dedicated Ansible Role.

Security configuration includes:

- Disabling root login.
- Disabling password authentication.
- Enabling public key authentication.
- Disabling keyboard-interactive authentication.
- Limiting authentication attempts.
- Configuring SSH client keepalive settings.

#### SSH Role Architecture

The role follows a reusable structure:

- `defaults/` — Default configuration variables.
- `tasks/` — SSH validation and deployment tasks.
- `handlers/` — SSH service reload handler.
- `templates/` — Jinja2 SSH configuration template.

#### Deployment Safety

The role supports three operational stages:

1. **Validation Mode:** Generates a temporary SSH configuration and validates its syntax.
2. **Pre-deployment Validation:** Creates an isolated temporary SSH configuration environment and validates the complete candidate configuration alongside existing SSH settings.
3. **Live Deployment:** Deploys the validated configuration, creates a backup of the previous configuration, validates the destination file, and reloads the SSH service when changes are applied.

Live deployment requires explicit activation of both deployment variables.

This prevents accidental SSH configuration changes during normal validation runs.

---

## Repository Structure

```text
project-02/
│
├── ansible.cfg
├── requirements.yml
├── .gitignore
├── README.md
│
├── inventory/
│   ├── hosts
│   └── group_vars/
│       ├── all.yml
│       └── local.yml
│
├── playbooks/
│   ├── system-information.yml
│   ├── package-management.yml
│   ├── package-check.yml
│   ├── user-group-management.yml
│   ├── firewall-management.yml
│   └── ssh-hardening.yml
│
├── roles/
│   └── ssh_hardening/
│       ├── defaults/
│       │   └── main.yml
│       ├── tasks/
│       │   └── main.yml
│       ├── handlers/
│       │   └── main.yml
│       └── templates/
│           └── sshd_config.j2
│
├── scripts/
│   ├── check-environment.sh
│   ├── validate-project.sh
│   ├── run-playbook.sh
│   ├── test-connectivity.sh
│   └── system-audit.sh
│
└── documentation/
    ├── ansible-roles-and-templates.md
    ├── firewall-management.md
    ├── infrastructure-automation-testing.md
    ├── package-management.md
    ├── project-scripts.md
    ├── user-group-management.md
    └── variables-and-templates.md
```

---

## Installation and Setup

### 1. Clone the Repository

```bash
git clone <repository-url>
cd project-02
```

### 2. Install System Dependencies

On Ubuntu:

```bash
sudo apt update
sudo apt install -y python3 python3-venv python3-pip
```

### 3. Create a Python Virtual Environment

```bash
python3 -m venv .venv
```

Activate it using Bash:

```bash
source .venv/bin/activate
```

For Fish shell:

```fish
source .venv/bin/activate.fish
```

### 4. Install Ansible

```bash
pip install ansible-core==2.21.7
```

### 5. Install Required Ansible Collections

```bash
ansible-galaxy collection install -r requirements.yml
```

### 6. Verify the Environment

```bash
ansible --version
ansible-galaxy collection list
```

---

## Configuration

### Inventory

The current inventory is configured in:

`inventory/hosts`

```ini
[local]
localhost ansible_connection=local

[linux_servers]
```

The `local` group targets the local Ubuntu machine.

The `linux_servers` group is reserved for future remote Linux server integration.

### Variables

Project variables are stored in:

`inventory/group_vars/`

- `all.yml` contains common Ansible settings.
- `local.yml` contains local user, group, and firewall configuration.

Modify these variables according to the target environment before executing automation tasks.

---

## Running the Playbooks

All commands below assume the project virtual environment is activated and the current directory is the project root.

### System Information

```bash
./scripts/run-playbook.sh system-information.yml
```

### Package Management

```bash
./scripts/run-playbook.sh package-management.yml -K
```

### Package Verification

```bash
./scripts/run-playbook.sh package-check.yml
```

### User and Group Management

```bash
./scripts/run-playbook.sh user-group-management.yml -K
```

### Firewall Management

```bash
./scripts/run-playbook.sh firewall-management.yml -K
```

### SSH Configuration Validation

```bash
./scripts/run-playbook.sh ssh-hardening.yml -K
```

### SSH Pre-deployment Validation

```bash
./scripts/run-playbook.sh ssh-hardening.yml -K \
  -e "ssh_prepare_deployment=true"
```

### SSH Live Deployment

Live deployment requires both explicit variables:

```bash
./scripts/run-playbook.sh ssh-hardening.yml -K \
  -e "ssh_prepare_deployment=true" \
  -e "ssh_deploy_config=true"
```

**Warning:** SSH deployment changes the active SSH server configuration. Review the candidate configuration and ensure an alternative access method is available before deployment.

---

## Utility Scripts

The project includes Bash scripts to simplify common operations.

| Script | Description |
|---|---|
| `check-environment.sh` | Checks Ansible commands and project directories. |
| `validate-project.sh` | Validates inventory and playbook syntax. |
| `run-playbook.sh` | Provides a convenient playbook execution interface. |
| `test-connectivity.sh` | Tests connectivity to inventory hosts. |
| `system-audit.sh` | Collects local Linux system information. |

Run scripts from the project root:

```bash
./scripts/check-environment.sh
./scripts/validate-project.sh
./scripts/test-connectivity.sh
./scripts/system-audit.sh
```

For detailed usage instructions, see:

`documentation/project-scripts.md`

---

## Testing and Validation

The project includes several validation and testing procedures.

### Playbook Syntax Validation

```bash
ansible-playbook --syntax-check playbooks/*.yml
```

### Inventory Validation

```bash
ansible-inventory --list
```

### Connectivity Testing

```bash
ansible all -m ansible.builtin.ping
```

### Check Mode

Check mode allows tasks to be evaluated without applying their intended changes where supported.

Example:

```bash
ansible-playbook playbooks/user-group-management.yml -K --check --diff
```

### Idempotency Testing

Playbooks were executed repeatedly to verify that already-applied configurations do not generate unnecessary changes.

### SSH Configuration Testing

SSH configuration was validated using:

```bash
sudo sshd -t
```

The effective SSH configuration was inspected using:

```bash
sudo sshd -T
```

Detailed testing results are documented in:

`documentation/infrastructure-automation-testing.md`

---

## Security Considerations

- SSH root login is disabled.
- SSH password authentication is disabled.
- Public key authentication is enabled.
- SSH configuration deployment requires explicit activation.
- Previous SSH configuration is backed up during deployment.
- SSH configuration is validated before deployment.
- Ansible host key checking is enabled.
- Sensitive files and private keys are excluded through `.gitignore`.

Always review configuration variables before applying automation to production systems.

---

## Current Scope and Limitations

- The project currently executes automation against a local Ubuntu machine.
- The `linux_servers` inventory group is prepared but does not contain remote hosts.
- Remote multi-server execution has not yet been implemented or tested.
- User and group IDs are environment-specific and should be reviewed before deployment elsewhere.
- Some package operations depend on repositories already configured on the target system.

---

## Future Improvements

Potential extensions include:

- Remote Linux server automation.
- Multi-host inventory management.
- Ansible Vault integration for sensitive variables.
- Automated backup and recovery workflows.
- Docker infrastructure automation.
- Centralized infrastructure monitoring.
- CI-based Ansible syntax and validation checks.

---

## Documentation

Detailed implementation notes and testing records are available in the `documentation/` directory.

---

## Project Status

**Infrastructure Automation with Ansible — Core Implementation Completed**

The project demonstrates practical Linux administration automation, reusable Ansible role design, configuration validation, deployment safety, and infrastructure testing.
