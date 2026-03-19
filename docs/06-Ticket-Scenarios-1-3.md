# Ticket Lifecycle Scenarios 1-3

This guide walks through three complete ticket lifecycle scenarios on your osTicket instance. Each scenario follows a ticket from end-user submission through agent triage, work, and resolution -- demonstrating real IT Support workflows.

**Before you start:**

- End-user portal: `http://VM_IP` (submit tickets as end users)
- Agent panel: `http://VM_IP/scp/` (handle tickets as agents)
- Departments, SLAs, and help topics configured (see docs 04 and 05)

> **Tip:** If you get "This action requires a lock. Please try again!" when posting notes or replies, go to **Admin Panel > Settings > Tickets** and set **Lock Semantics** to **Disable**. In a lab environment with a single agent, ticket locking is unnecessary and can block your workflow.

---

## Scenario 1: Password Reset

| Field      | Value                           |
|------------|---------------------------------|
| Help Topic | Password Reset                  |
| SLA        | Sev-C (8 hours, business hours) |
| Department | IT Support                      |
| Priority   | Low                             |
| Agent      | Jane Smith                      |

**Situation:** Karen Hart from Accounting just returned from a 2-week vacation and is locked out of her Windows account. She needs a password reset to get back to work.

---

### Step 1: Create the Ticket (End-User Portal)

1. Open a new browser tab (or incognito window) and go to `http://VM_IP`
2. Click **Open a New Ticket**
3. Fill in the form:

   | Field         | Value                           |
   |---------------|---------------------------------|
   | Email Address | `karen.hart@example.com`        |
   | Full Name     | `Karen Hart`                    |
   | Help Topic    | `Password Reset`                |
   | Issue Summary | `Locked out of Windows account` |

4. In the message body, type:

   > I just returned from a 2-week vacation and my password has expired. I cannot log in to my workstation. I've tried my old password several times but it says the account is locked. Employee ID: EMP-1042. Please help -- I have month-end reports due today.

5. Click **Create Ticket**
6. Note the ticket number on the confirmation page

