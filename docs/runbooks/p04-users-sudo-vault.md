# Runbook: users, groups, least-privilege sudo, and Ansible Vault (P04)

## Prerequisites
1. Managed nodes `node1` (proxy), `node2`, and `node3` (webservers) are reachable (`ansible prod -m ping`).
2. Local Vault password file `.vault_pass` (`chmod 0600`, gitignored — never committed) exists in the repository root, or pass `--ask-vault-pass`.

## Deploy
1. Syntax check:
   ```bash
   ansible-playbook --syntax-check --vault-password-file .vault_pass playbooks/p04-users-sudo.yml
   ansible-playbook --syntax-check playbooks/p04-verify.yml
   ```
2. Dry run:
   ```bash
   ansible-playbook --check --diff --vault-password-file .vault_pass playbooks/p04-users-sudo.yml
   ```
3. Apply:
   ```bash
   ansible-playbook --vault-password-file .vault_pass playbooks/p04-users-sudo.yml
   ```
4. Re-run to verify idempotency (expect `changed=0` across `node1`, `node2`, and `node3`):
   ```bash
   ansible-playbook --vault-password-file .vault_pass playbooks/p04-users-sudo.yml
   ```

## Verify
Run the read-only verification playbook (requires no Vault password):
```bash
ansible-playbook playbooks/p04-verify.yml
```
Confirm all four groups (`opsadmin`, `webops`, `proxyops`, `auditors`), four accounts (`ops_lead`, `web_eng`, `proxy_eng`, `audit_ro` with `$6$` SHA-512 hashes), offboarded `temp_contractor` absence, `visudo -c`, role-scoped `sudo -l -U` rules, and `/srv/northside/ops` (`2775`, `root:opsadmin`).

## Vault management notes
- `vars/p04-vault.yml` is kept outside `inventory/group_vars/` and loaded explicitly via `vars_files` in `playbooks/p04-users-sudo.yml`, so P01–P03 playbooks and `p04-verify.yml` continue to run without requiring Vault decryption.
- Storing pre-generated SHA-512 hashes inside Vault (instead of calling `password_hash('sha512')` without a fixed salt) keeps `ansible.builtin.user` strictly idempotent (`changed=0` on rerun) while `no_log: true` prevents hashes from leaking into task logs.
- To rotate the Vault password on `rhce-dev`: `ansible-vault rekey --vault-password-file .vault_pass vars/p04-vault.yml`.
- See `vars/p04-vault.example.yml` for the unencrypted schema.

## Lessons learned
- Avoid `--live` VirtualBox snapshots on 1.5 GB RAM RHEL 9 clones when other VMs are running on the laptop; power off before snapshotting (`poweroff` → `snapshot take` → `startvm --type headless`) to avoid wedging guests in `livesnapshotting`.
