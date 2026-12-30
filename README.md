# Linux Automation Lab

Hands-on RHEL 9 and Ansible projects, written as tickets for a fictional company (Northside Logistics). Lab projects, not paid work.

## Lab
| Host | Role | IP |
|---|---|---|
| control (rhce-dev) | Ansible control node | 192.168.56.10 |
| node1 | proxy | 192.168.56.11 |
| node2 | webserver | 192.168.56.12 |
| node3 | webserver | 192.168.56.13 |

RHEL 9, ansible-core 2.14, VirtualBox linked clones on an internal network.

## Projects
- [x] **P01: Stand up the managed-node estate**: three nodes, an `ansible` service account with key login and validated sudoers, and an idempotent bootstrap (second run `changed=0`). See `playbooks/p01-bootstrap.yml` and `docs/runbooks/p01-lab-build.md`.
- [x] **P02: Baseline host hardening and time sync**: `rhel-system-roles.timesync` plus reusable `roles/base_hardening/` (SELinux enforcing, `firewalld`, validated `/etc/ssh/sshd_config.d/01-hardening.conf`, managed MOTD), idempotent apply (`changed=0` on rerun), and read-only verification (`playbooks/p02-verify.yml`) passed across `node1`–`node3`. See `playbooks/p02-baseline.yml`, `docs/tickets/TKT-102.md`, and `docs/runbooks/p02-baseline-hardening.md`.
- [x] **P03: Load-balanced web tier behind HAProxy**: reusable `roles/webserver/` (`httpd` + `/healthz` + `firewalld` on `node2`/`node3`) and `roles/haproxy_lb/` (round-robin HAProxy with `haproxy -c` validation, SELinux `haproxy_connect_any`, HTTP health checks, and port-80 conflict cleanup on `node1`), idempotent apply (`changed=0` on rerun), and live round-robin verification (`playbooks/p03-verify.yml`) passed across all three nodes. See `playbooks/p03-web-proxy.yml`, `docs/tickets/TKT-103.md`, and `docs/runbooks/p03-web-proxy.md`.
- [x] **P04: Users, groups, least-privilege sudo, and Ansible Vault**: reusable `roles/users_sudo/` managing 4 groups (`3001`–`3004`), 4 accounts (`3101`–`3104`) with AES256 Vault-encrypted SHA-512 password hashes (`vars/p04-vault.yml`, `no_log: true`), offboarded account removal, `visudo`-validated role-scoped sudoers drop-ins (`20-opsadmin`, `30-webops`, `30-proxyops`), and SGID directory `/srv/northside/ops` (`2775`), idempotent apply (`changed=0` on rerun), and read-only verification (`playbooks/p04-verify.yml`) passed across `node1`–`node3`. See `playbooks/p04-users-sudo.yml`, `docs/tickets/TKT-104.md`, and `docs/runbooks/p04-users-sudo-vault.md`.

- [x] **P05: Service desk user lifecycle (onboarding and leaver)**: data-driven onboarding of `alice`, `bob`, and `chen` on `webservers` in group `servicedesk` with SSH keys, 90-day password ageing, `visudo`-validated `httpd`-only sudo, and an audit-safe leaver playbook (`password_lock`, account expiry, key removal), both verified idempotent (`changed=0` on rerun). See `playbooks/p05-onboarding.yml`, `playbooks/p05-leaver.yml`, `docs/tickets/TKT-204.md`, and `docs/runbooks/p05-user-lifecycle.md`.

- [x] **P06: Persistent LVM exports volume and live online grow**: 5 GB data disk (`/dev/sdb`) provisioned as `vg_data/lv_exports` (XFS mounted at `/data/exports`) manually on `node2` and declaratively on `node3` via `community.general` (`lvg`, `lvol` with `resizefs: true`, `filesystem`) plus `ansible.posix.mount` and a missing-disk `assert` guard, extended live from `2.0G` to `3.0G`, verified idempotent (`changed=0` on rerun) and persistent after reboot on both nodes. See `playbooks/p06-storage.yml`, `docs/tickets/TKT-231.md`, and `docs/runbooks/p06-extend-volume.md`.

