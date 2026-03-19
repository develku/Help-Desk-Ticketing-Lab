# VM Setup Guide: Ubuntu Server 22.04

This guide walks through creating and configuring an Ubuntu Server 22.04 LTS virtual machine for hosting osTicket. The steps are hypervisor-agnostic and apply to VirtualBox, VMware Workstation/Fusion, Hyper-V, or any other hypervisor.

---

## Prerequisites

- A hypervisor installed on your host machine (VirtualBox, VMware, Hyper-V, etc.)
- Ubuntu Server 22.04 LTS ISO downloaded from [ubuntu.com/download/server](https://ubuntu.com/download/server)
- At least 4 GB of free RAM and 25 GB of free disk space on the host

---

## Step 1: Create the Virtual Machine

Open your hypervisor and create a new VM with the following recommended specifications:

| Resource | Recommended |
|----------|-------------|
| CPUs     | 2           |
| RAM      | 2 GB (2048 MB) |
| Disk     | 20 GB (dynamically allocated) = 20,480 MB  |
| OS Type  | Linux / Ubuntu 64-bit |

Mount the Ubuntu Server 22.04 ISO as the boot media (CD/DVD drive).

**Verification:** The VM should appear in your hypervisor's VM list and boot to the Ubuntu installer when started.

---

## Step 2: Configure Network Adapter

Before starting the VM, set the network adapter to **Bridged** mode. This gives the VM its own IP address on your local network so you can access it from your host browser and via SSH.

| Hypervisor | Setting Location |
|------------|-----------------|
| VirtualBox | Settings > Network > Adapter 1 > Attached to: Bridged Adapter |
| VMware     | Settings > Network Adapter > Bridged |
| Hyper-V    | Settings > Network Adapter > Virtual Switch (External) |

> **Note:** If bridged networking is unavailable (e.g., corporate Wi-Fi restrictions), use NAT with port forwarding: forward host ports 2222->22, 8080->80, and 8443->443 to the VM.

**Verification:** After OS installation, the VM should receive an IP address on your local subnet (e.g., 192.168.x.x or 10.x.x.x).

---

## Step 3: Install Ubuntu Server

Start the VM and follow the Ubuntu Server installer:

1. **Language:** English
2. **Keyboard:** Your keyboard layout
3. **Installation type:** Ubuntu Server (not minimised)
4. **Network:** The installer should auto-detect your bridged network and obtain an IP via DHCP
5. **Storage:** Use entire disk (accept defaults)
6. **Profile setup:**
   + Your name: (your name)
   + Server name: `osticket-srv`
   + Username: (your username)
   + Password: (a strong password)
7. **SSH:** Check "Install OpenSSH server" when prompted
8. **Featured snaps:** Skip (do not select any)
9. Wait for installation to complete, then select "Reboot Now"

> **Important:** When prompted, remove the installation media (unmount the ISO) before rebooting.

**Verification:** After reboot, you should see a login prompt on the console:

```
osticket-srv login:
```

---

## Step 4: Log In and Note the IP Address

Log in with the username and password you created during installation, then check the VM's IP address:

```bash
ip addr show
```

Look for the `inet` line under your primary network interface (typically `enp0s3`, `ens33`, or `eth0`). Example output:

```
2: enp0s3: <BROADCAST,MULTICAST,UP,LOWER_UP> ...
    inet 192.168.1.105/24 brd 192.168.1.255 scope global dynamic enp0s3
```

Note this IP address. You will use it to access osTicket in a browser and to SSH into the VM.

**Verification:** Running `ip addr show` returns an IP address on your local subnet.

---

## Step 5: Configure Static IP (Recommended)

A static IP prevents the VM's address from changing after a reboot, which would break browser bookmarks and SSH aliases.

1. Identify your network details:

```bash
# Current IP, subnet, and interface name
ip addr show

# Default gateway
ip route show default
```

1. Edit the Netplan configuration:

```bash
sudo vi /etc/netplan/00-installer-config.yaml
```

1. Replace the contents with (adjust values to match your network):

```yaml
network:
  version: 2
  ethernets:
    enp0s3:                    # Replace with your interface name
      dhcp4: no
      addresses:
        - 192.168.1.105/24     # Replace with your desired static IP
      routes:
        - to: default
          via: 192.168.1.1     # Replace with your gateway
      nameservers:
        addresses:
          - 8.8.8.8
          - 8.8.4.4
```

1. Apply the configuration:

```bash
sudo netplan apply
```

1. Confirm the static IP is active:

```bash
ip addr show
```

**Verification:** The IP address matches what you configured, and it persists after a reboot (`sudo reboot` then check again).

---

## Step 6: Update the System

Run a full system update to ensure all packages are current:

```bash
sudo apt update && sudo apt upgrade -y
```

This may take a few minutes. If prompted about keeping or replacing configuration files, accept the default (keep current).

**Verification:** Both commands complete without errors. Running `sudo apt update` again should show "All packages are up to date."

---

## Step 7: Configure the Firewall (UFW)

Ubuntu Server includes UFW (Uncomplicated Firewall) but it is disabled by default. Enable it and allow the ports needed for SSH and web traffic:

```bash
# Allow SSH
sudo ufw allow 22/tcp

# Allow HTTP (Apache)
sudo ufw allow 80/tcp

# Allow HTTPS (Apache SSL — for future use)
sudo ufw allow 443/tcp

# Enable the firewall
sudo ufw enable
```

When prompted "Command may disrupt existing SSH connections. Proceed with operation?", type `y`.

Check the firewall status:

```bash
sudo ufw status verbose
```

Expected output:

```
Status: active

To                         Action      From
--                         ------      ----
22/tcp                     ALLOW       Anywhere
80/tcp                     ALLOW       Anywhere
443/tcp                    ALLOW       Anywhere
22/tcp (v6)                ALLOW       Anywhere (v6)
80/tcp (v6)                ALLOW       Anywhere (v6)
443/tcp (v6)                ALLOW       Anywhere (v6)
```

**Verification:** `sudo ufw status` shows active with ports 22, 80, and 443 allowed.

---

## Step 8: Test SSH Access from Host

From your host machine's terminal (or PowerShell on Windows), connect via SSH:

```bash
ssh your-username@192.168.1.105
```

Replace `your-username` with the username you created during install and `192.168.1.105` with the VM's IP address.

Accept the fingerprint prompt by typing `yes`, then enter your password.

**Verification:** You are logged into the VM remotely and see the Ubuntu welcome message:

```
Welcome to Ubuntu 22.04.x LTS (GNU/Linux 5.15.0-xx-generic x86_64)
```

> **Tip:** From this point forward, you can work entirely over SSH. This is easier than using the hypervisor console because you get copy-paste support and better terminal handling.

---

## Summary

At this point you have:

- An Ubuntu Server 22.04 VM with 2 CPU / 2 GB RAM / 20 GB disk
- Bridged networking with a known (ideally static) IP address
- System fully updated
- Firewall enabled allowing SSH (22), HTTP (80), and HTTPS (443)
- SSH access confirmed from the host machine

**Next step:** Run `scripts/install-lamp.sh` to install the LAMP stack and osTicket prerequisites.
