# INC-0002 stakeholder updates

- 21:51:17 Paged: intranet reported returning errors. Investigating.
- 21:55:03 Intranet reported down. Running standard triage on web tier. Next update in 15 min.
- 22:02:26 Cause found: invalid Apache config file (zz-broken.conf) on node2 and node3, same as INC-0001. Moving it aside and restarting web service. Next update in 15 min.
- 22:04:11 RESOLVED: intranet restored; LB returned HTTP 200 on every check from 22:03:43 to 22:04:11 (30s). Postmortem to follow.
