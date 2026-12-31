# Day: tue (simulated first week)

## Standup (start of day)
- Yesterday: access confirmed on node1-node3; found that p01-clean is missing.
- Today: one site.yml for the whole estate; check drift, apply, prove changed=0.
- Blockers: no clean snapshot, so prove the repo matches the nodes instead of rebuilding.

## End of day
- Done: site.yml imports P02, P03, P04, P06, P07 and P08 in dependency order. The check run and the real apply both ended with changed=0 and failed=0 on node1-node3.
- What went wrong:
  - Vault decryption failed: I used ~/.vault_pass (an old RHCE practice file). The P04 runbook says the password file is .vault_pass in the repo root (gitignored). Read the runbook before guessing.
  - Drift on node3: lv_exports is 3.00g on the node but the repo said 2g. Ansible refused to shrink it ("Sorry, no shrinking of lv_exports without force=true") and node3 dropped out of the remaining plays. Fixed the repo (lv_size: 3g) instead of shrinking the volume.
- What I learned: the repo must describe the estate as it really is; when they disagree, find out which is right before changing either one. One failed host skips its later plays, so rerun after any fatal.
- Questions for my lead: should P01 bootstrap and P05 joiner/leaver ever join site.yml, or stay as separate, on-purpose runs?
