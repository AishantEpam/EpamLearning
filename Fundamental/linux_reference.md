# Linux Reference Guide

---

## 1. Linux Introduction

### What is Linux?
Linux is a Unix-based, open-source operating system built around the **Linux kernel** — the core layer managing hardware, processes, memory, and system calls. Unlike Unix (proprietary), Linux is free and community-driven.

### Linux Distributions
A distribution (distro) bundles the Linux kernel with package managers, tools, and desktop environments. Common families:

| Family | Distros | Package Manager |
|---|---|---|
| Debian | Ubuntu, Mint | `apt` |
| Red Hat | RHEL, Fedora, CentOS | `yum` / `dnf` |
| Arch | Arch, Manjaro | `pacman` |
| SUSE | openSUSE, SLES | `zypper` |

---

### Shell — Architecture & Types
The **shell** is a command interpreter sitting between the user and the kernel.

**Basic Architecture:** `User → Shell → Kernel → Hardware`

| Shell | Description |
|---|---|
| `sh` | Bourne Shell — original Unix shell |
| `bash` | Bourne Again Shell — most common on Linux |
| `zsh` | Extended bash with better autocomplete/plugins |
| `ksh` | Korn Shell — scripting-focused |
| `csh/tcsh` | C-like syntax, popular on BSD |

**bash** is the default on most Linux distros and the standard for scripting.

---

### File Systems

**Linux File Systems:**
- `ext2` — No journaling; fast, simple
- `ext3` — Adds journaling to ext2
- `ext4` — Default on most modern distros; large file support, extents
- `xfs` — High-performance, good for large files
- `btrfs` — Copy-on-write, snapshots, RAID support

**Windows File Systems:**
- `FAT16 / FAT32` — Simple, no permissions, cross-platform compatible
- `NTFS` — Journaling, permissions, large volumes

**Linux Directory Structure (FHS):**
```
/           Root
├── bin     Essential binaries
├── etc     Configuration files
├── home    User home directories
├── var     Variable data (logs, mail)
├── tmp     Temporary files
├── usr     User programs and libraries
├── dev     Device files
├── proc    Virtual kernel/process info
└── sys     Virtual hardware info
```

**Inodes:** Every file has an inode storing metadata (permissions, owner, timestamps, block pointers) — not the filename.

**Hard Links:** Multiple directory entries pointing to the same inode. Deleting one does not remove the data.
```bash
ln file.txt hardlink.txt
```

**Soft (Symbolic) Links:** A pointer to another path. Breaks if the target is deleted.
```bash
ln -s /path/to/original link.txt
```

---

### Logical Volume Manager (LVM)

**Advantages:** Resize volumes without downtime, snapshots, span multiple disks.  
**Disadvantages:** Complexity, slight performance overhead, recovery can be harder.

**Layers:**
1. **Physical Volume (PV):** Raw disk or partition (`pvcreate /dev/sdb`)
2. **Volume Group (VG):** Pool of PVs (`vgcreate vg_data /dev/sdb`)
3. **Logical Volume (LV):** Virtual partition from the pool (`lvcreate -L 10G -n lv_data vg_data`)
4. **Filesystem:** Format and mount the LV (`mkfs.ext4 /dev/vg_data/lv_data`)

---

### Swap

Swap extends RAM to disk. **Swappiness** (0–100) controls how aggressively the kernel uses swap (`vm.swappiness=10` = prefer RAM).

**Add swap as an LVM LV:**
```bash
lvcreate -L 2G -n lv_swap vg_data
mkswap /dev/vg_data/lv_swap
swapon /dev/vg_data/lv_swap
```

**Create/remove a swap file:**
```bash
dd if=/dev/zero of=/swapfile bs=1M count=2048
chmod 600 /swapfile && mkswap /swapfile && swapon /swapfile
# Remove:
swapoff /swapfile && rm /swapfile
```

---

### Disk Quotas
Quotas limit disk usage per user or group. Enabled via `/etc/fstab` with `usrquota` / `grpquota` mount options.
```bash
quotacheck -cum /home   # Initialize quota files
quotaon /home           # Enable quotas
edquota -u username     # Edit user quota
repquota /home          # Report usage
```

---

### Boot Loaders

