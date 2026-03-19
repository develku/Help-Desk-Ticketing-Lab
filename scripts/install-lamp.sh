#!/usr/bin/env bash
# ============================================================================
# install-lamp.sh — Install LAMP stack with all osTicket prerequisites
# ============================================================================
# Usage:  sudo ./install-lamp.sh
#
# This script installs Apache, MySQL 8.0, and PHP 8.1 with every extension
# required by osTicket. It is idempotent — safe to run multiple times.
#
# IMPORTANT: Change the passwords below before running in production.
# ============================================================================

set -euo pipefail

# ---------------------------------------------------------------------------
# Configuration — CHANGE THESE before running
# ---------------------------------------------------------------------------
MYSQL_ROOT_PASSWORD="${MYSQL_ROOT_PASSWORD:-ChangeMe_R00t!}"
OSTICKET_DB_NAME="${OSTICKET_DB_NAME:-osticket}"
OSTICKET_DB_USER="${OSTICKET_DB_USER:-osticket_user}"
OSTICKET_DB_PASSWORD="${OSTICKET_DB_PASSWORD:-ChangeMe_0sTicket!}"

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
info()  { echo -e "\n\033[1;34m[INFO]\033[0m  $*"; }
ok()    { echo -e "\033[1;32m[OK]\033[0m    $*"; }
warn()  { echo -e "\033[1;33m[WARN]\033[0m  $*"; }
error() { echo -e "\033[1;31m[ERROR]\033[0m $*" >&2; }

# ---------------------------------------------------------------------------
# Pre-flight checks
# ---------------------------------------------------------------------------
if [[ $EUID -ne 0 ]]; then
    error "This script must be run as root (use sudo)."
    exit 1
fi

if [[ "${MYSQL_ROOT_PASSWORD}" == "ChangeMe_R00t!" ]]; then
    warn "Using default MySQL root password. Set MYSQL_ROOT_PASSWORD env var for production use."
fi

if [[ "${OSTICKET_DB_PASSWORD}" == "ChangeMe_0sTicket!" ]]; then
    warn "Using default osTicket DB password. Set OSTICKET_DB_PASSWORD env var for production use."
fi

# ---------------------------------------------------------------------------
# Step 1: System update
# ---------------------------------------------------------------------------
info "Updating package lists..."
apt-get update -y
ok "Package lists updated."

info "Upgrading installed packages..."
apt-get upgrade -y
ok "System packages upgraded."

# ---------------------------------------------------------------------------
# Step 2: Install Apache
# ---------------------------------------------------------------------------
if dpkg -l apache2 2>/dev/null | grep -q "^ii"; then
    ok "Apache2 is already installed — skipping."
else
    info "Installing Apache2..."
    apt-get install -y apache2
    ok "Apache2 installed."
fi

info "Enabling Apache modules: rewrite, headers..."
a2enmod rewrite >/dev/null 2>&1 || true
a2enmod headers >/dev/null 2>&1 || true
ok "Apache modules enabled."

# Ensure Apache is running and enabled at boot
systemctl enable apache2 >/dev/null 2>&1
systemctl restart apache2
ok "Apache2 is running and enabled at boot."

# ---------------------------------------------------------------------------
# Step 3: Install MySQL 8.0
# ---------------------------------------------------------------------------
if dpkg -l mysql-server 2>/dev/null | grep -q "^ii"; then
    ok "MySQL Server is already installed — skipping package install."
else
    info "Installing MySQL Server..."

    # Pre-seed root password to avoid interactive prompts
    debconf-set-selections <<< "mysql-server mysql-server/root_password password ${MYSQL_ROOT_PASSWORD}"
    debconf-set-selections <<< "mysql-server mysql-server/root_password_again password ${MYSQL_ROOT_PASSWORD}"

    apt-get install -y mysql-server
    ok "MySQL Server installed."
fi

# Ensure MySQL is running
systemctl enable mysql >/dev/null 2>&1
systemctl start mysql
ok "MySQL is running and enabled at boot."

# Secure MySQL: set root password via ALTER USER (idempotent)
# Ubuntu 24.04 defaults to auth_socket for root — must use sudo mysql first
info "Configuring MySQL root password..."
if sudo mysql -e "SELECT 1" 2>/dev/null; then
    # Root uses auth_socket — switch to mysql_native_password
    sudo mysql <<-EOSQL
        ALTER USER 'root'@'localhost' IDENTIFIED WITH mysql_native_password BY '${MYSQL_ROOT_PASSWORD}';
        FLUSH PRIVILEGES;
EOSQL
elif mysql --user=root --password="${MYSQL_ROOT_PASSWORD}" -e "SELECT 1" 2>/dev/null; then
    ok "MySQL root password already configured."
else
    mysql --user=root <<-EOSQL 2>/dev/null || true
        ALTER USER 'root'@'localhost' IDENTIFIED WITH mysql_native_password BY '${MYSQL_ROOT_PASSWORD}';
        FLUSH PRIVILEGES;
EOSQL
fi
ok "MySQL root password configured."

# mysql_secure_installation equivalent (idempotent)
info "Applying MySQL security hardening..."
mysql --user=root --password="${MYSQL_ROOT_PASSWORD}" <<-EOSQL 2>/dev/null || true
    DELETE FROM mysql.user WHERE User='';
    DELETE FROM mysql.user WHERE User='root' AND Host NOT IN ('localhost', '127.0.0.1', '::1');
    DROP DATABASE IF EXISTS test;
    DELETE FROM mysql.db WHERE Db='test' OR Db='test\\_%';
    FLUSH PRIVILEGES;
EOSQL
ok "MySQL security hardening applied."

