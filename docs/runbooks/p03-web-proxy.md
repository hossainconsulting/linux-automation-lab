# Runbook: load-balanced web tier and HAProxy reverse proxy (P03)

## Prerequisites
1. Managed nodes `node1` (proxy), `node2`, and `node3` (webservers) are online with P02 baseline applied (`ansible prod -m ping` succeeds).

## Deploy
1. Syntax check:
   ```bash
   ansible-playbook --syntax-check playbooks/p03-web-proxy.yml
   ansible-playbook --syntax-check playbooks/p03-verify.yml
   ```
2. Dry run:
   ```bash
   ansible-playbook --check --diff playbooks/p03-web-proxy.yml
   ```
3. Apply:
   ```bash
   ansible-playbook playbooks/p03-web-proxy.yml
   ```
4. Re-run to verify idempotency (expect `changed=0` across `node1`, `node2`, and `node3`):
   ```bash
   ansible-playbook playbooks/p03-web-proxy.yml
   ```

## Verify
Run the end-to-end verification playbook:
```bash
ansible-playbook playbooks/p03-verify.yml
```
Optionally probe directly from `rhce-dev`:
```bash
for i in 1 2 3 4; do curl -s http://192.168.56.11/ | grep "Served by"; done
```
Expect alternating `node2` and `node3` responses with SELinux `enforcing` on all three nodes.

After a clean run, snapshot `node1`–`node3` as `p03-web-proxy`.

## Lessons learned
- **Port 80 clash on cloned proxy node:** Because `node1` was linked-cloned from `clean-base` where `httpd` was already enabled from earlier lab work, `httpd` occupied `0.0.0.0:80` and prevented `haproxy.service` from starting (`Address already in use`). `roles/haproxy_lb` now checks `service_facts` and stops/disables `httpd` on proxy hosts before starting HAProxy.
- **Redundant `pidfile` directive on RHEL 9:** `haproxy.service` already passes a PID file argument to HAProxy 2.8, producing a config alert if `pidfile` is also set in `/etc/haproxy/haproxy.cfg`. Removing `pidfile` from the template keeps startup logs clean.
- **`group_vars` placement:** With inventory in `inventory/lab.ini` and playbooks in `playbooks/`, placing `webservers.yml` and `proxy.yml` in `inventory/group_vars/` ensures both role playbooks and standalone verification playbooks load group variables consistently.
