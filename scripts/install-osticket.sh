#!/usr/bin/env bash
# ============================================================================
# install-osticket.sh — Download, extract, and configure osTicket v1.18.x
# ============================================================================
# Usage:  sudo ./install-osticket.sh
#
# This script downloads the latest osTicket v1.18 release, extracts it to
# /var/www/html/osticket/, sets up the Apache virtual host, and prepares the
# config file for the web-based setup wizard.
#
# Prerequisites:
#   - LAMP stack installed (run install-lamp.sh first)
#   - MySQL database 'osticket' and user 'osticket_user' already exist
#
# After running this script, complete the setup through the web installer at:
#   http://<VM_IP>/setup/
#
# This script is idempotent — safe to run multiple times.
# ============================================================================

set -euo pipefail

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------
OSTICKET_VERSION="v1.18.1"
OSTICKET_URL="https://github.com/osTicket/osTicket/releases/download/${OSTICKET_VERSION}/osTicket-${OSTICKET_VERSION}.zip"
INSTALL_DIR="/var/www/html/osticket"
VHOST_CONF="/etc/apache2/sites-available/osticket.conf"
SERVER_NAME="osticket.local"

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

if ! command -v apache2 &>/dev/null; then
    error "Apache is not installed. Run install-lamp.sh first."
    exit 1
fi

if ! command -v php &>/dev/null; then
    error "PHP is not installed. Run install-lamp.sh first."
    exit 1
fi

if ! command -v mysql &>/dev/null; then
    error "MySQL is not installed. Run install-lamp.sh first."
    exit 1
fi

# ---------------------------------------------------------------------------
# Step 1: Install unzip if not present
# ---------------------------------------------------------------------------
if ! command -v unzip &>/dev/null; then
    info "Installing unzip..."
    apt-get update -y
    apt-get install -y unzip
    ok "unzip installed."
else
    ok "unzip is already installed."
fi

# ---------------------------------------------------------------------------
# Step 2: Download osTicket
# ---------------------------------------------------------------------------
DOWNLOAD_DIR="/tmp/osticket-download"
ZIP_FILE="${DOWNLOAD_DIR}/osTicket-${OSTICKET_VERSION}.zip"

if [[ -d "${INSTALL_DIR}/upload" && -f "${INSTALL_DIR}/upload/index.php" ]]; then
    ok "osTicket files already present at ${INSTALL_DIR}/upload — skipping download."
else
    info "Creating download directory..."
    mkdir -p "${DOWNLOAD_DIR}"

    if [[ -f "${ZIP_FILE}" ]]; then
        ok "osTicket archive already downloaded — skipping download."
    else
        info "Downloading osTicket ${OSTICKET_VERSION}..."
        curl -L -o "${ZIP_FILE}" "${OSTICKET_URL}"
        ok "Downloaded osTicket ${OSTICKET_VERSION}."
    fi

    # -----------------------------------------------------------------------
    # Step 3: Extract osTicket
    # -----------------------------------------------------------------------
    info "Extracting osTicket to ${INSTALL_DIR}..."
    mkdir -p "${INSTALL_DIR}"
    unzip -o "${ZIP_FILE}" -d "${INSTALL_DIR}"
    ok "osTicket extracted to ${INSTALL_DIR}."
fi

# ---------------------------------------------------------------------------
# Step 4: Create ost-config.php from sample
# ---------------------------------------------------------------------------
SAMPLE_CONFIG="${INSTALL_DIR}/upload/include/ost-sampleconfig.php"
OST_CONFIG="${INSTALL_DIR}/upload/include/ost-config.php"

if [[ -f "${OST_CONFIG}" ]]; then
    ok "ost-config.php already exists — skipping copy."
else
    if [[ ! -f "${SAMPLE_CONFIG}" ]]; then
        error "Sample config not found at ${SAMPLE_CONFIG}. osTicket extraction may have failed."
        exit 1
    fi
    info "Copying sample config to ost-config.php..."
    cp "${SAMPLE_CONFIG}" "${OST_CONFIG}"
    ok "ost-config.php created."
