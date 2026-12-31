# INC-0004 stakeholder updates

- 03:46:12 Paged: intranet reported returning errors. Investigating.
- 03:49:02 Confirmed symptom: LB 192.168.56.11 returns 000 (no answer); node2 and node3 return 200 directly. Web tier healthy, problem is on node1 (proxy).
- 03:54:24 Cause found: haproxy on node1 stopped and disabled (clean systemd stop, not a crash). Nothing listening on :80. Fix: rerun playbooks/p03-web-proxy.yml (haproxy_lb role ensures started + enabled).
- 04:01:56 RESOLVED: LB returns 200 (4/4), haproxy active and enabled on node1. Postmortem to follow.
