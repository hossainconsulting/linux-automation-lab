# INC-0001 stakeholder updates

- 19:50:00 Paged: intranet reported returning errors. Investigating.
- 21:26:53 Intranet down for all users. Running triage on web servers. Next update in 15 min.
- 21:27:48 Cause found: invalid Apache config file on node2 and node3. Removing it and restarting web service. Next update in 15 min.
- 21:28:10 RESOLVED: intranet restored (lb, node2, node3 all HTTP 200). Postmortem to follow.
- 21:33:05 Correction: 21:28:10 RESOLVED was logged before the load balancer recovered (LB returned 503). HAProxy marked node3/node2 UP at 21:28:08/21:28:09; LB confirmed HTTP 200 from 21:29:20. Incident closed.
