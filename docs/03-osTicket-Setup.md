# osTicket Installation Guide

This guide walks through installing osTicket v1.18.x on the Ubuntu Server VM using the automated install script, completing the web-based setup wizard, and performing post-install hardening.

---

## Prerequisites

Before proceeding, make sure you have completed the following:

- Ubuntu Server VM is running and accessible via SSH (see `docs/01-VM-Setup.md`)
- LAMP stack is installed (`scripts/install-lamp.sh` has been run successfully)
- Apache, MySQL, and PHP are running
- MySQL database `osticket` and user `osticket_user` are created

Verify the LAMP stack is working:

```bash
# Check Apache
sudo systemctl status apache2

# Check MySQL
sudo systemctl status mysql

# Check PHP version (should be 8.1+)
php -v
```

---

## Step 1: Transfer the Install Script to the VM

From your host machine, copy the script to the VM using SCP:

```bash
scp scripts/install-osticket.sh your-username@VM_IP:~/
```

Then SSH into the VM:

```bash
ssh your-username@VM_IP
```

---

## Step 2: Run the Install Script

Make the script executable and run it:

```bash
chmod +x ~/install-osticket.sh
sudo ./install-osticket.sh
```

The script will:

1. Install `unzip` if not already present
2. Download osTicket v1.18.1 from GitHub
3. Extract it to `/var/www/html/osticket/`
4. Copy the sample config to `ost-config.php`
5. Set ownership to `www-data:www-data`
6. Set `ost-config.php` permissions to `0666` (required for the web installer)
7. Create and enable an Apache virtual host
8. Disable the default Apache site
9. Restart Apache

You should see output ending with:

```
============================================================================
 osTicket v1.18.1 — File Installation Complete
============================================================================

 Next steps:
   1. Open your browser and go to:

        http://VM_IP/setup/

   2. Complete the web-based setup wizard
   3. After setup is complete, run the hardening commands
============================================================================
```

![osTicket install script completion](../screenshots/03-osticket-install-script-complete.png)

---

## Step 3: Open the Web Installer

Open your browser and navigate to:

```
http://VM_IP/setup/
```

Replace `VM_IP` with your VM's actual IP address (e.g., `http://10.211.55.5/setup/`).

You should see the osTicket web installer prerequisites check page.

![osTicket prerequisites check](../screenshots/03-osticket-prerequisites-check.png)

If any prerequisites show as failed (red), see the Troubleshooting section at the end of this guide.

Click **Continue** to proceed.

---

## Step 4: Configure System Settings

Fill in the **System Settings** section:

| Field | Value |
|-------|-------|
| Helpdesk Name | `IT Support Lab` |
| Default Email | `support@osticket.local` |

Fill in the **Admin User** section:

| Field | Value |
|-------|-------|
| First Name | (your first name) |
| Last Name | (your last name) |
| Email Address | `admin@example.com` |
| Username | `admin123` |
| Password | (choose a strong password at least 6 characters long) |

![osTicket wizard system settings](../screenshots/03-osticket-wizard-system-settings.png)

---

## Step 5: Configure Database Settings

Fill in the **Database Settings** section using the credentials set by `install-lamp.sh`:

| Field | Value |
|-------|-------|
| Table Prefix | `ost_` (default) |
| MySQL Hostname | `localhost` |
| MySQL Database | `osticket` |
| MySQL Username | `osticket_user` |
| MySQL Password | `ChangeMe_0sTicket!` |

> **Note:** If you used custom database credentials when running `install-lamp.sh`, use those values instead of the defaults shown above.

![osTicket wizard database settings](../screenshots/03-osticket-wizard-database-settings.png)

Click **Install Now**.

---

## Step 6: Installation Complete

If everything is configured correctly, you will see the "Congratulations!" page confirming that osTicket has been installed successfully.

![osTicket installation success](../screenshots/03-osticket-install-success.png)

The page will display links to:

- **Admin Panel:** `http://VM_IP/scp/` — for helpdesk administration
- **User Portal:** `http://VM_IP/` — where end users submit tickets

> **Important:** Do not close this page until you have noted the URLs and completed the post-install steps below.

---

## Step 7: Post-Install Hardening

These steps are critical for security. Run them on the VM via SSH:

### 7a: Lock Down ost-config.php

Change the config file permissions from writable (0666) to read-only (0444):

```bash
sudo chmod 0444 /var/www/html/osticket/upload/include/ost-config.php
```

Verify the permissions:

```bash
ls -la /var/www/html/osticket/upload/include/ost-config.php
```

Expected output should show `-r--r--r--` (read-only for all).

