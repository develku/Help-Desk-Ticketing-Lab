# Departments, Agents, Roles, and Teams Configuration

This guide walks through setting up osTicket's organisational structure: departments, roles, agents (staff), and teams. These mirror a real enterprise IT Support environment with tiered support and role-based access control.

---

## Prerequisites

Before proceeding, make sure you have completed the following:

- osTicket v1.18.x installed and running (see `docs/03-osTicket-Setup.md`)
- Admin panel accessible at `http://VM_IP/scp/`
- Logged in with your admin account

---

## Overview

By the end of this guide you will have:

| Component | What You'll Create |
|---|---|
| **Departments** | IT Support, Network Operations, Security |
| **Roles** | IT Support Agent, Network Technician, Security Analyst, Help Desk Manager |
| **Agents** | Jane Smith, Mike Johnson, Sarah Kim (+ existing admin) |
| **Teams** | Level I Support, Level II Support |

---

## Part 1: Configure Roles

Roles define what permissions an agent has (view, create, assign, close tickets, etc.). We create roles first so they are available when adding agents.

### Navigate to Roles

**Admin Panel** > **Agents** > **Roles**

> **Note:** Make sure you are in the **Admin Panel**, not the Agent Panel. You can switch using the link in the top-right navigation bar.

<!-- Screenshot: Admin Panel > Agents > Roles default list (capture during next lab run) -->

### Role 1: IT Support Agent

1. Click **Add New Role**
2. In the **Definition** tab, fill in:

   | Field | Value |
   |---|---|
   | Name | `IT Support Agent` |
   | Internal Notes | `Handles general IT support tickets — password resets, software installs, hardware issues` |

3. Click the **Permissions** tab
4. Under **Tickets**, check the following:

   | Permission | Enabled |
   |---|---|
   | Assign | Yes |
   | Close | Yes |
   | Create | Yes |
   | Delete | No |
   | Edit | Yes |
   | Edit Thread | Yes |
   | Post Reply | Yes |
   | Transfer | Yes |

   > **Tip:** Leave "Delete" unchecked. In a real help desk, only managers should delete tickets. Transfer is enabled so agents can route tickets to the correct department during triage.

   ![IT Support Agent role permissions](../screenshots/04-roles-it-support-agent-permissions.png)

5. Leave the **Tasks** and **Knowledgebase** tabs at defaults
6. Click **Add Role**

![IT Support Agent role created](../screenshots/04-roles-it-support-agent-created.png)

### Role 2: Network Technician

1. Click **Add New Role**
2. In the **Definition** tab:

   | Field | Value |
   |---|---|
   | Name | `Network Technician` |
   | Internal Notes | `Handles network and connectivity tickets — VPN, Wi-Fi, LAN issues` |

3. Click the **Permissions** tab
4. Under **Tickets**, enable the same permissions as IT Support Agent:

   | Permission | Enabled |
   |---|---|
   | Assign | Yes |
   | Close | Yes |
   | Create | Yes |
   | Delete | No |
   | Edit | Yes |
   | Edit Thread | Yes |
   | Post Reply | Yes |
   | Transfer | Yes |

5. Click **Add Role**

### Role 3: Security Analyst

1. Click **Add New Role**
2. In the **Definition** tab:

   | Field | Value |
   |---|---|
   | Name | `Security Analyst` |
   | Internal Notes | `Handles security incident tickets — suspicious email, account compromise, malware` |

3. Click the **Permissions** tab
4. Under **Tickets**, enable the same permissions as above:

   | Permission | Enabled |
   |---|---|
   | Assign | Yes |
   | Close | Yes |
   | Create | Yes |
   | Delete | No |
   | Edit | Yes |
   | Edit Thread | Yes |
   | Post Reply | Yes |
   | Transfer | Yes |

5. Click **Add Role**

### Role 4: Help Desk Manager

1. Click **Add New Role**
2. In the **Definition** tab:

   | Field | Value |
   |---|---|
   | Name | `Help Desk Manager` |
   | Internal Notes | `Full administrative access across all departments` |

3. Click the **Permissions** tab
4. Under **Tickets**, check **all** permissions:

   | Permission | Enabled |
   |---|---|
   | Assign | Yes |
   | Close | Yes |
   | Create | Yes |
   | Delete | Yes |
   | Edit | Yes |
   | Edit Thread | Yes |
   | Post Reply | Yes |
   | Transfer | Yes |

5. Under **Tasks**, check all permissions
6. Under **Knowledgebase**, check "Premade" (FAQ access)
7. Click **Add Role**

![Help Desk Manager role permissions](../screenshots/04-roles-help-desk-manager-permissions.png)

You should now have four custom roles listed on the Roles page.

![All four custom roles listed](../screenshots/04-roles-list.png)
---

## Part 2: Configure Departments

Departments determine where tickets are routed and which agents can see them. Each department represents a functional area of the IT team.

### Navigate to Departments

**Admin Panel** > **Agents** > **Departments**

You will see a default department (typically "Support" or "Maintenance"). We will create three new departments.