![Ticket confirmation page showing Karen Hart's support request was created](../screenshots/06-s1-ticket-confirmation.png)

---

### Step 2: View and Triage the Ticket (Agent Panel -- Jane Smith)

1. Log in to the agent panel (`http://VM_IP/scp/`) as **Jane Smith**
2. You should see Karen's ticket in the **IT Support** department queue
3. Notice the automatic routing:
   + Department: **IT Support** (set by the Password Reset help topic)
   + SLA: **Sev-C** (8-hour grace period)
   + Priority: **Low**

![IT Support ticket queue showing Karen's ticket with Low priority](../screenshots/06-s1-ticket-queue.png)

1. Click on the ticket to open it
2. Review the ticket details -- note the SLA countdown timer, help topic, and priority

![Ticket detail view showing SLA timer, priority, department, and help topic](../screenshots/06-s1-ticket-detail.png)

---

### Step 3: Work the Ticket

**Post an internal note** (visible only to agents, not the end user):

1. Click the **Post Internal Note** tab
2. Type:

   > Verified employee ID EMP-1042 in HR system -- confirmed Karen Hart, Accounting department. Account is locked due to expired password (last changed 45 days ago, policy is 90 days but she was on leave). Proceeding with password reset per SOP-PWD-001.

3. Click **Post Note**

![Internal note tab open with verification details](../screenshots/06-s1-internal-note.png)

**Post a reply to Karen:**

1. Click the **Post Reply** tab
2. Type:

   > Hi Karen,
   >
   > Welcome back! I've reset your password and unlocked your account. Your temporary password has been sent to your manager for security purposes.
   >
   > When you log in, Windows will prompt you to create a new password. Make sure it meets our requirements: at least 12 characters, with uppercase, lowercase, numbers, and a special character.
   >
   > Let me know if you have any trouble logging in.
   >
   > Thanks,
   > Jane Smith
   > IT Support

3. Click **Post Reply**

![Reply posted to Karen with password reset confirmation visible in the ticket thread](../screenshots/06-s1-reply-posted.png)

---

### Step 4: Resolve the Ticket

1. At the top of the ticket, click the **status dropdown** and select **Resolved**

![Ticket status dropdown showing Resolved option](../screenshots/06-s1-resolve-status.png)

1. Verify the ticket appears in the **Closed** queue with the full lifecycle:
   + Karen's original submission
   + Jane's internal note (verification)
   + Jane's reply (resolution)
   + Status change to Resolved

![Closed tickets list showing Karen's ticket resolved by Jane Smith](../screenshots/06-s1-closed-ticket.png)

---

### What This Demonstrates

> **Basic ticket lifecycle and SLA tracking.** This is the bread-and-butter of IT Support -- a user has a common problem, the agent verifies identity, follows the SOP, resolves the issue, and communicates clearly. The internal note shows that the agent documented their verification step (important for audit trails). The SLA timer shows the ticket was resolved within the 8-hour Sev-C window.

---

## Scenario 2: New Employee Onboarding

| Field      | Value                           |
|------------|---------------------------------|
| Help Topic | New Employee Onboarding         |
| SLA        | Sev-B (4 hours, business hours) |
| Department | IT Support                      |
| Priority   | Normal                          |
| Agent      | Jane Smith                      |

**Situation:** David Chen, an HR Manager, is submitting a ticket to set up IT resources for a new hire who starts Monday. This requires coordination across multiple systems and has a hard deadline.

---

### Step 1: Create the Ticket (End-User Portal)

1. Open the end-user portal at `http://VM_IP`
2. Click **Open a New Ticket**
3. Fill in the form:

   | Field         | Value                                        |
   |---------------|----------------------------------------------|
   | Email Address | `david.chen@example.com`                     |
   | Full Name     | `David Chen`                                 |
   | Help Topic    | `New Employee Onboarding`                    |
   | Issue Summary | `New hire starting Monday -- IT setup needed` |

4. In the message body, type:

   > We have a new employee starting Monday, 2026-03-24. Please set up the following:
   >
   > **Employee details:**
   > + Name: Maria Rodriguez
   > + Department: Marketing
   > + Manager: Lisa Park
   > + Start date: Monday 2026-03-24
   >
   > **What's needed:**
   > + Windows laptop
   > + Email account
   > + Access to shared Marketing drive (S:\Marketing)
   > + Microsoft Office
   > + Building access badge
   >
   > Please have everything ready by Friday so we can verify before her start date. Thank you.

5. Click **Create Ticket**
6. Note the ticket number

![Ticket confirmation page for David Chen's onboarding request](../screenshots/06-s2-ticket-confirmation.png)

---

### Step 2: View and Triage the Ticket (Agent Panel -- Jane Smith)

1. Log in as **Jane Smith** at `http://VM_IP/scp/`
2. Find the onboarding ticket in the IT Support queue
3. Notice:
   + SLA: **Sev-B** (4 hours -- tighter than the password reset)
   + Priority: **Normal**
   + This ticket has a real deadline (Friday before Monday start)

![Onboarding ticket in queue with Normal priority](../screenshots/06-s2-ticket-queue.png)

1. Open the ticket and review the details -- note the Sev-B SLA and help topic

![Ticket detail showing Sev-B SLA, Normal priority, and New Employee Onboarding help topic](../screenshots/06-s2-ticket-detail.png)

1. **Assign the ticket to yourself** (Jane Smith) -- click the **Assign** icon in the action bar, then click **Claim**

![Claim dialog confirming ticket assignment to Jane Smith](../screenshots/06-s2-ticket-claim.png)

---

### Step 3: Work the Ticket

**Post an internal note** with an onboarding checklist:

1. Click **Post Internal Note**
2. Type:

   > **Onboarding checklist -- Maria Rodriguez (Marketing)**
   >
   > + [x] Windows laptop provisioned -- Asset #LAP-0847, wiped and reimaged
   > + [x] AD account created: maria.rodriguez
   > + [x] Email configured: <maria.rodriguez@example.com>
   > + [x] Added to SG-Marketing security group (S:\Marketing access)
   > + [x] Microsoft Office 365 license assigned and installed
   > + [ ] Building badge -- request submitted to Facilities (Ticket #FAC-2847)
   >
   > All IT items complete. Waiting on Facilities for building badge.

3. Click **Post Note**

![Internal note with onboarding checklist showing progress](../screenshots/06-s2-internal-note-checklist.png)

**Post a reply to David:**

1. Click **Post Reply**
2. Type:

   > Hi David,
   >
   > Maria's IT setup is complete. Here's a summary of what's been provisioned:
   >
   > + **Laptop:** HP ProBook 450, Asset #LAP-0847 (will be at her desk Monday)
   > + **Username:** maria.rodriguez
   > + **Email:** <maria.rodriguez@example.com>
   > + **Temporary password:** Sent to you separately via secure message
   > + **Network access:** Marketing shared drive (S:\Marketing) is accessible
   > + **Software:** Microsoft Office is installed and activated
   >
   > **Building badge:** I've submitted a request to Facilities -- Maria can pick up her badge at the front desk Monday morning.
   >
   > Everything else is ready for her start date. Let me know if anything else is needed.
   >
   > Thanks,
   > Jane Smith
   > IT Support

3. Click **Post Reply**

![Ticket thread showing internal note checklist and reply to David](../screenshots/06-s2-reply-and-note-thread.png)

---

### Step 4: Resolve the Ticket

1. Change the ticket status to **Resolved**

![Closed tickets list showing both Scenario 1 and Scenario 2 resolved](../screenshots/06-s2-closed-tickets.png)

---

### What This Demonstrates

> **Structured work with checklists and deadline management.** Onboarding tickets are one of the most common multi-step workflows in IT Support. This scenario shows the agent using a checklist to track progress across multiple systems (AD, email, file shares, assets, facilities), communicating clearly with the requestor, and cross-referencing external requests (Facilities). The Sev-B SLA adds time pressure that mirrors real onboarding deadlines.

---

## Scenario 3: Printer Issue (Escalation / Department Transfer)

| Field      | Value                                                       |
|------------|-------------------------------------------------------------|
| Help Topic | Hardware Issue                                              |
| SLA        | Sev-B (4 hours, business hours)                             |
| Department | IT Support > Network Operations (transferred)               |
| Priority   | Normal                                                      |
| Agents     | Jane Smith (IT Support) > Mike Johnson (Network Operations) |

**Situation:** Tom Brooks from Sales reports that the 3rd floor printer is not printing. Jane troubleshoots and discovers it's actually a network issue, so she transfers the ticket to Network Operations. Mike investigates and resolves it.

This scenario demonstrates **ticket escalation and department transfer** -- a critical ITSM skill.

---

### Step 1: Create the Ticket (End-User Portal)

1. Open the end-user portal at `http://VM_IP`
2. Click **Open a New Ticket**
3. Fill in the form:

   | Field         | Value                            |
   |---------------|----------------------------------|
   | Email Address | `tom.brooks@example.com`         |
   | Full Name     | `Tom Brooks`                     |
   | Help Topic    | `Hardware Issue`                 |
   | Issue Summary | `3rd floor printer not printing` |

4. In the message body, type:

   > The HP LaserJet on the 3rd floor (near room 312) is not printing. Multiple people in Sales have tried printing to it -- jobs go to the queue but nothing comes out. The printer display shows "Ready" and has paper loaded.
   >
   > We've already tried:
   > + Restarting the printer
   > + Clearing the print queue on our workstations
   > + Checking for paper jams (none found)
   >
   > This printer is used by the entire Sales team. We need it working for client proposals going out today.

5. Click **Create Ticket**

---

### Step 2: Initial Triage (Agent Panel -- Jane Smith, IT Support)

1. Log in as **Jane Smith**
2. Open the ticket from the IT Support queue

![Printer ticket in IT Support queue with Normal priority](../screenshots/06-s3-ticket-queue.png)

1. Claim the ticket to assign it to yourself

![Claim dialog for the printer issue ticket](../screenshots/06-s3-ticket-claim.png)

1. Jane investigates and discovers the root cause is network-related. Post an **internal note**:

   > **Troubleshooting notes:**
   > + Checked print spooler service on print server -- running normally
   > + Printer drivers are current (HP Universal Print Driver v7.1)
   > + Attempted ping to printer IP (10.0.30.50) -- **request timed out**
   > + Other devices on the 3rd floor subnet are reachable
   > + Printer was working yesterday per user
   >
   > **Assessment:** This is not a hardware or driver issue. The printer is unreachable on the network, likely a switch port or cabling problem. Transferring to Network Operations for investigation.

2. Click **Post Note**

---

### Step 3: Transfer to Network Operations

1. From the ticket thread view, click the **Transfer** button in the action icons at the top of the ticket
2. Select department: **Network Operations**
3. Add a transfer note: "Network connectivity issue -- printer IP 10.0.30.50 unreachable"
4. Click **Transfer**

> **Tip:** If you don't see a Transfer button, the agent's role is missing the **Transfer** permission. Go to **Admin Panel > Agents > Roles > IT Support Agent > Permissions** and enable **Transfer**, then refresh the ticket page.

![Ticket transferred to Network Operations department successfully](../screenshots/06-s3-transfer-to-network-ops.png)

---

### Step 4: Resolve the Issue (Agent Panel -- Mike Johnson, Network Operations)

1. Log out of Jane's account and log in as **Mike Johnson**
2. Find the transferred ticket in the **Network Operations** queue

![Mike Johnson's agent panel showing the transferred printer ticket](../screenshots/06-s3-mike-johnson-queue.png)

1. Mike investigates and posts an **internal note**:

   > **Network investigation:**
   > + Traced printer (10.0.30.50) to Switch SW-3F, Port 24
   > + Port 24 showing CRC errors and input errors -- likely bad cable or connector
   > + Reseated RJ45 cable at both patch panel and printer ends
   > + Bounced port 24 (shut / no shut)
   > + Post-fix: ping 10.0.30.50 -- **success** (1ms response)
   > + Sent test print from WKS-SALES-004 -- **printed successfully**
   >
   > Root cause: Loose cable connection on patch panel causing intermittent connectivity loss.

2. Click **Post Note**

3. Post a **reply to Tom**:

   > Hi Tom,
   >
   > The printer issue has been resolved. The problem was a network connectivity issue -- a loose cable connection on the network switch serving the 3rd floor. I've reseated the cable and verified the printer is back online.
   >
   > I've confirmed a test print from a Sales workstation is working. Your team should be able to print normally now. If the issue comes back, let me know and I'll replace the cable entirely.
   >
   > Thanks,
   > Mike Johnson
   > Network Operations

4. Click **Post Reply**

---

### Step 5: Resolve the Ticket

1. Change the ticket status to **Resolved**

![Closed ticket showing printer issue resolved by Mike Johnson](../screenshots/06-s3-closed-ticket.png)

---

### What This Demonstrates

> **Troubleshooting methodology, escalation, and cross-department collaboration.** This is the most important scenario for IT Support interviews. It shows: (1) systematic troubleshooting before escalating (Jane didn't just pass it along -- she diagnosed the root cause category), (2) proper ticket transfer with context (the internal note tells Mike exactly what was already tried), and (3) clear resolution communication. The transfer between IT Support and Network Operations mirrors real enterprise workflows where tickets move between teams based on the problem domain.

---

**Next:** Scenarios 4-6 (VPN issue, software install, email sync) are planned for a future update.
