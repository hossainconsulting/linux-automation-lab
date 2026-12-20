# Linux Automation Lab

Hands-on RHEL 9 and Ansible projects, written as tickets for a fictional company (Northside Logistics). Lab projects, not paid work.

## Lab
| Host | Role | IP |
|---|---|---|
| control (rhce-dev) | Ansible control node | 192.168.56.10 |
| node1 | proxy | 192.168.56.11 |
| node2 | webserver | 192.168.56.12 |
| node3 | webserver | 192.168.56.13 |

RHEL 9, ansible-core 2.14, VirtualBox linked clones on an internal network.

## Projects
- [x] **P01: Stand up the managed-node estate**: three nodes, an `ansible` service account with key login and validated sudoers, and an idempotent bootstrap (second run `changed=0`). See `playbooks/p01-bootstrap.yml` and `docs/runbooks/p01-lab-build.md`.

## Contributors

- **Hemayet Hossain** — owner, decision-maker and maintainer.
- **Google Antigravity** — AI-assisted contributor (Chief of Platform & Integration) for authorised repository work under Hemayet Hossain's direction, including cross-VM and MCP integrations, cloud platform orchestration, browser verification, and project-based Architect skills development. Antigravity works through Hemayet's authorised tools and GitHub access; this credit does not represent a separate GitHub user or collaborator invitation.
