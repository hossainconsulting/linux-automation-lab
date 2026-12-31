# Day: mon (simulated first week)

## Standup (start of day)
- Yesterday: P01-P11 complete; P11 merged to main (c7afbb5).
- Today: get access, read the runbooks, confirm I can restore the estate.
- Blockers: none at start.

## End of day
- Done: branch p12-capstone created; daily-note template in docs/templates/standup.md; read 10 runbooks, 9 tickets, CHG-0009 and 3 postmortems.
- What went wrong:
  - First access check failed: node1-node3 returned "No route to host". They were powered off; started headless, reachable after about 2-3 minutes.
  - Pasted a PowerShell block into the rhce-dev bash terminal. Check which window is active before pasting.
  - The p01-clean snapshot does not exist on any node (node1/node3 start at p04-users-sudo, node2 at p02-baseline). The P01 live snapshot likely never saved, so a from-scratch rebuild is not possible from snapshots.
- What I learned: verify backups and snapshots exist before you need them; a documented snapshot is not proof.
- Questions for my lead: should node rebuilds come from a template image instead of snapshots?
