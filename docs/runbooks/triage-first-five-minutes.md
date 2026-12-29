# Runbook: Web Tier Triage - The First Five Minutes

Use this exact order for every web outage. Restore service first, then investigate deeper. Never "fix" by hiding the cause (no `setenforce 0`, no firewall flush, no deleting evidence).

## 0. Acknowledge and communicate

Log the time and send the first update in three lines: what we know, what we are doing, when the next update is due (15 minutes).

    echo "- $(date +%T) <what we know>. <what we are doing>. Next update in 15 min." >> docs/incidents/INC-XXXX-updates.md

## 1. User impact (load balancer and each backend)

    curl -s -m 3 -o /dev/null -w "lb=%{http_code}  " http://192.168.56.11/ ; curl -s -m 3 -o /dev/null -w "node2=%{http_code}  " http://192.168.56.12/ ; curl -s -m 3 -o /dev/null -w "node3=%{http_code}" http://192.168.56.13/ ; echo

## 2. Service state

    ansible webservers -b -m shell -a "systemctl is-active httpd; systemctl is-enabled httpd"

## 3. Recent logs

    ansible webservers -b -m shell -a "journalctl -u httpd -n 6 --no-pager"

## 4. Firewall

    ansible webservers -b -m shell -a "firewall-cmd --list-services"

## 5. SELinux

    ansible webservers -b -m shell -a "ausearch -m avc -ts recent 2>&1 | tail -n 3; ls -Z /var/www/html/index.html"

## 6. Config

    ansible webservers -b -m shell -a "httpd -t 2>&1"

## 7. Load balancer view

    ansible proxy -b -m shell -a "systemctl is-active haproxy; journalctl -u haproxy -n 8 --no-pager"

## Closing an incident

Only declare RESOLVED after the user-facing check through the load balancer returns 200 for at least 30 seconds:

    for i in $(seq 1 10); do echo "$(date +%T) lb=$(curl -s -m 3 -o /dev/null -w '%{http_code}' http://192.168.56.11/)"; sleep 3; done

## Lessons from incidents

- **INC-0001 (invalid Apache config):** `httpd -t` in step 6 pinpointed the bad file. Move bad files aside (`/root/inc-XXXX/`) instead of deleting them. HAProxy needs a few seconds of passing health checks after backends recover, so wait for step "Closing an incident" before posting RESOLVED.
- **INC-0002 (same invalid Apache config, repeat):** Restored in ~12 min using this order. A repeat means a prevention action is still open; check `docs/postmortems/` for open PREV items before closing. Closing loop quoting fixed.
- **INC-0003 (httpd stopped and disabled):** Step 2 showed `inactive` + `disabled`; step 3 showed a clean stop, not a crash. Fix with `systemctl enable --now httpd` so it also survives a reboot. `Restart=on-failure` does not cover deliberate stops.
