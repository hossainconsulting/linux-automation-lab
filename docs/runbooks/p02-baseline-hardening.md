# Runbook: baseline host hardening and time sync (P02)

## Prerequisites
1. Power on `node1`, `node2`, and `node3` (from the `p01-clean` VirtualBox snapshots on `HEMAYET-LAPTOP`).
2. From `rhce-dev` in `~/projects/linux-automation-lab`, confirm SSH and Ansible connectivity:
   ```bash
   ansible prod -m ping
   ```
   All three hosts must return `SUCCESS` / `"ping": "pong"`.

## Apply baseline hardening
1. Run syntax and inventory sanity checks:
   ```bash
   ansible-playbook --syntax-check playbooks/p02-baseline.yml
   ansible-playbook --syntax-check playbooks/p02-verify.yml
   ```
2. Preview changes with check mode and diff:
   ```bash
   ansible-playbook --check --diff playbooks/p02-baseline.yml
   ```
3. Apply the baseline playbook:
   ```bash
   ansible-playbook playbooks/p02-baseline.yml
   ```
4. Re-run to verify idempotency (expect `changed=0` across `node1`, `node2`, and `node3`):
   ```bash
   ansible-playbook playbooks/p02-baseline.yml
   ```

## Verify
Run the read-only assertion playbook and confirm key-based SSH still works:
```bash
ansible-playbook playbooks/p02-verify.yml
ansible prod -m ping
```
Confirm `chronyd` and `firewalld` are running, SELinux is `enforcing`, `/etc/ssh/sshd_config.d/01-hardening.conf` has mode `0600`, `sshd -T` reports `permitrootlogin no` and `passwordauthentication no`, and `/etc/motd` is deployed.

After a clean run, snapshot `node1`–`node3` as `p02-baseline`.

## Rollback / notes
- SSH hardening is placed in `/etc/ssh/sshd_config.d/01-hardening.conf` so it takes precedence over RHEL 9's `50-redhat.conf` (OpenSSH uses first-match wins) and is validated with `/usr/sbin/sshd -t -f %s` before saving.
- Because `PasswordAuthentication` is disabled, verify key-based SSH login for `ansible` (`ansible prod -m ping`) before closing active admin sessions.
- If a node needs rollback, revert to its `p01-clean` VirtualBox snapshot.

## Lessons learned
- Linked clones from a registered RHEL 9 base snapshot inherit the same RHSM consumer identity. When the control node rotates its entitlement cert, clones receive HTTP `403` from `cdn.redhat.com` on `dnf` metadata refreshes. Running `subscription-manager refresh` updates the local entitlement cert immediately; for long-term isolation, clean and re-register each node individually (`subscription-manager clean && subscription-manager register`).