- [x] **P07: SELinux and firewalld service outage on port 8081**: reproduced `httpd` port `8081` failure under SELinux `Enforcing` on `node2`, captured the `name_bind` AVC denial (`httpd_t` -> `transproxy_port_t`) and `var_t` file context on `/srv/app/www`, applied persistent `semanage port`/`fcontext`, `restorecon`, and `firewalld` fixes manually on `node2` and declaratively on `node3` via `playbooks/p07-selinux-firewall.yml` (`ok=11 changed=0` on rerun, both nodes serving HTTP 200 on `8081` with SELinux `Enforcing`). See `playbooks/p07-selinux-firewall.yml`, `docs/tickets/TKT-262.md`, and `docs/runbooks/p07-selinux-triage.md`.

- [x] **P08: Nightly cleanup timer, self-healing httpd, and persistent logs**: deployed `export-cleanup.timer` (`02:00` nightly, `Persistent=true`) and `export-cleanup.service` (removes `/var/tmp/exports` files older than 7 days), `httpd` drop-in (`Restart=on-failure`, `RestartSec=5`), persistent `/var/log/journal` across reboots, handler-gated `daemon_reload`, and a comparison `disk-report` cron job via `playbooks/p08-systemd.yml` (`ok=10 changed=0` on rerun on `node2` and `node3`; live-verified cleanup, 5-second `httpd` auto-recovery after `pkill -9`, and multi-boot journal history after reboot). See `playbooks/p08-systemd.yml`, `docs/tickets/TKT-288.md`, and `docs/runbooks/p08-systemd-timers-and-logs.md`.

- [x] **P09: Monthly patch window, nightly /etc backups, and health report**: pre-change security report (`654`/`644`/`654` advisory lines on `node1`-`node3`), offline `pre-chg-0009` VirtualBox snapshots, serial security-only patching (`serial: 1`, `max_fail_percentage: 0`) with `needs-restarting -r` reboot logic and `sshd`/`firewalld` post-checks (`ok=7 changed=3 failed=0` on all nodes, `0` advisories after, kernel `5.14.0-741.38.1.el9_9`), web tier kept serving through HAProxy, and a rehearsed snapshot rollback and roll-forward on `node2`. Added `etc-backup.sh` (nightly `01:30`, 14-day retention) and `health.sh` deployed by Ansible. See `playbooks/p09-patch-report.yml`, `playbooks/p09-patch-apply.yml`, `playbooks/p09-ops.yml`, and `docs/changes/CHG-0009.md`.

- [x] **P10: On-call incident drills with blameless postmortems**: three unannounced web tier outages triggered by a hidden chaos playbook, each triaged with a fixed first-five-minutes order (impact, service, logs, firewall, SELinux, config, load balancer), restored, communicated with timed stakeholder updates, and closed only after 30 seconds of HTTP 200 through HAProxy. INC-0001 invalid Apache config (~1h 38m), INC-0002 same config fault repeated (~12m), INC-0003 `httpd` stopped and disabled (~9m). See `docs/runbooks/triage-first-five-minutes.md`, `docs/postmortems/INC-0001.md` to `INC-0003.md`, and `docs/incidents/`.

- [x] **P11: CI lint checks and a rootless container service**: GitHub Actions runs pinned `yamllint` and `ansible-lint` on every pull request (about 30-50 seconds), proved by a deliberately broken pull request that failed. A rootless Podman web container runs under systemd through a Quadlet file on port `8080` and comes back after a reboot. [![lint](https://github.com/hossainconsulting/linux-automation-lab/actions/workflows/lint.yml/badge.svg)](https://github.com/hossainconsulting/linux-automation-lab/actions/workflows/lint.yml) See `.github/workflows/lint.yml`, `containers/web.container`, `docs/runbooks/p11-containers.md`, and `docs/tickets/TKT-402.md`.

## Contributors

- **Hemayet Hossain** — owner, decision-maker and maintainer.
- **Google Antigravity** — AI-assisted contributor (Chief of Platform & Integration) for authorised repository work under Hemayet Hossain's direction, including cross-VM and MCP integrations, cloud platform orchestration, browser verification, and project-based Architect skills development. Antigravity works through Hemayet's authorised tools and GitHub access; this credit does not represent a separate GitHub user or collaborator invitation.
