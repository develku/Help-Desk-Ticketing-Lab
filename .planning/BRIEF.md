# Help-Desk-Ticketing-Lab

**One-liner**: osTicket deployment on a Linux VM with SLA configuration, ticket lifecycle documentation, and screenshots — demonstrating ITSM skills for IT Support roles.

## Problem

Every IT Support job listing requires ticketing/ITSM experience (Jira, ServiceNow, Zendesk, osTicket). The resume mentions "Jira Service Management" but has no portfolio project backing it up. This lab provides hands-on practice with a real ticketing system and creates a portfolio piece with screenshots proving the skill.

## Success Criteria

How we know it worked:

- [ ] osTicket installed and running on Ubuntu Server VM (LAMP stack)
- [ ] Departments configured (IT Support, Network, Security)
- [ ] SLA tiers configured (Sev-A: 1hr, Sev-B: 4hr, Sev-C: 8hr)
- [ ] Help topics and categories set up (password reset, hardware, network, software)
- [ ] Full ticket lifecycle documented with screenshots (create → assign → work → resolve → close)
- [ ] At least 6 sample ticket scenarios walked through
- [ ] Install automation script (Bash) for repeatable deployment
- [ ] README clearly demonstrates ITSM skills for hiring managers

## Constraints

- Linux VM (Ubuntu Server 22.04 or 24.04) on existing hypervisor
- osTicket (open-source, free)
- LAMP stack (Apache, MySQL, PHP)
- Standalone — no AD-Lab dependency
- All screenshots taken from actual running deployment

## Out of Scope

- LDAP/AD integration
- Email piping (inbound email → ticket creation)
- osTicket plugins or customisation beyond core config
- Multi-site or high-availability setup
- Paid ticketing platforms (ServiceNow, Zendesk)
