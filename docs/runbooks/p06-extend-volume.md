# P06 Runbook: Provision and Extend `/data/exports` (LVM + XFS)

Applies to: `webservers` (`node2`, `node3`)
Playbook: `playbooks/p06-storage.yml`

## 1. Confirm the Target Disk Before Touching Anything
Never run `pvcreate` or `mkfs` without verifying the device has no partitions or mountpoints:

    lsblk -o NAME,SIZE,TYPE,MOUNTPOINT
    sudo pvs && sudo vgs && sudo lvs

Confirm `/dev/sdb` is the unallocated 5 GB data disk (`sda` holds `rhel-root` and `rhel-swap`). The Ansible playbook enforces this with an `assert` on `ansible_facts['devices']['sdb']`.

## 2. Online Live Extend (Zero Downtime)
Check free extents in `vg_data` first (`sudo vgs vg_data`), then extend using either method:
- **Manual (`node2`):** `sudo lvextend -r -L +1G /dev/vg_data/lv_exports && df -h /data/exports`
- **Ansible (`node3`):** `ansible-playbook playbooks/p06-storage.yml -e lv_size=3g`

## 3. Rollback Note
XFS filesystems **cannot be shrunk**. Before any storage change, snapshot the VM or back up `/data/exports`. To revert to a smaller size, back up the data, unmount `/data/exports`, recreate `lv_exports` at the smaller size, format XFS, remount, and restore.
