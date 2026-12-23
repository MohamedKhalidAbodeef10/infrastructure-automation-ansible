# Firewall Management with Ansible

## 1. Overview

This phase automates Linux firewall management using Ansible and the `ansible.posix.firewalld` module.

The implementation ensures that the firewalld service is running, enabled at system startup, and configured to allow the required network services in the public firewall zone.

## 2. Environment

| Component | Configuration |
|---|---|
| Operating System | Ubuntu 24.04 LTS |
| Automation Tool | Ansible Core 2.21.7 |
| Firewall | firewalld |
| Ansible Collection | ansible.posix 2.2.2 |
| Target Host | localhost |
| Firewall Zone | public |

## 3. Firewall Configuration

The following services are allowed in the public zone:

| Service | Purpose |
|---|---|
| SSH | Remote system administration |
| DHCPv6 Client | IPv6 network configuration |

The configuration is applied to both runtime and permanent firewall settings.

The existing Docker zone and firewall policies are preserved.

## 4. Ansible Variables

Firewall configuration is managed through:

`inventory/group_vars/local.yml`

```yaml
firewall_zone: public

firewall_allowed_services:
  - ssh
  - dhcpv6-client

firewall_state: enabled
firewall_permanent: true
firewall_immediate: true
```

## 5. Implementation

The automation is defined in:

`playbooks/firewall-management.yml`

The playbook performs two main tasks:

1. Ensures that firewalld is started and enabled at system startup.
2. Ensures that the required services are allowed in the public zone.

## 6. Validation

The following commands were used to verify the configuration:

```bash
sudo firewall-cmd --zone=public --list-services
sudo firewall-cmd --permanent --zone=public --list-services

systemctl is-enabled firewalld
systemctl is-active firewalld
```

### Validation Results

| Test | Expected Result | Actual Result |
|---|---|---|
| Runtime services | ssh, dhcpv6-client | Passed |
| Permanent services | ssh, dhcpv6-client | Passed |
| Firewalld enabled | enabled | Passed |
| Firewalld status | active | Passed |

## 7. Idempotency Testing

The playbook was executed multiple times.

Final execution result:

```text
ok=2
changed=0
unreachable=0
failed=0
```

No unnecessary configuration changes were detected.

## 8. Outcome

Firewall management was successfully automated using Ansible.

The implementation provides repeatable firewall configuration while preserving the existing Docker firewall configuration and policies.