### Department 1: IT Support

1. Click **Add New Department**
2. Fill in the **Settings** section:

   | Field | Value |
   |---|---|
   | Name | `IT Support` |
   | Type | `Public` |
   | SLA | (leave as default — we will configure SLAs in the next guide) |
   | Manager | (leave blank for now — we will assign the admin user after creating agents) |

3. Under **Outgoing Email Settings**:

   | Field | Value |
   |---|---|
   | Outgoing Email | (use the default system email) |
   | Template Set | `Default` |

4. Under **Autoresponder Settings**, leave all at defaults
5. Click **Create Dept**

![IT Support department creation form](../screenshots/04-departments-it-support-form.png)

### Department 2: Network Operations

1. Click **Add New Department**
2. Fill in the **Settings** section:

   | Field | Value |
   |---|---|
   | Name | `Network Operations` |
   | Type | `Public` |
   | SLA | (leave as default) |
   | Manager | (leave blank for now) |

3. Leave all other settings at defaults
4. Click **Create Dept**

### Department 3: Security

1. Click **Add New Department**
2. Fill in the **Settings** section:

   | Field | Value |
   |---|---|
   | Name | `Security` |
   | Type | `Public` |
   | SLA | (leave as default) |
   | Manager | (leave blank for now) |

3. Leave all other settings at defaults
4. Click **Create Dept**

![Departments list — IT Support, Network Operations, Security](../screenshots/04-departments-list.png)

---

## Part 3: Create Agents (Staff Members)

Agents are the staff who work tickets. Each agent gets a primary department and a role.

### Navigate to Agents

**Admin Panel** > **Agents** > **Agents**

### Agent 1: Jane Smith — IT Support

1. Click **Add New Agent**
2. Fill in the **Account** tab:

   | Field | Value |
   |---|---|
   | Name | `Jane Smith` |
   | Email Address | `jane.smith@example.com` |
   | Username | `jane.smith` |

3. Click **Set Password**:
   + Uncheck "Send the agent a password reset email"
   + Enter a password (e.g., `Password1`)
   + Uncheck "Require password change at next login"
   + Click **Update**

4. Click the **Access** tab:

   | Field | Value |
   |---|---|
   | Primary Department | `IT Support` |
   | Primary Role | `IT Support Agent` |

   > **Note:** You can leave Extended Access empty for now. Jane only needs access to the IT Support department.

5. Click the **Permissions** tab:
   + Under **Agent**, check:
     - "Can create and edit users"
   + Under **Knowledgebase**, leave at defaults

6. Click the **Teams** tab:
   + We will assign teams after creating them in Part 4

7. Click **Create**

### Agent 2: Mike Johnson — Network Operations

1. Click **Add New Agent**
2. Fill in the **Account** tab:

   | Field | Value |
   |---|---|
   | Name | `Mike Johnson` |
   | Email Address | `mike.johnson@example.com` |
   | Username | `mike.johnson` |

3. Click **Set Password**:
   + Uncheck "Send the agent a password reset email"
   + Enter a password (e.g., `Password1`)
   + Uncheck "Require password change at next login"
   + Click **Update**

4. Click the **Access** tab:

   | Field | Value |
   |---|---|
   | Primary Department | `Network Operations` |
   | Primary Role | `Network Technician` |

5. Click **Create**

### Agent 3: Sarah Kim — Security

1. Click **Add New Agent**
2. Fill in the **Account** tab:

   | Field | Value |
   |---|---|
   | Name | `Sarah Kim` |
   | Email Address | `sarah.kim@example.com` |
   | Username | `sarah.kim` |

3. Click **Set Password**:
   + Uncheck "Send the agent a password reset email"
   + Enter a password (e.g., `Password1`)
   + Uncheck "Require password change at next login"
   + Click **Update**

4. Click the **Access** tab:

   | Field | Value |
   |---|---|
   | Primary Department | `Security` |
   | Primary Role | `Security Analyst` |

5. Click **Create**

### Update Admin User Role

The admin user (created during installation) should be assigned the Help Desk Manager role.

1. From the Agents list, click on your **admin user**
2. Click the **Access** tab
3. Update:

   | Field | Value |
   |---|---|
   | Primary Department | `IT Support` |
   | Primary Role | `Help Desk Manager` |

4. Under **Extended Access**, add:

   | Department | Role |
   |---|---|
   | Network Operations | `Help Desk Manager` |
   | Security | `Help Desk Manager` |

   > **Why Extended Access?** This gives the admin full access across all three departments, not just the primary one. This is how a real help desk manager would be configured — they need visibility into every team's queue.

5. Click **Save Changes**

---

## Part 4: Create Teams

Teams allow you to pull agents from different departments into cross-functional groups. This mirrors real-world tiered support structures.

### Navigate to Teams

**Admin Panel** > **Agents** > **Teams**

You will see a default "Level I Support" team.

### Team 1: Level I Support

