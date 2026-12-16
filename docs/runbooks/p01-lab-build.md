# Runbook: rebuild a managed node (P01)

1. Clone from the control node's `clean-base` snapshot (linked clone), 1536 MB RAM, 1 CPU, NIC2 on internal network `labnet`.
2. Delete every NAT port-forward rule copied from the control node and add a unique one (node1 2223, node2 2224, node3 2225). Copied rules clash with the control node's port 2201.
3. On the node, set a unique hostname, regenerate `/etc/machine-id` and SSH host keys, and give `enp0s8` a static IP of 192.168.56.1N/24.
4. From control, run `ssh-copy-id -i ~/.ssh/id_ed25519_lab.pub hemayet@nodeN`.
5. Run `ansible-playbook playbooks/p01-bootstrap.yml` with `remote_user = hemayet`, then switch `ansible.cfg` to `remote_user = ansible`.
6. Verify with `ansible prod -m ping`, rerun the bootstrap (expect `changed=0`), and take a snapshot.

## Lessons learned
- A clone inherits all port-forward rules. The duplicate rule broke SSH to the control node ("Connection reset") until it was removed.
- Check `hostname` before pasting per-node commands. Running the wrong block gave two nodes the same identity.
