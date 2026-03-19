# LAMP Stack Installation Guide

This guide walks through installing the LAMP stack (Apache, MySQL, PHP) on the Ubuntu Server VM using the automated install script. The LAMP stack provides the web server, database, and scripting language that osTicket requires.

---

## Prerequisites

- Ubuntu Server VM is running and accessible via SSH (see `docs/01-VM-Setup.md`)
- You know the VM's IP address (e.g., `10.211.55.5`)

---

## Step 1: Transfer the Install Script to the VM

From your **host machine** terminal, copy the LAMP install script to the VM:

```bash
scp scripts/install-lamp.sh your-username@10.211.55.5:~/
```

> Replace `your-username` and `10.211.55.5` with your VM credentials and IP.

**Verification:** The command completes without errors and shows the file transfer.

---

## Step 2: Run the Install Script

SSH into the VM and run the script:

```bash
ssh your-username@10.211.55.5
chmod +x install-lamp.sh
sudo ./install-lamp.sh
```

The script will:

1. Update system packages
2. Install **Apache2** with `mod_rewrite` and `mod_headers`
3. Install **MySQL 8.0** with root password, security hardening, and osTicket database/user creation
4. Install **PHP 8.1** with all required extensions (`mysql`, `gd`, `mbstring`, `xml`, `intl`, `imap`, `curl`, `apcu`)
5. Configure PHP settings (`upload_max_filesize=20M`, `post_max_size=20M`, `max_execution_time=300`)
6. Restart Apache

> **Note:** The script uses default passwords for MySQL. For a lab environment this is fine. For production, set environment variables before running:
>
> ```bash
> export MYSQL_ROOT_PASSWORD="YourSecurePassword"
> export OSTICKET_DB_PASSWORD="AnotherSecurePassword"
> sudo -E ./install-lamp.sh
> ```

**Verification:** The script finishes with a summary showing all services running and all PHP modules loaded.

<!-- Screenshot: LAMP install script completion summary (capture during next lab run) -->

---

## Step 3: Verify Apache

Open your browser on the host machine and navigate to:

```
http://10.211.55.5
```

You should see the **Apache2 Ubuntu Default Page**.

![Apache2 default page](../screenshots/02-apache-default-page.png)

---

## Step 4: Verify PHP

Create a PHP info page to confirm PHP is working with all required modules:

```bash
echo '<?php phpinfo(); ?>' | sudo tee /var/www/html/info.php
```

Open in your browser:

```
http://10.211.55.5/info.php
```

You should see the PHP information page. Scroll down to verify these modules are loaded:

- curl
- gd
- imap
- intl
- mbstring
- mysqli / mysqlnd
- xml
- apcu

> **Security:** Remove the info page after verification:
>
> ```bash
> sudo rm /var/www/html/info.php
> ```

---

## Step 5: Verify MySQL

Test the MySQL connection with the osTicket database user:

```bash
mysql -u osticket_user -p -e "SHOW DATABASES;"
```

Enter the password (default: `ChangeMe_0sTicket!`) and confirm the `osticket` database appears in the list.

```
+--------------------+
| Database           |
+--------------------+
| information_schema |
| osticket           |
+--------------------+
```

<!-- Screenshot: MySQL showing osticket database (capture during next lab run) -->

---

## Troubleshooting

### Apache not running

```bash
sudo systemctl status apache2
sudo journalctl -xeu apache2
```

Common fix: port 80 conflict. Check with `sudo ss -tlnp | grep :80`.

### MySQL root login fails

Ubuntu 24.04's MySQL defaults to `caching_sha2_password` and `auth_socket`, which can block password-based login. Fix by resetting root to `mysql_native_password`:

```bash
# Stop MySQL and start in safe mode
sudo systemctl stop mysql
sudo mysqld_safe --skip-grant-tables &

# Connect without password and reset
mysql -u root
```

```sql
FLUSH PRIVILEGES;
ALTER USER 'root'@'localhost' IDENTIFIED WITH mysql_native_password BY 'ChangeMe_R00t!';
FLUSH PRIVILEGES;
EXIT;
```

```bash
# Restart MySQL normally
sudo kill $(pgrep mysqld)
sudo systemctl start mysql
mysql -u root -p
```

### osticket_user access denied

If `mysql -u osticket_user -p` fails after the install script, the user may need its auth method reset. Log in as root and run:

```sql
ALTER USER 'osticket_user'@'localhost' IDENTIFIED WITH mysql_native_password BY 'ChangeMe_0sTicket!';
GRANT ALL PRIVILEGES ON osticket.* TO 'osticket_user'@'localhost';
FLUSH PRIVILEGES;
```

### PHP module missing

Check installed modules:

```bash
php -m | grep -i module_name
```

Install missing module:

```bash
sudo apt install php-module_name
sudo systemctl restart apache2
```

---

## Summary

At this point you have:

- **Apache2** running and serving the default page on port 80
- **MySQL 8.0** with root access, security hardening, and osTicket database ready
- **PHP 8.1** with all osTicket-required extensions loaded and configured
- All services enabled to start on boot

**Next step:** Run `scripts/install-osticket.sh` to install osTicket (see `docs/03-osTicket-Setup.md`).
