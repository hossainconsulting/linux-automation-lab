# P05 Runbook: Service Desk User Lifecycle

Applies to: `webservers` (`node2`, `node3`)
Playbooks: `playbooks/p05-onboarding.yml`, `playbooks/p05-leaver.yml`

## Joiner
1. Save the user's SSH public key at `playbooks/files/keys/<user>.pub` (never commit private keys).
2. Add the username to `starters` in `playbooks/p05-onboarding.yml`.
3. Syntax-check and run: `ansible-playbook playbooks/p05-onboarding.yml --syntax-check && ansible-playbook playbooks/p05-onboarding.yml`.
4. Verify with `id <user>`, `chage -l <user>`, and `sudo -l -U <user>` on `webservers`.

## Mover
Remove the user from the `servicedesk` group on `webservers` if they no longer need `httpd` restart access. Always validate sudoers edits with `visudo -cf`.

## Leaver
Offboarding locks and expires the account and strips SSH keys while keeping `/home/<user>` for audit.
1. Run `ansible-playbook playbooks/p05-leaver.yml -e leaver=<user>`.
2. Verify `passwd -S <user>` (`LK`), `chage -l <user>` (expired), and `wc -l /home/<user>/.ssh/authorized_keys` (`0`).
3. Remove the username from `starters` in `playbooks/p05-onboarding.yml`.