| Loader | Notes |
|---|---|
| **LILO** | Legacy Linux Loader; simple but requires manual re-run on config changes |
| **GRUB** | Grand Unified Bootloader; supports multiple OSes, scripting, auto-detection |

GRUB is the modern standard. Config lives in `/etc/default/grub`; apply with `update-grub`.

---

### Run Levels

| Level | Description |
|---|---|
| 0 | Halt (shutdown) |
| 1 | Single-user mode (rescue) |
| 2 | Multi-user, no network |
| 3 | Multi-user with network (server default) |
| 4 | Undefined/custom |
| 5 | Multi-user with GUI |
| 6 | Reboot |

`systemd` uses **targets** instead: `multi-user.target` ≈ runlevel 3, `graphical.target` ≈ runlevel 5.

---

## 2. Shell Introduction

### Bash Startup Files

| File | Scope |
|---|---|
| `/etc/profile` | System-wide, login shells |
| `~/.bash_profile` | User login shell |
| `~/.bashrc` | User interactive non-login shell |
| `~/.bash_logout` | Runs on logout |

### Shell & Environment Variables
- **Shell variable:** Local to current shell — `VAR=value`
- **Environment variable:** Exported to child processes — `export VAR=value`
- View all: `env` or `printenv`; view one: `echo $VAR`

### Text Editors — visudo
`visudo` safely edits `/etc/sudoers` with syntax checking. Always use it instead of editing the file directly.
```bash
sudo visudo
```

### Filesystem Search Tools

| Command | Use |
|---|---|
| `find / -name file.txt` | Real-time recursive search |
| `locate file.txt` | Fast database search (requires `updatedb`) |
| `grep -r "pattern" /dir` | Search file contents |

### Xargs
Converts stdin into arguments for another command:
```bash
find . -name "*.log" | xargs rm -f
echo "file1 file2" | xargs -n1 touch
```

### Working with Archives

```bash
# zip/unzip
zip archive.zip file1 file2
unzip archive.zip

# tar
tar -cvf archive.tar dir/        # Create
tar -xvf archive.tar             # Extract
tar -czvf archive.tar.gz dir/    # Create + gzip
tar -xzvf archive.tar.gz         # Extract gzip

# gzip (compress single files)
gzip file.txt        # → file.txt.gz
gunzip file.txt.gz
```

---

## 3. Package Management

### Software Management

| Distro | Install | Remove | Update |
|---|---|---|---|
| Debian/Ubuntu | `apt install pkg` | `apt remove pkg` | `apt upgrade` |
| RHEL/CentOS | `yum install pkg` | `yum remove pkg` | `yum update` |
| Fedora | `dnf install pkg` | `dnf remove pkg` | `dnf upgrade` |

### Alternatives
Manages multiple versions of the same tool (e.g., `java`, `python`):
```bash
update-alternatives --config java
```

### Service Management

**SysVinit (init.d):**
```bash
service nginx start | stop | restart | status
/etc/init.d/nginx start
```

**systemd (modern):**
```bash
systemctl start | stop | restart | enable | disable | status nginx
```

### Cron (`crond`)
Schedules recurring tasks. Edit with `crontab -e`.

```
# Format: min hour day month weekday command
0 2 * * * /usr/bin/backup.sh      # Daily at 2am
*/15 * * * * /usr/bin/check.sh    # Every 15 minutes
```

System cron dirs: `/etc/cron.daily/`, `/etc/cron.weekly/`, `/etc/cron.monthly/`

---

## 4. Users, Groups, Permissions

### Users & Groups
```bash
useradd username && passwd username    # Create user
usermod -aG groupname username         # Add to group
userdel -r username                    # Delete user + home
groupadd groupname                     # Create group
id username                            # Show UID/GID/groups
```

### Permission Model

**Format:** `[type][owner][group][others]` → e.g., `-rwxr-xr--`

```bash
chmod 755 file       # rwxr-xr-x
chmod u+x file       # Add execute for owner
chown user:group file
chgrp group file
```

**Special Bits:**
- **Sticky bit** (`chmod +t /tmp`): Only file owner can delete in shared dirs
- **SUID** (`chmod u+s binary`): Runs as file owner (e.g., `passwd`)
- **GUID** (`chmod g+s dir`): New files inherit group of directory

