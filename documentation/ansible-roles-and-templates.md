# Ansible Roles and Templates

## 1. Overview

This phase focuses on organizing Ansible automation using reusable Roles and Jinja2 Templates.

The objective is to transform standalone automation tasks into a structured, reusable, and maintainable configuration management solution.

A dedicated SSH Hardening Role was developed to generate, validate, and deploy SSH server security configurations.

The implementation includes isolated pre-deployment validation, automatic configuration backups, controlled service reloads, and post-deployment verification.

## 2. Project Objectives

- Understand Ansible Role architecture.
- Organize automation tasks into reusable components.
- Manage configuration variables through Role Defaults.
- Generate configuration files using Jinja2 Templates.
- Use Handlers to reload services when configuration changes.
- Validate generated SSH configurations.
- Validate the complete effective SSH configuration before deployment.
- Create automatic backups before replacing existing configurations.
- Test Ansible idempotency.
- Verify the deployed configuration and service status.

## 3. Role Directory Structure

The SSH Hardening Role follows the standard Ansible Role structure:

```text
roles/
└── ssh_hardening/
    ├── defaults/
    │   └── main.yml
    ├── handlers/
    │   └── main.yml
    ├── tasks/
    │   └── main.yml
    └── templates/
        └── sshd_config.j2
```

### Role Components

| Component | Purpose |
|---|---|
| defaults/ | Defines default configuration variables. |
| tasks/ | Contains SSH configuration, validation, and deployment tasks. |
| handlers/ | Defines SSH service reload operations. |
| templates/ | Stores Jinja2 configuration templates. |

## 4. Role Defaults

File: `roles/ssh_hardening/defaults/main.yml`

The Role uses default variables to manage SSH security settings.

| Variable | Default Value | Description |
|---|---|---|
| ssh_permit_root_login | no | Disables direct root login. |
| ssh_password_authentication | no | Disables password authentication. |
| ssh_pubkey_authentication | yes | Enables public key authentication. |
| ssh_max_auth_tries | 6 | Maximum authentication attempts. |
| ssh_client_alive_interval | 0 | Client connection check interval. |
| ssh_client_alive_count_max | 3 | Maximum unanswered client checks. |
| ssh_prepare_deployment | false | Controls isolated pre-deployment validation. |
| ssh_deploy_config | false | Controls live configuration deployment. |
| ssh_config_output | /tmp/ansible-sshd_config | Temporary validation output. |
| ssh_config_path | /etc/ssh/sshd_config.d/00-security-hardening.conf | Target configuration file. |
| ssh_service_name | ssh | SSH service name. |

Both deployment-related variables are disabled by default to prevent unintended modifications to the active SSH configuration.

## 5. Jinja2 Template

File: `roles/ssh_hardening/templates/sshd_config.j2`

The template generates SSH security configuration dynamically using Ansible variables.

The generated configuration includes:

- Root login restrictions.
- Password authentication restrictions.
- Public key authentication.
- Keyboard-interactive authentication restrictions.
- Maximum authentication attempts.
- Client connection monitoring settings.

Using Jinja2 allows the same Role to generate different configurations based on variable values.

## 6. SSH Configuration Tasks

File: `roles/ssh_hardening/tasks/main.yml`

The Role implements validation and deployment operations.

### 6.1 Standalone Validation Mode

When `ssh_deploy_config` is false:

1. Generates an SSH configuration file in `/tmp`.
2. Validates the generated configuration using `sshd -t`.
3. Does not modify the active SSH server configuration.

### 6.2 Isolated Pre-deployment Validation

When `ssh_prepare_deployment` is true:

1. Creates a temporary validation directory.
2. Copies the existing main SSH configuration.
3. Discovers and copies existing SSH drop-in files.
4. Generates the candidate configuration using the Jinja2 template.
5. Redirects the temporary configuration's Include directive to the isolated directory.
6. Validates the complete SSH configuration using `sshd -t`.

This approach tests the candidate configuration together with the existing SSH settings without modifying the active configuration.

### 6.3 Live Deployment

When `ssh_deploy_config` is true:

1. Requires pre-deployment validation to be enabled.
2. Deploys the candidate configuration to the configured SSH drop-in path.
3. Creates a backup of the previous destination file.
4. Validates the candidate file before replacing the destination.
5. Notifies the SSH Handler when the configuration changes.
6. Reloads the SSH service.

Deployment is explicitly controlled through Ansible variables.

## 7. Ansible Handlers

File: `roles/ssh_hardening/handlers/main.yml`

