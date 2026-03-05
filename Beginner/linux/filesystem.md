# Linux Directory Structure (FHS) 

## Topic Level
**Beginner → Fundamentals → DevOps Context**

---

## What is FHS?

FHS = **Filesystem Hierarchy Standard**

Defines how directories are organized in Linux.

**Goal:**
- Predictable layout  
- Separation of system, user, and runtime data  
- Easier automation & package management  
- Cross-distribution compatibility

**Maintained by:** Linux Foundation

**Current Version:** FHS 3.0 (June 2015)

---

## Root Directory

```
/
```

Everything starts from root.

**The root directory is denoted by a single forward slash `/`**

---

## Top-Level Directory Overview

```mermaid
flowchart TB
    A["/ - Root"] --> B["/bin - Essential Binaries"]
    A --> C["/boot - Boot Files"]
    A --> D["/dev - Device Files"]
    A --> E["/etc - Configuration"]
    A --> F["/home - User Home"]
    A --> G["/lib - Libraries"]
    A --> H["/opt - Optional Apps"]
    A --> I["/proc - Process Info"]
    A --> J["/root - Root Home"]
    A --> K["/sbin - System Binaries"]
    A --> L["/tmp - Temporary"]
    A --> M["/usr - User Programs"]
    A --> N["/var - Variable Data"]
    A --> O["/mnt - Mount Point"]
    A --> P["/srv - Service Data"]
```

---

## Core Directories Explained

### /bin → Essential User Binaries

**Purpose:** Contains basic commands required in single-user mode and for system recovery.

**Common Binaries:**
```bash
ls          # List directory contents
cp          # Copy files
mv          # Move/rename files
rm          # Remove files
cat         # Concatenate and display files
echo        # Display text
grep        # Search text
bash        # Bash shell
chmod       # Change permissions
chown       # Change ownership
ps          # Process status
pwd         # Print working directory
```

**Used by:**
* All users
* During system recovery
* Boot process (before `/usr` is mounted)

**Modern Note:** In many distributions, `/bin` is a symlink to `/usr/bin`

```bash
ls -l /bin
# lrwxrwxrwx 1 root root 7 Feb  1 10:00 /bin -> usr/bin
```

---

### /sbin → System Binaries

**Purpose:** Administrative commands requiring root privileges.

**Common Binaries:**
```bash
fdisk       # Partition table manipulator
ifconfig    # Configure network interface (legacy)
ip          # Modern network configuration
reboot      # Reboot system
shutdown    # Shutdown system
fsck        # File system check
mount       # Mount filesystems
iptables    # Firewall configuration
useradd     # Add user
systemctl   # Control systemd services
```

**Usage Pattern:**
```bash
# These require root/sudo
sudo fdisk /dev/sda
sudo systemctl restart nginx
sudo ip addr add 192.168.1.100/24 dev eth0
```

**Used for:**
* System management
* Networking configuration
* Disk operations
* Service management

---

### /boot → Boot Loader Files

**Purpose:** Contains everything needed to boot the system.

**Key Files:**
```bash
/boot/vmlinuz-*         # Compressed Linux kernel
/boot/initrd.img-*      # Initial RAM disk
/boot/grub/             # GRUB bootloader config
/boot/config-*          # Kernel configuration
/boot/System.map-*      # Kernel symbol table
```

**Example Listing:**
```bash
ls -lh /boot
-rw-r--r-- 1 root root 8.9M vmlinuz-5.15.0-91-generic
-rw-r--r-- 1 root root  87M initrd.img-5.15.0-91-generic
drwxr-xr-x 5 root root 4.0K grub/
```

**Critical for:**
* System startup
* Kernel updates
* Bootloader configuration

**⚠️ Warning:** Never delete files from `/boot` unless you know exactly what you're doing!

---

### /dev → Device Files

**Purpose:** Represents hardware devices as files (everything is a file in Linux).