**Extended Attributes:**
```bash
lsattr file          # List attributes
chattr +i file       # Make immutable (even root can't delete)
chattr -i file       # Remove immutable
```

### SELinux
Security-Enhanced Linux enforces mandatory access control (MAC) beyond DAC.

- **Modes:** `Enforcing` (blocks & logs), `Permissive` (logs only), `Disabled`
- Check: `getenforce`; set temporarily: `setenforce 0`
- Persistent config: `/etc/selinux/config`
- Labels: `ls -Z file`; restore: `restorecon -Rv /path`

---

## 5. Networking & Remote Access

### Network Configuration

```bash
ifconfig eth0                   # Legacy: show interface info
ip addr show                    # Modern equivalent
ip link set eth0 up             # Bring interface up
ip route show                   # Show routing table
ip route add default via 192.168.1.1   # Add default gateway
```

**Name Service Switch (NSS):** `/etc/nsswitch.conf` controls lookup order for hosts, users, etc. (e.g., `hosts: files dns`).

### Networking Tools

| Tool | Use |
|---|---|
| `ping host` | Test reachability / latency |
| `nslookup domain` | DNS lookup |
| `netstat -tuln` | Open ports and connections |
| `ss -tuln` | Modern replacement for netstat |
| `whois domain` | Domain registration info |
| `tcpdump -i eth0` | Packet capture / analysis |

### Firewall

**firewalld** (dynamic, zone-based):
```bash
firewall-cmd --list-all
firewall-cmd --add-service=http --permanent
firewall-cmd --add-port=8080/tcp --permanent
firewall-cmd --reload
```

**iptables** (static, rule-based — lower level):
```bash
iptables -A INPUT -p tcp --dport 22 -j ACCEPT
iptables -A INPUT -j DROP
iptables -L -n -v
```

**firewalld vs iptables:** firewalld supports dynamic rule changes without flushing all rules; iptables requires manual management but offers finer control. firewalld actually uses nftables/iptables under the hood.

**Masquerading (NAT):**
```bash
firewall-cmd --add-masquerade --permanent
```

**Port Forwarding:**
```bash
firewall-cmd --add-forward-port=port=80:proto=tcp:toport=8080 --permanent
```

### Remote Access

| Tool | Port | Notes |
|---|---|---|
| **SSH** | 22 | Encrypted; use key-based auth |
| **Telnet** | 23 | Unencrypted — avoid in production |
| **SFTP** | 22 | Secure file transfer over SSH |
| **FTP** | 21 | Unencrypted; use SFTP/FTPS instead |

**SSH Key Auth:**
```bash
ssh-keygen -t ed25519
ssh-copy-id user@host
```

**Bastion / ProxyJump:**
```bash
ssh -J bastion_user@bastion target_user@private_host
# Or in ~/.ssh/config:
# ProxyJump bastion_user@bastion
```

---

## 6. Monitoring, Process Control & Logs

### Process Management

```bash
top                      # Real-time process viewer
htop                     # Interactive top (install separately)
ps aux                   # Snapshot of all processes
ps -ef | grep nginx      # Find specific process
kill -9 PID              # Force kill process
killall nginx            # Kill by name
```

### CPU Monitoring

```bash
lscpu                    # CPU architecture info
mpstat -P ALL 1          # Per-core CPU stats every 1s
sar -u 5 3               # CPU usage: 3 samples, 5s interval
```

### Memory Monitoring

```bash
free -h                  # Memory and swap usage (human-readable)
vmstat 2 5               # Virtual memory stats: 5 samples, 2s interval
```

### Storage Monitoring

```bash
df -h                    # Disk usage per filesystem
du -sh /var/log          # Directory size
lsof +D /var/log         # Open files in a directory
iostat -x 1              # Disk I/O stats per second
```

### Logs

```bash
dmesg                    # Kernel ring buffer (boot messages, hardware events)
dmesg | grep -i error    # Filter errors

journalctl               # All systemd logs
journalctl -u nginx      # Logs for specific service
journalctl -f            # Follow live (like tail -f)
journalctl --since "1 hour ago"
```

Traditional logs also live in `/var/log/`: `syslog`, `auth.log`, `messages`, `kern.log`.

---

*This guide covers core Linux concepts for system administration. For deeper dives, refer to `man` pages and the official documentation of your distribution.*