1. Click on the existing **Level I Support** team (or create it if it doesn't exist)
2. In the **Team** tab, verify:

   | Field | Value |
   |---|---|
   | Name | `Level I Support` |
   | Status | `Active` |
   | Team Lead | (leave as is, or set to Jane Smith) |

3. Click the **Members** tab
4. Use the **Select Agent** dropdown to add:
   + `Jane Smith`
   + `Mike Johnson`

5. Click **Save Changes**

### Team 2: Level II Support

1. Click **Add New Team**
2. In the **Team** tab:

   | Field | Value |
   |---|---|
   | Name | `Level II Support` |
   | Status | `Active` |
   | Team Lead | (leave as None for now) |

3. Click the **Members** tab
4. Use the **Select Agent** dropdown to add:
   + `Sarah Kim`
   + Your admin user

5. Click **Save Changes**

6. Go back to the **Team** tab
7. Set **Team Lead** to your admin user

   > **Note:** The Team Lead dropdown only shows agents who are already members of the team. You must add members first before the admin user appears in this list.

8. Click **Save Changes**

![Level II Support team members](../screenshots/04-teams-level-ii-members.png)

---

## Part 5: Assign Department Managers

Now that all agents exist, go back and assign a manager to each department.

### Navigate to Departments

**Admin Panel** > **Agents** > **Departments**

### Set Managers

1. Click on **IT Support**
   + Set **Manager** to your admin user (or Jane Smith)
   + Click **Save Changes**

2. Click on **Network Operations**
   + Set **Manager** to your admin user
   + Click **Save Changes**

3. Click on **Security**
   + Set **Manager** to your admin user
   + Click **Save Changes**

![IT Support department with manager assigned](../screenshots/04-departments-managers-assigned.png)

---

## Part 6: Ticket Settings

Configure global ticket settings to enforce help topic selection when closing tickets.

### Navigate to Ticket Settings

**Admin Panel** > **Settings** > **Tickets**

### Update Settings

On the **Settings** tab, verify or update:

| Setting | Value |
|---|---|
| Default Help Topic | `— None —` (leave as-is — we will configure help topics in the next guide) |
| Maximum Open Tickets | (leave blank or enter `0` to disable the limit) |
| Require Help Topic to Close | `Checked` |

> **Why require a help topic to close?** This ensures every resolved ticket has a category, which is essential for reporting and trend analysis in a real help desk environment.

> **Tip:** If you get a "valid numeric value" error when saving, the **Maximum Open Tickets** field has been focused and requires a number. Enter `0` to clear the error.

Click **Save Changes**.

> **Note:** There is no "Default Department" field on this page. Department routing is configured per help topic, which we will set up in `docs/05-SLA-HelpTopics.md`.

![Ticket settings — Require Help Topic to Close enabled](../screenshots/04-ticket-settings.png)
---

## Summary

You have now configured osTicket with a realistic IT Support organisational structure:

### Departments

| Department | Type | Manager | Purpose |
|---|---|---|---|
| IT Support | Public | Admin | General IT tickets — password resets, software installs, hardware |
| Network Operations | Public | Admin | Network/connectivity — VPN, Wi-Fi, LAN issues |
| Security | Public | Admin | Security incidents — suspicious email, account compromise |

### Roles

| Role | Permissions | Delete Access |
|---|---|---|
| IT Support Agent | Create, Edit, Assign, Close, Reply, Transfer | No |
| Network Technician | Create, Edit, Assign, Close, Reply, Transfer | No |
| Security Analyst | Create, Edit, Assign, Close, Reply, Transfer | No |
| Help Desk Manager | Full access (all permissions) | Yes |

### Agents

| Agent | Username | Primary Department | Role |
|---|---|---|---|
| Jane Smith | `jane.smith` | IT Support | IT Support Agent |
| Mike Johnson | `mike.johnson` | Network Operations | Network Technician |
| Sarah Kim | `sarah.kim` | Security | Security Analyst |
| Admin (you) | `admin123` | IT Support | Help Desk Manager (extended to all depts) |

### Teams

| Team | Members | Purpose |
|---|---|---|
| Level I Support | Jane Smith, Mike Johnson | First-line support — handles initial triage |
| Level II Support | Sarah Kim, Admin | Escalation — handles security and complex issues |

---

## Verify Agent Logins

Before moving on, verify that each agent can log in to the staff panel:

1. Open a private/incognito browser window
2. Navigate to `http://VM_IP/scp/`
3. Log in with each agent's credentials:

   | Agent | Username | Password |
   |---|---|---|
   | Jane Smith | `jane.smith` | (the password you set) |
   | Mike Johnson | `mike.johnson` | (the password you set) |
   | Sarah Kim | `sarah.kim` | (the password you set) |

4. For each agent, verify:
   + They can see the dashboard
   + Their primary department is listed correctly
   + They can only see tickets in their assigned department

![Jane Smith logged in — IT Support Agent Panel](../screenshots/04-agents-jane-smith-login.png)

---

**Next step:** Configure SLA tiers, help topics, and ticket categories (see `docs/05-SLA-Help-Topics.md`).