**Special Files:**
```bash
/dev/sda            # First SATA/SCSI disk
/dev/sda1           # First partition on sda
/dev/sdb            # Second disk
/dev/nvme0n1        # NVMe SSD
/dev/tty            # Current terminal
/dev/tty1           # Virtual console 1
/dev/pts/0          # Pseudo-terminal (SSH session)
/dev/null           # Black hole (discards all data)
/dev/zero           # Infinite zeros
/dev/random         # Random number generator
/dev/urandom        # Non-blocking random
/dev/loop0          # Loop device (mount ISOs)
```

**Practical Examples:**

**Redirect to null:**
```bash
command > /dev/null 2>&1  # Discard all output
```

**Generate random data:**
```bash
dd if=/dev/urandom of=random.dat bs=1M count=10
```

**Check disk:**
```bash
lsblk               # List block devices
fdisk -l /dev/sda   # Partition table
```

**Used heavily in:**
* Bash redirection
* Mount operations
* Hardware interaction
* Docker volume mounts

---

### /etc → Configuration Files

**Purpose:** System-wide configuration (no binaries).

**Important Files:**
```bash
/etc/passwd             # User account info
/etc/shadow             # Encrypted passwords
/etc/group              # Group info
/etc/hosts              # Static hostname resolution
/etc/hostname           # System hostname
/etc/fstab              # Filesystem mount table
/etc/ssh/sshd_config    # SSH server config
/etc/nginx/nginx.conf   # Nginx config
/etc/crontab            # Cron jobs
/etc/environment        # System-wide env vars
/etc/systemd/system/    # Systemd unit files
/etc/resolv.conf        # DNS resolver config
```

**DevOps Examples:**

**Configure SSH:**
```bash
sudo nano /etc/ssh/sshd_config
# Change: PermitRootLogin no
sudo systemctl restart sshd
```

**Auto-mount disk:**
```bash
sudo nano /etc/fstab
# Add: /dev/sdb1 /mnt/data ext4 defaults 0 0
```

**Set hostname:**
```bash
sudo hostnamectl set-hostname myserver
cat /etc/hostname
```

**DevOps Relevance:**
* Service configurations
* Network settings
* User management
* Systemd units

---

### /home → User Home Directories

**Purpose:** Personal directories for users.

**Structure:**
```bash
/home/
├── alice/
│   ├── .bashrc
│   ├── .ssh/
│   ├── Documents/
│   └── projects/
├── bob/
│   └── ...
└── ketan/
    ├── .bash_history
    ├── .gitconfig
    └── scripts/
```

**Common Hidden Files:**
```bash
~/.bashrc           # Bash configuration
~/.bash_profile     # Login shell config
~/.ssh/             # SSH keys
~/.gitconfig        # Git config
~/.vimrc            # Vim config
~/.docker/          # Docker config
~/.kube/config      # Kubernetes config
```

**Usage:**
```bash
cd ~                # Go to home
cd /home/ketan      # Absolute path
echo $HOME          # Print home directory
```

---

### /root → Root User Home

**Purpose:** Home directory for root user (separated from `/home` for security).

```bash
/root
```

**Contents:**
```bash
/root/.bashrc
/root/.ssh/
/root/.bash_history
```

**Access:**
```bash
sudo -i             # Login as root
cd /root            # Root's home
```

**Security Note:** Regular users cannot access `/root` without sudo.

---

### /lib and /lib64 → Shared Libraries

**Purpose:** Essential libraries required by binaries in `/bin` and `/sbin`.

**Contents:**
```bash
/lib/
├── modules/                    # Kernel modules
├── x86_64-linux-gnu/          # Architecture-specific libs
├── libc.so.6                  # C library
└── systemd/                   # Systemd libraries

/lib64/
└── ld-linux-x86-64.so.2       # Dynamic linker
```

**What are shared libraries?**
Similar to Windows DLL files - code shared by multiple programs.

**View library dependencies:**
```bash
ldd /bin/ls
# Output shows required libraries:
# linux-vdso.so.1
# libc.so.6 => /lib/x86_64-linux-gnu/libc.so.6
```

**Kernel modules:**
```bash
ls /lib/modules/$(uname -r)/
lsmod                          # List loaded modules
modprobe module_name           # Load module
```

---

