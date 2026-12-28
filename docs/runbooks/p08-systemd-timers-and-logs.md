# Runbook: systemd Timers, Self-Healing Services, and Persistent Logs (P08)

Use this runbook to inspect scheduled cleanup jobs, verify service self-healing, and read logs across reboots.

## Read logs fast with journalctl

Check recent service events or crashes from the current or previous boot:

    journalctl -u httpd -n 30 --no-pager
    journalctl -u httpd -b -1 --no-pager
    journalctl -u export-cleanup.service --since "24 hours ago" --no-pager
    journalctl -p err -b --no-pager
    journalctl --list-boots --no-pager

## Inspect and trigger the cleanup timer

    systemctl list-timers export-cleanup.timer --no-pager
    systemctl cat export-cleanup.service export-cleanup.timer
    sudo systemctl start export-cleanup.service

## Restart=on-failure vs Restart=always

- **Restart=on-failure** (used on `httpd` via `/etc/systemd/system/httpd.service.d/restart.conf` with `RestartSec=5`): restarts the service after a crash, non-zero exit, or `SIGKILL`, while respecting a clean manual `systemctl stop httpd`.
- **Restart=always**: restarts on almost any exit (including clean exits) unless explicitly stopped with `systemctl stop`. For web servers, `on-failure` is safer because it avoids restart loops when a process exits cleanly on purpose.

## systemd timer vs cron

- **Use a systemd timer** (`export-cleanup.timer`) when you want missed runs to catch up after downtime (`Persistent=true`), per-unit logging in `journalctl`, dependency ordering, and resource/sandboxing controls.
- **Use cron** (`0 6 * * * df -h / >> /var/log/disk-report.log`) for simple, portable one-liners where missed runs do not need catch-up and lightweight crontab syntax is preferred.