The Role includes a Handler named:

`Reload SSH service`

It uses the Ansible service module with:

```yaml
state: reloaded
```

The Handler reloads the SSH service only when notified by a configuration deployment task that reports a change.

Reloading avoids an unnecessary service restart when applying the tested authentication configuration.

## 8. Role Execution Playbook

File: `playbooks/ssh-hardening.yml`

The Playbook calls the reusable Role:

```yaml
---
- name: Configure SSH using Ansible Role
  hosts: local
  gather_facts: false

  roles:
    - ssh_hardening
```

This separates the Role implementation from the Playbook entry point.

## 9. Testing and Validation

The following tests were performed.

### 9.1 Syntax Validation

Command:

```bash
ansible-playbook playbooks/ssh-hardening.yml --syntax-check
```

Result: Passed.

### 9.2 Standalone SSH Configuration Validation

Command:

```bash
ansible-playbook playbooks/ssh-hardening.yml -K
```

Result: Passed.

The generated SSH configuration was successfully validated using OpenSSH.

### 9.3 Isolated Pre-deployment Validation

Command:

```bash
ansible-playbook playbooks/ssh-hardening.yml -K \
  -e "ssh_prepare_deployment=true"
```

Result: Passed.

The complete candidate configuration was successfully validated without modifying the active SSH configuration.

### 9.4 Live Deployment

Command:

```bash
ansible-playbook playbooks/ssh-hardening.yml -K \
  -e "ssh_prepare_deployment=true" \
  -e "ssh_deploy_config=true"
```

Result: Passed.

The deployment completed successfully:

```text
TASK Deploy SSH server configuration -> changed
RUNNING HANDLER Reload SSH service -> changed

PLAY RECAP
ok=12 changed=9 unreachable=0 failed=0
```

An automatic backup was enabled through the Ansible template module.

### 9.5 Post-deployment Verification

SSH configuration syntax:

```bash
sudo sshd -t
```

Result: Passed.

Effective SSH settings:

```text
maxauthtries 6
clientaliveinterval 0
clientalivecountmax 3
permitrootlogin no
pubkeyauthentication yes
passwordauthentication no
kbdinteractiveauthentication no
```

Service status:

```text
ssh.service: active
ssh.socket: active
```

Result: All expected settings were verified successfully.

### 9.6 Idempotency Testing

The deployment Playbook was executed again with the same variables.

Final result:

```text
PLAY RECAP
ok=10 changed=2 unreachable=0 failed=0 skipped=2
```

The deployment task reported:

```text
TASK Deploy SSH server configuration -> ok
```

The SSH reload Handler was not triggered.

The two reported changes were related to the temporary validation environment:

- Copying the main SSH configuration.
- Redirecting the temporary Include directive.

The active SSH configuration remained unchanged.

Result: Live deployment passed the idempotency test. Temporary validation preparation still reports two changes on repeated execution.

## 10. Security Considerations

The existing Ubuntu SSH configuration uses:

```text
/etc/ssh/sshd_config
/etc/ssh/sshd_config.d/
```

The Role targets the existing SSH security drop-in file:

```text
/etc/ssh/sshd_config.d/00-security-hardening.conf
```

The following safeguards are implemented:

- Deployment is disabled by default.
- Pre-deployment validation is performed in an isolated environment.
- The complete candidate configuration is validated before deployment.
- Existing configuration is backed up before replacement.
- The candidate file is validated before deployment.
- SSH service reload is handled through an Ansible Handler.
- Post-deployment configuration and service status are verified.

## 11. Phase Outcome

| Objective | Status |
|---|---|
| Create reusable SSH Role | Completed |
| Configure Role Defaults | Completed |
| Create Jinja2 Template | Completed |
| Implement SSH validation tasks | Completed |
| Configure SSH Handler | Completed |
| Implement isolated pre-deployment validation | Completed |
| Configure automatic deployment backup | Completed |
| Syntax validation | Passed |
| Complete SSH configuration validation | Passed |
| Live SSH deployment | Completed |
| Post-deployment verification | Passed |
| Deployment idempotency | Passed |
| Temporary validation idempotency | Improvement identified |

## 12. Conclusion

This phase introduced reusable Ansible Roles and Jinja2 Templates for SSH security configuration management.

The implementation demonstrates structured automation, variable management, isolated configuration validation, automatic backups, controlled service reloads, and live deployment.

The SSH Hardening Role was successfully deployed and verified on the Ubuntu system.

The result provides a foundation for building reusable infrastructure automation components in the following phases.