### /usr → User Applications & Read-Only Data

**Purpose:** Largest directory containing user applications, libraries, and documentation.

**Structure:**
```bash
/usr/
├── bin/            # User commands (git, python, docker)
├── sbin/           # System binaries (non-essential)
├── lib/            # Libraries for /usr/bin and /usr/sbin
├── lib64/          # 64-bit libraries
├── share/          # Architecture-independent data
│   ├── man/        # Manual pages
│   ├── doc/        # Documentation
│   └── fonts/      # Fonts
├── local/          # Locally installed software
│   ├── bin/
│   ├── lib/
│   └── share/
└── src/            # Source code (kernel sources)
```

**Key Subdirectories:**

| Directory | Purpose | Example |
|-----------|---------|---------|
| /usr/bin | User binaries | python, git, docker, npm |
| /usr/sbin | System binaries | nginx, apache2, sshd |
| /usr/lib | Libraries | /usr/lib/x86_64-linux-gnu/ |
| /usr/share | Shared data | man pages, docs, locales |
| /usr/local | Locally compiled | Software built from source |

**Examples:**
```bash
which python3       # /usr/bin/python3
which docker        # /usr/bin/docker
man ls              # Reads /usr/share/man/man1/ls.1.gz
```

**Installation Patterns:**
- Package manager installs → `/usr/bin`, `/usr/lib`
- Manually compiled → `/usr/local/bin`, `/usr/local/lib`

---

### /var → Variable Data

**Purpose:** Files that change frequently during system operation.

**Structure:**
```bash
/var/
├── log/                # Log files
│   ├── syslog          # System log
│   ├── auth.log        # Authentication log
│   ├── nginx/          # Nginx logs
│   └── apache2/        # Apache logs
├── cache/              # Application cache
│   ├── apt/            # APT package cache
│   └── nginx/          # Nginx cache
├── spool/              # Queued data
│   ├── mail/           # Mail queue
│   ├── cron/           # Cron jobs
│   └── cups/           # Print queue
├── lib/                # State information
│   ├── docker/         # Docker data
│   ├── mysql/          # MySQL databases
│   ├── postgresql/     # PostgreSQL data
│   └── kubelet/        # Kubernetes data
├── tmp/                # Temp files (preserved across reboots)
├── run/                # Runtime data (PID files)
└── www/                # Web server content
```

**DevOps Critical Paths:**

**Logs:**
```bash
tail -f /var/log/syslog                    # System logs
tail -f /var/log/nginx/access.log          # Nginx access
journalctl -u nginx -f                     # Systemd logs
```

**Docker:**
```bash
/var/lib/docker/containers/                # Container data
/var/lib/docker/volumes/                   # Docker volumes
du -sh /var/lib/docker                     # Check disk usage
```

**Databases:**
```bash
/var/lib/mysql/                            # MySQL data
/var/lib/postgresql/                       # PostgreSQL
```

**Application state:**
```bash
/var/lib/jenkins/                          # Jenkins data
/var/lib/redis/                            # Redis persistence
```

---

### /tmp → Temporary Files

**Purpose:** Temporary storage, world-writable.

**Characteristics:**
- Cleared on reboot (on most distributions)
- World-writable: `drwxrwxrwt` (sticky bit set)
- No persistence guarantee

**Usage:**
```bash
# Script creating temp file
tmpfile=$(mktemp)
echo "data" > $tmpfile
# Process data
rm $tmpfile
```

**DevOps Usage:**
```bash
# Download and extract
cd /tmp
wget https://example.com/file.tar.gz
tar xzf file.tar.gz
```

**Sticky Bit:**
```bash
ls -ld /tmp
# drwxrwxrwt  # 't' = sticky bit
# Users can only delete their own files
```

---

### /opt → Optional Software

**Purpose:** Third-party applications installed outside package manager.

**Structure:**
```bash
/opt/
├── google/
│   └── chrome/
├── docker/
├── kafka/
├── prometheus/
└── custom-app/
```

**Use Cases:**
- Commercial software
- Self-contained applications
- Manual installations

