# Day: thu (simulated first week)

## Standup (start of day)
- Yesterday: CHG-0010 rolled out (serial:1, httpd -t, health check); LB 200 on 90 of 90 polls; CI lint green on PR #7.
- Today: on call. Respond to whatever breaks, using the triage runbook.
- Blockers: none.

## End of day
- Done: INC-0004 (unannounced) resolved in ~15m 44s. HAProxy on node1 had been stopped and disabled; restored by rerunning playbooks/p03-web-proxy.yml. Postmortem in docs/postmortems/INC-0004.md.
- What went wrong:
  - Logged my first symptom update with a placeholder and had to correct it. Write the real observation the first time.
  - Clocks on rhce-dev and node1 disagree with each other and with real time, so my timeline is approximate.
  - PREV-007 (scheduled drift check) from P10 is still open; it would have caught this.
- What I learned: compare the LB with direct backend checks first, which splits the problem in half in one command. serial:1 protects the web tier but not the proxy; node1 is a single point of failure.
- Questions for my lead: is a second proxy with keepalived worth it here, or do we accept the risk and rely on monitoring?
