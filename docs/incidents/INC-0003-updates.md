# INC-0003 stakeholder updates

- 22:13:40 Paged: intranet reported returning errors. Investigating.
- 22:14:29 Intranet reported down. Running standard triage on web tier. Next update in 15 min.
- 22:18:13 Cause found: httpd was stopped and disabled on node2 and node3 (clean stop, no crash). Re-enabling and starting web service. Next update in 15 min.
- 22:22:49 RESOLVED: intranet restored; httpd active and enabled on node2 and node3; LB returned HTTP 200 on every check from 22:22:21 to 22:22:49 (30s). Postmortem to follow.