**Example:**
```bash
# Install Terraform
sudo unzip terraform.zip -d /opt/terraform
sudo ln -s /opt/terraform/terraform /usr/local/bin/
```

---

### /proc → Process & Kernel Info (Virtual FS)

**Purpose:** Virtual filesystem providing process and kernel information.

**Not real files** - dynamically generated by kernel.

**Important Files:**

**System Information:**
```bash
cat /proc/cpuinfo           # CPU details
cat /proc/meminfo           # Memory info
cat /proc/version           # Kernel version
cat /proc/uptime            # System uptime
cat /proc/loadavg           # Load average
cat /proc/mounts            # Mounted filesystems
```

**Process Information:**
```bash
/proc/<PID>/                # Process directory
/proc/<PID>/cmdline         # Command line
/proc/<PID>/environ         # Environment variables
/proc/<PID>/status          # Process status
/proc/<PID>/fd/             # Open file descriptors
```

**Practical Examples:**

**Check CPU count:**
```bash
grep -c processor /proc/cpuinfo
nproc  # Shortcut
```

**Check memory:**
```bash
free -h                     # User-friendly
cat /proc/meminfo           # Detailed
```

**Monitor process:**
```bash
cat /proc/1234/status       # Process 1234
ls -l /proc/1234/fd/        # Open files
```

**DevOps Usage:**
```bash
# Get container PID
docker inspect -f '{{.State.Pid}}' container_name
# Check container process
ps -p $(docker inspect -f '{{.State.Pid}}' container_name)
```

---

### /sys → Kernel & Hardware Info

**Purpose:** Virtual filesystem exposing kernel objects.

**Structure:**
```bash
/sys/
├── block/              # Block devices
├── class/              # Device classes
│   ├── net/            # Network interfaces
│   └── power/          # Power management
├── devices/            # Device hierarchy
├── kernel/             # Kernel parameters
└── module/             # Loaded modules
```

**Examples:**

**Check network interface:**
```bash
cat /sys/class/net/eth0/address         # MAC address
cat /sys/class/net/eth0/carrier         # Link status (1=up)
```

**CPU frequency:**
```bash
cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_cur_freq
```

**Kernel parameters:**
```bash
ls /sys/module/
cat /sys/module/bluetooth/parameters/disable_ertm
```

---

### /mnt and /media → Mount Points

#### /mnt → Temporary Mounts

**Purpose:** Manual mount point for sysadmins.

**Usage:**
```bash
# Mount external drive
sudo mkdir /mnt/backup
sudo mount /dev/sdb1 /mnt/backup

# Unmount
sudo umount /mnt/backup
```

#### /media → Removable Media

**Purpose:** Auto-mount point for removable devices.

**Automatically created:**
```bash
/media/username/USB_DRIVE/
/media/username/CDROM/
```

**Usage:**
```bash
ls /media/$USER/
```

---

### /srv → Service Data

**Purpose:** Data served by system services.

**Examples:**
```bash
/srv/www/           # Web server data
/srv/ftp/           # FTP server data
/srv/git/           # Git repositories
```

**Less commonly used** - many services use `/var` instead.

---

### /run → Runtime Data

**Purpose:** Runtime variable data (since last boot).

**tmpfs** - stored in RAM, cleared on reboot.

**Contents:**
```bash
/run/
├── systemd/        # Systemd runtime
├── user/           # User sessions
├── lock/           # Lock files
└── *.pid           # PID files
```

**Examples:**
```bash
cat /run/nginx.pid          # Nginx PID
ls /run/systemd/system/     # Active units
```

---

## DevOps-Relevant Paths Summary

### Logs
```bash
/var/log/syslog             # System log
/var/log/auth.log           # Authentication
/var/log/nginx/             # Nginx logs
/var/log/apache2/           # Apache logs
journalctl                  # Systemd journal
```

### Services
```bash
/etc/systemd/system/        # Custom units
/lib/systemd/system/        # Package units
/usr/lib/systemd/system/    # Distribution units

# Check service
systemctl status nginx
systemctl cat nginx
```