fi

# ---------------------------------------------------------------------------
# Step 5: Set file ownership and permissions
# ---------------------------------------------------------------------------
info "Setting ownership to www-data:www-data..."
chown -R www-data:www-data "${INSTALL_DIR}"
ok "Ownership set."

info "Setting ost-config.php permissions to 0666 (required for web installer)..."
chmod 0666 "${OST_CONFIG}"
ok "ost-config.php permissions set to 0666 for installation."
warn "After completing the web installer, run:  sudo chmod 0444 ${OST_CONFIG}"

# ---------------------------------------------------------------------------
# Step 6: Create Apache virtual host
# ---------------------------------------------------------------------------
if [[ -f "${VHOST_CONF}" ]]; then
    ok "Apache vhost config already exists at ${VHOST_CONF} — skipping."
else
    info "Creating Apache virtual host configuration..."
    cat > "${VHOST_CONF}" <<VHOST
<VirtualHost *:80>
    ServerName ${SERVER_NAME}
    ServerAlias *
    DocumentRoot ${INSTALL_DIR}/upload

    <Directory ${INSTALL_DIR}/upload>
        Options -Indexes +FollowSymLinks
        AllowOverride All
        Require all granted
    </Directory>

    ErrorLog \${APACHE_LOG_DIR}/osticket-error.log
    CustomLog \${APACHE_LOG_DIR}/osticket-access.log combined
</VirtualHost>
VHOST
    ok "Virtual host config created at ${VHOST_CONF}."
fi

# ---------------------------------------------------------------------------
# Step 7: Enable osTicket site and disable default site
# ---------------------------------------------------------------------------
info "Enabling osTicket site..."
a2ensite osticket.conf >/dev/null 2>&1 || true
ok "osTicket site enabled."

info "Disabling default Apache site..."
a2dissite 000-default.conf >/dev/null 2>&1 || true
ok "Default site disabled."

info "Ensuring mod_rewrite is enabled..."
a2enmod rewrite >/dev/null 2>&1 || true
ok "mod_rewrite enabled."

# ---------------------------------------------------------------------------
# Step 8: Restart Apache
# ---------------------------------------------------------------------------
info "Restarting Apache..."
systemctl restart apache2
ok "Apache restarted."

# ---------------------------------------------------------------------------
# Step 9: Clean up download files
# ---------------------------------------------------------------------------
info "Cleaning up temporary download files..."
rm -rf "${DOWNLOAD_DIR}"
ok "Temporary files removed."

# ---------------------------------------------------------------------------
# Verification summary
# ---------------------------------------------------------------------------
VM_IP=$(hostname -I | awk '{print $1}')

echo ""
echo "============================================================================"
echo " osTicket ${OSTICKET_VERSION} — File Installation Complete"
echo "============================================================================"
echo ""
info "osTicket files:   ${INSTALL_DIR}/upload/"
info "Apache vhost:     ${VHOST_CONF}"
info "Config file:      ${OST_CONFIG}"
echo ""
echo "============================================================================"
echo " Next steps:"
echo "   1. Open your browser and go to:"
echo ""
echo "        http://${VM_IP}/setup/"
echo ""
echo "   2. Complete the web-based setup wizard"
echo "      (See docs/02-osTicket-Setup.md for walkthrough)"
echo ""
echo "   3. After setup is complete, run these hardening commands:"
echo ""
echo "        sudo chmod 0444 ${OST_CONFIG}"
echo "        sudo rm -rf ${INSTALL_DIR}/upload/setup/"
echo ""
echo "============================================================================"
echo ""

# ---------------------------------------------------------------------------
# Post-install hardening (uncomment AFTER completing the web setup wizard)
# ---------------------------------------------------------------------------
# info "Locking down ost-config.php permissions..."
# chmod 0444 "${OST_CONFIG}"
# ok "ost-config.php set to read-only (0444)."
#
# info "Removing setup directory..."
# rm -rf "${INSTALL_DIR}/upload/setup/"
# ok "Setup directory removed."