### 7b: Remove the Setup Directory

The setup directory must be deleted to prevent anyone from re-running the installer:

```bash
sudo rm -rf /var/www/html/osticket/upload/setup/
```

Verify it is gone:

```bash
ls /var/www/html/osticket/upload/setup/
# Should return: "No such file or directory"
```

---

## Step 8: Access the Admin Panel

Open your browser and navigate to the admin panel:

```
http://VM_IP/scp/
```

Log in with the admin credentials you created in Step 4:

- **Username:** `admin`
- **Password:** (the password you chose)

![osTicket admin login page](../screenshots/03-osticket-admin-login.png)

You should see the osTicket admin dashboard.

![osTicket admin dashboard](../screenshots/03-osticket-admin-dashboard.png)

---

## Step 9: Access the User Portal

Open a new browser tab and navigate to:

```
http://VM_IP/
```

This is the end-user facing portal where users would submit support tickets. You should see the osTicket user portal with a "Open a New Ticket" button.

![osTicket user portal](../screenshots/03-osticket-user-portal.png)

---

## Summary

At this point you have:

- osTicket v1.18.x installed and running on the LAMP stack
- Apache configured with a dedicated virtual host
- The web-based setup wizard completed
- Post-install hardening applied (config locked, setup directory removed)
- Admin panel accessible at `http://VM_IP/scp/`
- User portal accessible at `http://VM_IP/`

**Next step:** Configure departments, agents, SLA tiers, and help topics (Phase 2).

---

## Troubleshooting

### PHP Module Missing

**Symptom:** The web installer prerequisites page shows a red X next to a PHP module.

**Fix:** Install the missing module. Common examples:

```bash
# Example: if php-intl is missing
sudo apt-get install -y php-intl

# Example: if php-imap is missing
sudo apt-get install -y php-imap

# Restart Apache after installing any PHP modules
sudo systemctl restart apache2
```

Then refresh the prerequisites page in your browser.

### Permission Denied on ost-config.php

**Symptom:** The web installer shows "ost-config.php is not writable" or "Permission denied."

**Fix:** Ensure the file exists and has the correct permissions:

```bash
# Check if the file exists
ls -la /var/www/html/osticket/upload/include/ost-config.php

# If missing, copy from sample
sudo cp /var/www/html/osticket/upload/include/ost-sampleconfig.php \
        /var/www/html/osticket/upload/include/ost-config.php

# Set correct ownership and permissions
sudo chown www-data:www-data /var/www/html/osticket/upload/include/ost-config.php
sudo chmod 0666 /var/www/html/osticket/upload/include/ost-config.php
```

### Database Connection Failed

**Symptom:** The web installer shows "Unable to connect to MySQL" or "Access denied for user."

**Fix:** Verify the database and user exist:

```bash
# Test the connection manually
mysql -u osticket_user -p'ChangeMe_0sTicket!' -e "USE osticket; SELECT 1;"
```

If this fails, re-create the database and user:

```bash
sudo mysql -u root -p <<EOF
CREATE DATABASE IF NOT EXISTS osticket DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'osticket_user'@'localhost' IDENTIFIED BY 'ChangeMe_0sTicket!';
GRANT ALL PRIVILEGES ON osticket.* TO 'osticket_user'@'localhost';
FLUSH PRIVILEGES;
EOF
```

### Apache Not Serving osTicket (404 or Default Page)

**Symptom:** Navigating to `http://VM_IP/setup/` shows a 404 error or the Apache default page.

**Fix:** Verify the virtual host is enabled and Apache is configured correctly:

```bash
# Check if the osTicket site is enabled
ls -la /etc/apache2/sites-enabled/

# Should show osticket.conf, NOT 000-default.conf
# If not, enable it:
sudo a2ensite osticket.conf
sudo a2dissite 000-default.conf
sudo systemctl restart apache2
```

Also verify the DocumentRoot path is correct:

```bash
ls /var/www/html/osticket/upload/index.php
# Should exist
```

### "Upload directory is not writable" During Install

**Symptom:** The web installer warns that directories are not writable.

**Fix:** Reset ownership on the entire osTicket directory:

```bash
sudo chown -R www-data:www-data /var/www/html/osticket/
```

### Web Installer Page is Blank

**Symptom:** Navigating to the setup URL shows a blank white page.

**Fix:** This usually indicates a PHP error. Check the Apache error log:

```bash
sudo tail -50 /var/log/apache2/osticket-error.log
```

Common causes:

- Missing PHP module (install it and restart Apache)
- PHP version mismatch (osTicket v1.18.x requires PHP 8.0+)