### Docker
```bash
/var/lib/docker/            # Docker root
/var/lib/docker/containers/ # Container data
/var/lib/docker/volumes/    # Volumes
/var/lib/docker/images/     # Image layers
/etc/docker/daemon.json     # Docker config
```

### Kubernetes
```bash
/var/lib/kubelet/           # Kubelet data
/etc/kubernetes/            # Kubeadm config
/opt/cni/bin/               # CNI plugins
~/.kube/config              # kubectl config
```

### Web Servers

**Nginx:**
```bash
/etc/nginx/nginx.conf       # Main config
/etc/nginx/sites-available/ # Available sites
/etc/nginx/sites-enabled/   # Enabled sites (symlinks)
/var/log/nginx/             # Logs
/var/www/html/              # Default web root
```

**Apache:**
```bash
/etc/apache2/apache2.conf   # Main config
/etc/apache2/sites-available/
/etc/apache2/sites-enabled/
/var/log/apache2/
/var/www/html/
```

### Databases

**MySQL:**
```bash
/var/lib/mysql/             # Data directory
/etc/mysql/my.cnf           # Config
/var/log/mysql/             # Logs
```

**PostgreSQL:**
```bash
/var/lib/postgresql/        # Data directory
/etc/postgresql/            # Config
```

**Redis:**
```bash
/var/lib/redis/             # Persistence
/etc/redis/redis.conf       # Config
```

### CI/CD

**Jenkins:**
```bash
/var/lib/jenkins/           # Jenkins home
/var/log/jenkins/           # Logs
```

**GitLab Runner:**
```bash
/etc/gitlab-runner/config.toml
/var/log/gitlab-runner/
```

---

## File Type Indicators

```bash
ls -l
```

**Output explained:**
```
drwxr-xr-x 2 user group 4096 Feb 23 10:00 directory
-rw-r--r-- 1 user group 1024 Feb 23 10:00 file.txt
lrwxrwxrwx 1 user group    7 Feb 23 10:00 link -> target
```

| Symbol | Type | Description |
|--------|------|-------------|
| `-` | Regular file | Normal file |
| `d` | Directory | Folder |
| `l` | Symlink | Symbolic link |
| `c` | Character device | /dev/tty |
| `b` | Block device | /dev/sda |
| `s` | Socket | IPC socket |
| `p` | Pipe | Named pipe (FIFO) |

---

## Absolute vs Relative Paths

### Absolute Path
Starts from root `/`

```bash
/home/ketan/file.txt
/var/log/syslog
/etc/nginx/nginx.conf
```

### Relative Path
Relative to current directory

```bash
./file.txt              # Current directory
../file.txt             # Parent directory
../../etc/hosts         # Two levels up, then /etc/hosts
```

### Special Paths

```bash
.                       # Current directory
..                      # Parent directory
~                       # Home directory
~username               # Another user's home
-                       # Previous directory (cd -)
```

**Examples:**
```bash
cd ~                    # Go home
cd -                    # Go back
pwd                     # Print current directory
```

---

## Permission Structure

```bash
ls -l file.txt
-rw-r--r-- 1 user group 1024 Feb 23 10:00 file.txt
```

**Breakdown:**
```
- rw- r-- r--
│ │   │   │
│ │   │   └── Others (read)
│ │   └────── Group (read)
│ └────────── Owner (read + write)
└──────────── Type (file)
```

**Numeric permissions:**
```bash
chmod 644 file.txt      # rw-r--r--
chmod 755 script.sh     # rwxr-xr-x
chmod 600 key.pem       # rw-------
```

---

## Common Interview Questions

### Q1: "Where are logs stored in Linux?"
**Answer:**
```
Primary location: /var/log/

Key files:
- /var/log/syslog       → General system log
- /var/log/auth.log     → Authentication attempts
- /var/log/nginx/       → Web server logs
- journalctl            → Systemd journal (binary logs)

Application-specific logs usually in:
/var/log/<service-name>/
```

### Q2: "Where does Docker store container data?"
**Answer:**
```
/var/lib/docker/

Subdirectories:
- containers/   → Container metadata
- images/       → Image layers
- volumes/      → Persistent volumes
- overlay2/     → Union filesystem layers
```

