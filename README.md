# Help Desk Ticketing Lab

osTicket deployed on an Ubuntu Server VM with LAMP stack, SLA tiers, department routing, and documented ticket lifecycle scenarios — a hands-on ITSM portfolio project.

![osTicket Admin Dashboard](screenshots/03-osticket-admin-dashboard.png)

## What This Demonstrates

| Lab Section | Real-World Skill |
|-------------|-----------------|
| [VM setup with static IP, UFW firewall, SSH](docs/01-VM-Setup.md) | Linux server administration and network security |
| [Bash scripts for LAMP + osTicket install](docs/02-LAMP-Setup.md) | Infrastructure automation and scripting |
| [Departments, roles, and agent configuration](docs/04-Departments-Agents.md) | RBAC and organisational structure design |
| [SLA tiers (Sev-A/B/C) and help topic routing](docs/05-SLA-HelpTopics.md) | ITIL service level management and ticket routing |
| [Password reset ticket (Scenario 1)](docs/06-Ticket-Scenarios-1-3.md#scenario-1-password-reset) | Identity verification and SLA compliance |
| [New employee onboarding ticket (Scenario 2)](docs/06-Ticket-Scenarios-1-3.md#scenario-2-new-employee-onboarding) | Multi-step workflow coordination and checklist tracking |
| [Printer issue with department transfer (Scenario 3)](docs/06-Ticket-Scenarios-1-3.md#scenario-3-printer-issue-escalation--department-transfer) | Troubleshooting methodology and cross-department escalation |

## Environment

| Component | Version |
|-----------|---------|
| OS | Ubuntu Server 22.04 LTS |
| Web Server | Apache 2 |
| Database | MySQL 8.0 |
| Language | PHP 8.1 |
| Ticketing | osTicket v1.18.1 |

## Quick Start

```bash
# 1. Create an Ubuntu Server 22.04 VM (see docs/01-VM-Setup.md)

# 2. Install LAMP stack
sudo ./scripts/install-lamp.sh

# 3. Install osTicket
sudo ./scripts/install-osticket.sh

# 4. Complete the web installer at http://<VM_IP>/setup/
```

Both scripts are idempotent and safe to re-run. Passwords are configurable via environment variables:

```bash
MYSQL_ROOT_PASSWORD="YourPassword" OSTICKET_DB_PASSWORD="YourPassword" sudo -E ./scripts/install-lamp.sh
```

## Ticket Scenarios

### Scenario 1: Password Reset

User locked out after vacation. Agent verifies identity, resets password, resolves within Sev-C SLA.

<details>
<summary>Screenshots</summary>

| Step | Screenshot |
|------|-----------|
| Ticket created | ![](screenshots/06-s1-ticket-confirmation.png) |
| Agent queue | ![](screenshots/06-s1-ticket-queue.png) |
| Ticket detail with SLA | ![](screenshots/06-s1-ticket-detail.png) |
| Internal note | ![](screenshots/06-s1-internal-note.png) |
| Reply to user | ![](screenshots/06-s1-reply-posted.png) |
| Resolved | ![](screenshots/06-s1-closed-ticket.png) |

</details>

### Scenario 2: New Employee Onboarding

Multi-step onboarding request with checklist tracking across AD, email, file shares, and facilities.

<details>
<summary>Screenshots</summary>

| Step | Screenshot |
|------|-----------|
| Ticket created | ![](screenshots/06-s2-ticket-confirmation.png) |
| Agent queue | ![](screenshots/06-s2-ticket-queue.png) |
| Ticket detail with Sev-B SLA | ![](screenshots/06-s2-ticket-detail.png) |
| Ticket claimed | ![](screenshots/06-s2-ticket-claim.png) |
| Onboarding checklist | ![](screenshots/06-s2-internal-note-checklist.png) |
| Reply and thread | ![](screenshots/06-s2-reply-and-note-thread.png) |
| Resolved | ![](screenshots/06-s2-closed-tickets.png) |

</details>

### Scenario 3: Printer Issue (Escalation)

Hardware ticket triaged by IT Support, diagnosed as network issue, transferred to Network Operations for resolution. Demonstrates cross-department escalation.

<details>
<summary>Screenshots</summary>

| Step | Screenshot |
|------|-----------|
| Agent queue | ![](screenshots/06-s3-ticket-queue.png) |
| Ticket claimed | ![](screenshots/06-s3-ticket-claim.png) |
| Transferred to Network Ops | ![](screenshots/06-s3-transfer-to-network-ops.png) |
| Network Ops queue | ![](screenshots/06-s3-mike-johnson-queue.png) |
| Resolved | ![](screenshots/06-s3-closed-ticket.png) |

</details>

## Configuration Highlights

**Departments:** IT Support, Network Operations, Security

**Roles:** Help Desk Manager (full permissions), IT Support Agent (limited scope)

**SLA Tiers:**

| Plan | Grace Period | Schedule |
|------|-------------|----------|
| Sev-A | 1 hour | 24/7 |
| Sev-B | 4 hours | Business hours |
| Sev-C | 8 hours | Business hours |

**Help Topics:** Password Reset, Hardware Issue, New Employee Onboarding, Security Incident — each auto-routes to the correct department and SLA.

<details>
<summary>Configuration screenshots</summary>

| Config | Screenshot |
|--------|-----------|
| Departments | ![](screenshots/04-departments-list.png) |
| Roles | ![](screenshots/04-roles-list.png) |
| SLA plans | ![](screenshots/05-sla-plans-list.png) |
| Help topics | ![](screenshots/05-help-topics-list.png) |

</details>

## Repo Structure

```
Help-Desk-Ticketing-Lab/
├── docs/
│   ├── 01-VM-Setup.md              # Ubuntu Server VM creation
│   ├── 02-LAMP-Setup.md            # Apache, MySQL, PHP installation
│   ├── 03-osTicket-Setup.md        # osTicket install + web wizard
│   ├── 04-Departments-Agents.md    # Org structure configuration
│   ├── 05-SLA-HelpTopics.md       # SLA tiers and ticket routing
│   └── 06-Ticket-Scenarios-1-3.md  # Full ticket lifecycle walkthroughs
├── scripts/
│   ├── install-lamp.sh             # Automated LAMP stack installer
│   └── install-osticket.sh         # Automated osTicket installer
└── screenshots/                    # Evidence screenshots for every step
```

## Documentation

Each guide builds on the previous one:

1. **[VM Setup](docs/01-VM-Setup.md)** — Create Ubuntu Server VM with networking and firewall
2. **[LAMP Setup](docs/02-LAMP-Setup.md)** — Install Apache, MySQL, PHP using the automation script
3. **[osTicket Setup](docs/03-osTicket-Setup.md)** — Install osTicket and complete the web wizard
4. **[Departments & Agents](docs/04-Departments-Agents.md)** — Configure departments, roles, teams, and agents
5. **[SLA & Help Topics](docs/05-SLA-HelpTopics.md)** — Set up SLA tiers and automatic ticket routing
6. **[Ticket Scenarios 1-3](docs/06-Ticket-Scenarios-1-3.md)** — Walk through complete ticket lifecycles
