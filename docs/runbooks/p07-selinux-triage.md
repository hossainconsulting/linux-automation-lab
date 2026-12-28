# Runbook: SELinux and firewalld Service Outage Triage (P07)

Use this procedure when a web service fails to start or cannot be reached after a port or document root change. Never disable SELinux to make a service start.

## Five-command triage order

Run these in order on the affected host:

    getenforce
    journalctl -u httpd --no-pager -n 20
    sudo ausearch -m avc -ts recent </dev/null | tail -n 10
    ls -ldZ /srv/app/www /srv/app/www/index.html
    sudo firewall-cmd --list-ports

If `ausearch -ts recent` returns no matches, widen to `-ts today`.

## Persistent remediation

1. Label the non-standard TCP port for `httpd` (use `-m` if the port already belongs to another type, such as `transproxy_port_t`):

    sudo semanage port -a -t http_port_t -p tcp 8081 || sudo semanage port -m -t http_port_t -p tcp 8081

2. Register the file context rule for the custom document root and apply it:

    sudo semanage fcontext -a -t httpd_sys_content_t '/srv/app/www(/.*)?'
    sudo restorecon -Rv /srv/app/www

3. Restart the service and open the port permanently in `firewalld`:

    sudo systemctl restart httpd
    sudo firewall-cmd --permanent --add-port=8081/tcp
    sudo firewall-cmd --reload

## Verification

    getenforce
    curl -s http://<node-ip>:8081

Expected: `Enforcing` and an HTTP 200 response from the app.

## Automated rollout

For additional web servers, run:

    ansible-playbook playbooks/p07-selinux-firewall.yml