### Q3: "How to find large files consuming disk space?"
**Answer:**
```bash
# Check disk usage
df -h

# Find largest directories
du -sh /* | sort -hr | head -10

# Common culprits:
/var/log/       # Old logs
/var/lib/docker # Docker images
/tmp/           # Temporary files
/home/          # User data

# Find large files
find / -type f -size +1G 2>/dev/null
```

### Q4: "Where are environment variables stored?"
**Answer:**
```
System-wide:
- /etc/environment      # All users
- /etc/profile          # Login shells
- /etc/bash.bashrc      # Interactive shells

User-specific:
- ~/.bashrc             # Interactive shells
- ~/.bash_profile       # Login shells
- ~/.profile            # POSIX-compliant

Current session:
- env                   # View all
- export VAR=value      # Set variable
```

### Q5: "Difference between /tmp and /var/tmp?"
**Answer:**
```
/tmp:
- Cleared on reboot
- Short-term storage
- Often tmpfs (RAM-based)
- Sticky bit set

/var/tmp:
- Preserved across reboots
- Long-term temporary storage
- Regular filesystem
- Cleaned by admin/cron
```

---

## Advanced Topics

### Filesystem Types

**Check filesystem:**
```bash
df -T
mount | grep ^/dev
lsblk -f
```

**Common types:**
```bash
ext4        # Default Linux filesystem
xfs         # RHEL/CentOS default
btrfs       # Advanced features (snapshots)
tmpfs       # RAM-based (fast)
overlay2    # Docker storage driver
nfs         # Network filesystem
```

### Inodes

**What is an inode?**
Data structure storing file metadata (permissions, timestamps, location).

**Check inodes:**
```bash
df -i                   # Inode usage
ls -i file.txt          # Show inode number
stat file.txt           # Detailed inode info
```

**Inode exhaustion:**
```bash
# Can run out of inodes even with free space
df -h                   # Shows space
df -i                   # Shows inodes

# Find directories with many files
find / -xdev -type d -exec sh -c 'echo $(ls -1 {} | wc -l) {}' \; | sort -rn | head -20
```

### Hard Links vs Symbolic Links

**Hard Link:**
```bash
ln source.txt hardlink.txt
# Same inode, same file
ls -i source.txt hardlink.txt  # Same inode number
```

**Symbolic Link:**
```bash
ln -s source.txt symlink.txt
# Different inode, points to file
ls -l symlink.txt              # Shows target
```

**Differences:**

| Feature | Hard Link | Symbolic Link |
|---------|-----------|---------------|
| Inode | Same | Different |
| Can link directories | No | Yes |
| Can cross filesystems | No | Yes |
| Target deleted | Still works | Broken link |

---

## Practical DevOps Scenarios

### Scenario 1: Debug Application Not Starting

```bash
# 1. Check logs
tail -f /var/log/syslog
journalctl -u myapp -f

# 2. Check service status
systemctl status myapp
cat /etc/systemd/system/myapp.service

# 3. Check permissions
ls -l /var/lib/myapp/
ls -l /etc/myapp/config.yaml

# 4. Check disk space
df -h
du -sh /var/lib/myapp

# 5. Check process
ps aux | grep myapp
cat /proc/$(pgrep myapp)/status
```

### Scenario 2: Clean Up Disk Space

```bash
# 1. Find space hogs
du -sh /* | sort -hr | head -10

# 2. Clean Docker
docker system prune -a --volumes

# 3. Clean logs
sudo journalctl --vacuum-time=7d
sudo find /var/log -name "*.log" -mtime +30 -delete

# 4. Clean package cache
sudo apt clean
sudo apt autoremove

# 5. Clean temp files
sudo rm -rf /tmp/*
sudo rm -rf /var/tmp/*
```

### Scenario 3: Deploy Application

