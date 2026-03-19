# SLA Plans, Help Topics, and Ticket Routing Configuration

This guide walks through configuring osTicket's SLA tiers, help topics, and automatic ticket routing. These settings mirror a real ITIL-aligned IT Support environment where every ticket is categorised, prioritised, and routed to the right team automatically.

---

## Prerequisites

Before proceeding, make sure you have completed the following:

- Departments, agents, roles, and teams configured (see `docs/04-Departments-Agents.md`)
- Admin panel accessible at `http://VM_IP/scp/`
- Logged in with your admin account

---

## Overview

By the end of this guide you will have:

| Component       | What You'll Create                                                                |
|-----------------|-----------------------------------------------------------------------------------|
| **SLA Plans**   | Sev-A (1 hr / 24x7), Sev-B (4 hr / business hours), Sev-C (8 hr / business hours) |
| **Help Topics** | 8 topics mapped to departments and SLA tiers                                      |

---

## Part 1: Configure SLA Plans

SLA (Service Level Agreement) plans define how quickly a ticket must be resolved. osTicket tracks SLA breach and can escalate tickets that exceed their grace period.

### Navigate to SLA Plans

**Admin Panel** > **Manage** > **SLA Plans**

![SLA Plans page](../screenshots/05-sla-plans-page.png)

### SLA Plan 1: Sev-A (Critical)

1. Click **Add New SLA Plan**
2. Fill in the details:

   | Field        | Value       |
   |--------------|-------------|
   | Name         | `Sev-A`     |
   | Grace Period | `1` (hours) |
   | Schedule     | `24/7`      |
   | Status       | `Active`    |

3. Click **Add Plan**

> **When to use Sev-A:** Entire network down, server outage, active security breach — anything that stops work for a large number of users.

![Sev-A SLA plan form](../screenshots/05-sla-sev-a-form.png)

### SLA Plan 2: Sev-B (High)

1. Click **Add New SLA Plan**
2. Fill in the details:

   | Field        | Value                                          |
   |--------------|------------------------------------------------|
   | Name         | `Sev-B`                                        |
   | Grace Period | `4` (hours)                                    |
   | Schedule     | `Monday - Friday 8am - 5pm with U.S. Holidays` |
   | Status       | `Active`                                       |

3. Click **Add Plan**

> **When to use Sev-B:** Department printer down, shared drive inaccessible, VPN not working for a team — impactful but not organisation-wide.

![Sev-B SLA plan form](../screenshots/05-sla-sev-b-form.png)

### SLA Plan 3: Sev-C (Normal)

1. Click **Add New SLA Plan**
2. Fill in the details:

   | Field        | Value                                          |
   |--------------|------------------------------------------------|
   | Name         | `Sev-C`                                        |
   | Grace Period | `8` (hours)                                    |
   | Schedule     | `Monday - Friday 8am - 5pm with U.S. Holidays` |
   | Status       | `Active`                                       |

3. Click **Add Plan**

> **When to use Sev-C:** Password reset, software install request, general inquiry — standard day-to-day tickets that do not block work.

You should now have three SLA plans listed.

![SLA Plans list showing all three plans](../screenshots/05-sla-plans-list.png)

---

## Part 2: Configure Help Topics

Help topics are what users select when submitting a ticket. Each help topic maps to a department and an SLA plan, so tickets are automatically routed and prioritised the moment they are created.

### Navigate to Help Topics

**Admin Panel** > **Manage** > **Help Topics**

You will see a few default help topics (Feedback, General Inquiry, Report a Problem, Report a Problem / Access Issue). We will add eight new topics.

![Default help topics list](../screenshots/05-help-topics-default-list.png)
---

### Help Topic 1: Password Reset

1. Click **Add New Help Topic**
2. In the **Help Topic Information** tab:

   | Field        | Value                 |
   |--------------|-----------------------|
   | Topic        | `Password Reset`      |
   | Status       | `Active`              |
   | Type         | `Public`              |
   | Parent Topic | `— Top-Level Topic —` |

3. In the **New Ticket Options** tab:

   | Field          | Value         |
   |----------------|---------------|
   | Department     | `IT Support`  |
   | Priority       | `Low`         |
   | SLA Plan       | `Sev-C`       |
   | Auto-assign To | (leave blank) |

4. Click **Add Topic**

![Password Reset help topic — New Ticket Options](../screenshots/05-help-topic-password-reset.png)

---

### Help Topic 2: Hardware Issue

1. Click **Add New Help Topic**
2. In the **Help Topic Information** tab:

   | Field  | Value            |
   |--------|------------------|
   | Topic  | `Hardware Issue` |
   | Status | `Active`         |
   | Type   | `Public`         |

3. In the **New Ticket Options** tab:

   | Field      | Value        |
   |------------|--------------|
   | Department | `IT Support` |
   | Priority   | `Normal`     |
   | SLA Plan   | `Sev-B`      |

4. Click **Add Topic**

---

### Help Topic 3: Software Installation

1. Click **Add New Help Topic**
2. In the **Help Topic Information** tab:

   | Field  | Value                   |
   |--------|-------------------------|
   | Topic  | `Software Installation` |
   | Status | `Active`                |
   | Type   | `Public`                |

3. In the **New Ticket Options** tab:

   | Field      | Value        |
   |------------|--------------|
   | Department | `IT Support` |
   | Priority   | `Low`        |
   | SLA Plan   | `Sev-C`      |

4. Click **Add Topic**

---

### Help Topic 4: Network / VPN Issue

1. Click **Add New Help Topic**
2. In the **Help Topic Information** tab:

   | Field  | Value                 |
   |--------|-----------------------|
   | Topic  | `Network / VPN Issue` |
   | Status | `Active`              |
   | Type   | `Public`              |