# Create osTicket database and user (idempotent)
info "Creating osTicket database and user..."
mysql --user=root --password="${MYSQL_ROOT_PASSWORD}" <<-EOSQL
    CREATE DATABASE IF NOT EXISTS \`${OSTICKET_DB_NAME}\` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
    CREATE USER IF NOT EXISTS '${OSTICKET_DB_USER}'@'localhost' IDENTIFIED BY '${OSTICKET_DB_PASSWORD}';
    GRANT ALL PRIVILEGES ON \`${OSTICKET_DB_NAME}\`.* TO '${OSTICKET_DB_USER}'@'localhost';
    FLUSH PRIVILEGES;
EOSQL
ok "Database '${OSTICKET_DB_NAME}' and user '${OSTICKET_DB_USER}' ready."

# ---------------------------------------------------------------------------
# Step 4: Install PHP 8.1 and required extensions
# ---------------------------------------------------------------------------
PHP_PACKAGES=(
    php
    libapache2-mod-php
    php-mysql
    php-gd
    php-mbstring
    php-xml
    php-intl
    php-imap
    php-curl
    php-apcu
)
# Note: php-json is built into PHP 8.1+ core on Ubuntu 22.04 and does not
# need a separate package. Including it would cause apt to fail.

MISSING_PACKAGES=()
for pkg in "${PHP_PACKAGES[@]}"; do
    if dpkg -l "${pkg}" 2>/dev/null | grep -q "^ii"; then
        continue
    fi
    MISSING_PACKAGES+=("${pkg}")
done

if [[ ${#MISSING_PACKAGES[@]} -eq 0 ]]; then
    ok "All PHP packages are already installed — skipping."
else
    info "Installing PHP and extensions: ${MISSING_PACKAGES[*]}..."
    apt-get install -y "${MISSING_PACKAGES[@]}"
    ok "PHP and extensions installed."
fi

# ---------------------------------------------------------------------------
# Step 5: Configure PHP settings for osTicket
# ---------------------------------------------------------------------------
info "Configuring PHP settings for osTicket..."

# Find the active Apache PHP ini file
PHP_INI=$(php -r 'echo php_ini_loaded_file();' 2>/dev/null || true)
if [[ -z "${PHP_INI}" ]]; then
    # Fallback: find the Apache-specific php.ini
    PHP_INI=$(find /etc/php -path "*/apache2/php.ini" 2>/dev/null | head -n 1)
fi

if [[ -z "${PHP_INI}" || ! -f "${PHP_INI}" ]]; then
    warn "Could not locate php.ini — PHP settings must be configured manually."
else
    # Also apply to the Apache-specific php.ini if the loaded one is CLI
    APACHE_PHP_INI=$(find /etc/php -path "*/apache2/php.ini" 2>/dev/null | head -n 1)

    configure_php_ini() {
        local ini_file="$1"
        local setting value

        declare -A PHP_SETTINGS=(
            ["upload_max_filesize"]="20M"
            ["post_max_size"]="20M"
            ["max_execution_time"]="300"
        )

        for setting in "${!PHP_SETTINGS[@]}"; do
            value="${PHP_SETTINGS[$setting]}"
            if grep -q "^${setting}\s*=" "${ini_file}"; then
                sed -i "s/^${setting}\s*=.*/${setting} = ${value}/" "${ini_file}"
            elif grep -q "^;\s*${setting}\s*=" "${ini_file}"; then
                sed -i "s/^;\s*${setting}\s*=.*/${setting} = ${value}/" "${ini_file}"
            else
                echo "${setting} = ${value}" >> "${ini_file}"
            fi
        done
    }

    configure_php_ini "${PHP_INI}"
    ok "Updated ${PHP_INI}"

    if [[ -n "${APACHE_PHP_INI}" && -f "${APACHE_PHP_INI}" && "${APACHE_PHP_INI}" != "${PHP_INI}" ]]; then
        configure_php_ini "${APACHE_PHP_INI}"
        ok "Updated ${APACHE_PHP_INI}"
    fi
fi

# ---------------------------------------------------------------------------
# Step 6: Restart Apache to load PHP and new configuration
# ---------------------------------------------------------------------------
info "Restarting Apache to apply all changes..."
systemctl restart apache2
ok "Apache restarted."

# ---------------------------------------------------------------------------
# Verification summary
# ---------------------------------------------------------------------------
echo ""
echo "============================================================================"
echo " LAMP Stack Installation Complete"
echo "============================================================================"
echo ""
info "Apache status:"
systemctl is-active apache2 && ok "Apache is running." || error "Apache is NOT running."
echo ""
info "MySQL status:"
systemctl is-active mysql && ok "MySQL is running." || error "MySQL is NOT running."
echo ""
info "PHP version:"
php -v | head -n 1
echo ""
info "Loaded PHP modules:"
php -m 2>/dev/null | grep -iE "mysql|gd|mbstring|xml|intl|imap|curl|apcu" | sort | while read -r mod; do
    ok "  ${mod}"
done
echo ""
info "osTicket database:"
mysql --user=root --password="${MYSQL_ROOT_PASSWORD}" -e "SHOW DATABASES LIKE '${OSTICKET_DB_NAME}';" 2>/dev/null | grep -q "${OSTICKET_DB_NAME}" \
    && ok "Database '${OSTICKET_DB_NAME}' exists." \
    || error "Database '${OSTICKET_DB_NAME}' NOT found."
echo ""
echo "============================================================================"
echo " Next steps:"
echo "   1. Open http://$(hostname -I | awk '{print $1}') in your browser"
echo "      You should see the Apache2 default page."
echo "   2. Proceed with osTicket installation (scripts/install-osticket.sh)"
echo "============================================================================"
echo ""