```bash
# 1. Create service user
sudo useradd -r -s /bin/false myapp

# 2. Create directories
sudo mkdir -p /opt/myapp
sudo mkdir -p /var/lib/myapp
sudo mkdir -p /var/log/myapp
sudo mkdir -p /etc/myapp

# 3. Set permissions
sudo chown -R myapp:myapp /opt/myapp
sudo chown -R myapp:myapp /var/lib/myapp
sudo chown -R myapp:myapp /var/log/myapp

# 4. Deploy application
sudo cp app.jar /opt/myapp/
sudo cp config.yaml /etc/myapp/

# 5. Create systemd service
sudo nano /etc/systemd/system/myapp.service

# 6. Enable and start
sudo systemctl daemon-reload
sudo systemctl enable myapp
sudo systemctl start myapp
```

---

## Quick Reference Card

```
/ ─────────── Root directory (everything starts here)
│
├── /bin ──── Essential user commands (ls, cp, mv)
├── /sbin ─── System administration (fdisk, reboot)
├── /boot ─── Boot files (kernel, initrd, GRUB)
├── /dev ──── Device files (sda, tty, null)
├── /etc ──── Configuration files
├── /home ─── User home directories
├── /root ─── Root user home
├── /lib ──── Shared libraries
├── /lib64 ── 64-bit libraries
│
├── /usr ──── User applications (largest dir)
│   ├── /usr/bin ──── User binaries
│   ├── /usr/sbin ─── System binaries
│   ├── /usr/lib ──── Libraries
│   ├── /usr/share ── Shared data (man, docs)
│   └── /usr/local ── Locally compiled
│
├── /var ──── Variable data (changes frequently)
│   ├── /var/log ──── Logs (critical for DevOps)
│   ├── /var/lib ──── Application data (docker, mysql)
│   ├── /var/cache ── Cache data
│   └── /var/spool ── Queued data
│
├── /tmp ──── Temporary files (cleared on reboot)
├── /opt ──── Optional third-party apps
├── /proc ─── Process/kernel info (virtual)
├── /sys ──── Kernel/hardware info (virtual)
├── /run ──── Runtime data (tmpfs)
├── /mnt ──── Temporary mounts
├── /media ── Removable media
└── /srv ──── Service data
```

---

## Interview Quick Revision

### Core Concepts
* **/** root of filesystem
* **/bin** essential commands (ls, cp, mv)
* **/etc** all configurations
* **/var** logs & runtime data (critical for DevOps)
* **/usr** installed software
* **/home** user files
* **/proc** process info (virtual FS)
* **/dev** hardware as files
* **/tmp** temporary storage (cleared on reboot)
* **/opt** third-party apps

### DevOps Focus
* **Logs:** `/var/log/` and `journalctl`
* **Docker:** `/var/lib/docker/`
* **Configs:** `/etc/<service-name>/`
* **Systemd:** `/etc/systemd/system/`
* **Web root:** `/var/www/html/`
* **DB data:** `/var/lib/<database>/`

### Key Points
* FHS ensures consistency across distributions
* Virtual filesystems (/proc, /sys) provide kernel info
* /var is critical for logs and application state
* /etc contains all configuration
* Modern systems often symlink /bin → /usr/bin

---

## Additional Reading

### Books
* "The Linux Command Line" by William Shotts
* "Linux System Administration Handbook" by Evi Nemeth
* "How Linux Works" by Brian Ward

### Official Documentation
* [Filesystem Hierarchy Standard](https://refspecs.linuxfoundation.org/FHS_3.0/fhs/index.html)
* [Linux Documentation Project](https://tldp.org/)
* [systemd Documentation](https://www.freedesktop.org/wiki/Software/systemd/)

### Online Resources
* man hier (manual page about filesystem hierarchy)
* man 5 fstab (filesystem mount table)
* man 7 file-hierarchy (systemd perspective)

### Practice Commands
```bash
# Explore filesystem
tree -L 2 / 2>/dev/null
ls -la /
du -sh /*

# Read manuals
man hier
man 5 fstab
man proc

# Check your system
df -h
lsblk
mount
cat /etc/fstab
```

---

**Last Updated:** February 2026  
**Difficulty:** Beginner to Intermediate  
**Topics:** Linux, DevOps, System Administration, Filesystem