3. In the **New Ticket Options** tab:

   | Field      | Value                |
   |------------|----------------------|
   | Department | `Network Operations` |
   | Priority   | `Normal`             |
   | SLA Plan   | `Sev-B`              |

4. Click **Add Topic**

---

### Help Topic 5: New Employee Onboarding

1. Click **Add New Help Topic**
2. In the **Help Topic Information** tab:

   | Field  | Value                     |
   |--------|---------------------------|
   | Topic  | `New Employee Onboarding` |
   | Status | `Active`                  |
   | Type   | `Public`                  |

3. In the **New Ticket Options** tab:

   | Field      | Value        |
   |------------|--------------|
   | Department | `IT Support` |
   | Priority   | `Normal`     |
   | SLA Plan   | `Sev-B`      |

4. Click **Add Topic**

---

### Help Topic 6: Email Issue

1. Click **Add New Help Topic**
2. In the **Help Topic Information** tab:

   | Field  | Value         |
   |--------|---------------|
   | Topic  | `Email Issue` |
   | Status | `Active`      |
   | Type   | `Public`      |

3. In the **New Ticket Options** tab:

   | Field      | Value        |
   |------------|--------------|
   | Department | `IT Support` |
   | Priority   | `Normal`     |
   | SLA Plan   | `Sev-B`      |

4. Click **Add Topic**

---

### Help Topic 7: Security Incident

1. Click **Add New Help Topic**
2. In the **Help Topic Information** tab:

   | Field  | Value               |
   |--------|---------------------|
   | Topic  | `Security Incident` |
   | Status | `Active`            |
   | Type   | `Public`            |

3. In the **New Ticket Options** tab:

   | Field      | Value       |
   |------------|-------------|
   | Department | `Security`  |
   | Priority   | `Emergency` |
   | SLA Plan   | `Sev-A`     |

4. Click **Add Topic**

> **Why Emergency priority?** Security incidents require immediate attention. Setting Emergency priority ensures the ticket appears at the top of every queue and triggers assignment alerts.

![Security Incident help topic — Security dept and Sev-A SLA](../screenshots/05-help-topic-security-incident.png)
---

### Help Topic 8: Other / General Inquiry

1. Click **Add New Help Topic**
2. In the **Help Topic Information** tab:

   | Field  | Value                     |
   |--------|---------------------------|
   | Topic  | `Other / General Inquiry` |
   | Status | `Active`                  |
   | Type   | `Public`                  |

3. In the **New Ticket Options** tab:

   | Field      | Value        |
   |------------|--------------|
   | Department | `IT Support` |
   | Priority   | `Low`        |
   | SLA Plan   | `Sev-C`      |

4. Click **Add Topic**

---

![Help Topics list showing all 8 new topics](../screenshots/05-help-topics-list.png)
---

## Part 3: Set the Default SLA for New Tickets

Configure the fallback SLA applied to tickets that don't match a help topic with a specific SLA.

### Navigate to Ticket Settings

**Admin Panel** > **Settings** > **Tickets**

Under the **Settings** tab, update:

| Field       | Value   |
|-------------|---------|
| Default SLA | `Sev-C` |

Click **Save Changes**.

> **Why Sev-C as default?** Low-severity is a safe fallback. Agents can manually escalate if a ticket comes in without a help topic that maps to a higher SLA.

![Ticket Settings — Default SLA set to Sev-C](../screenshots/05-ticket-settings-default-sla.png)
---

## Summary

### SLA Plans

| Plan  | Grace Period | Schedule       | Use Case                                                   |
|-------|--------------|----------------|------------------------------------------------------------|
| Sev-A | 1 hour       | 24/7           | Critical — network down, server outage, security breach    |
| Sev-B | 4 hours      | Business hours | High — department-level impact, VPN, printer, shared drive |
| Sev-C | 8 hours      | Business hours | Normal — password reset, software install, general inquiry |

### Help Topics and Routing

| Help Topic              | Department         | SLA   | Priority  |
|-------------------------|--------------------|-------|-----------|
| Password Reset          | IT Support         | Sev-C | Low       |
| Hardware Issue          | IT Support         | Sev-B | Normal    |
| Software Installation   | IT Support         | Sev-C | Low       |
| Network / VPN Issue     | Network Operations | Sev-B | Normal    |
| New Employee Onboarding | IT Support         | Sev-B | Normal    |
| Email Issue             | IT Support         | Sev-B | Normal    |
| Security Incident       | Security           | Sev-A | Emergency |
| Other / General Inquiry | IT Support         | Sev-C | Low       |

### How Routing Works

When a user submits a ticket and selects a help topic:

1. osTicket reads the **Department** set on that help topic and routes the ticket there
2. osTicket applies the **SLA Plan** set on that help topic
3. osTicket sets the **Priority** set on that help topic
4. The ticket appears in the queue of the assigned department's agents

If the SLA grace period is exceeded without resolution, the ticket is flagged as **overdue** and agents receive an alert.

---

## Verify Routing

Test that routing works end-to-end before moving to ticket scenarios:

1. Open a new browser tab and go to `http://VM_IP` (the end-user portal)
2. Click **Open a New Ticket**
3. Fill in a test user email and name
4. Select **Security Incident** as the help topic
5. Submit the ticket
6. Log in to the admin panel and verify:
   + The ticket appears in the **Security** department queue
   + The SLA shows **Sev-A**
   + The priority shows **Emergency**

![Test ticket in Security queue — Sev-A SLA and Emergency priority](../screenshots/05-verify-routing-test-ticket.png)

---

**Next step:** Walk through ticket lifecycle scenarios (see `docs/06-Ticket-Scenarios-1-3.md`).
