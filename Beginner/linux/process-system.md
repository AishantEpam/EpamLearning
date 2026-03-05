# Linux Process Hierarchy, CPU & Memory Diagnostics, systemd, journald

## Topic Level
**Fundamentals → Advanced (DevOps & SRE Context)**

---

## 🧬 Process Hierarchy

Linux uses a **parent → child process model**.

Every process has:
- **PID** (Process ID) - unique identifier
- **PPID** (Parent PID) - who spawned this process
- **UID** (User ID) - who owns the process
- **State** - current status (running, sleeping, etc.)
- **Priority** - scheduling priority

**Root of all processes:**
```
PID 1 → systemd (on modern systems)
PID 1 → init (on older systems)
```

**Key concept:** If parent dies, children are adopted by PID 1

---

## Process Tree Hierarchy

```mermaid
flowchart TB
    A[systemd - PID 1] --> B[sshd - PID 800]
    A --> C[nginx master - PID 1234]
    A --> D[dockerd - PID 1500]
    B --> E[bash - PID 2000]
    C --> F[nginx worker - PID 1235]
    C --> G[nginx worker - PID 1236]
    E --> H[python app.py - PID 2100]
    D --> I[containerd - PID 1501]
```

---

## View Process Hierarchy

### pstree - Visual Tree

```bash
pstree
# Shows ASCII tree of all processes

pstree -p
# Shows with PIDs

pstree -u
# Shows with users

pstree -a
# Shows with arguments
```

**Example output:**
```
systemd─┬─sshd───sshd───bash───pstree
        ├─nginx───2*[nginx]
        ├─dockerd───containerd
        └─systemd-journal
```

---

### ps - Detailed Process Info

**Show process tree:**
```bash
ps -ef --forest
ps axjf
```

**All processes with details:**
```bash
ps aux
# a = all users
# u = user-oriented format
# x = include processes without controlling terminal
```

**Custom format:**
```bash
ps -eo pid,ppid,user,cmd --sort=-ppid
# -e = all processes
# -o = custom output format
# --sort = sort by PPID
```

**Find process by name:**
```bash
ps aux | grep nginx
pgrep nginx              # PIDs only
pgrep -a nginx           # PIDs with command
```

---

## Process Information in /proc

**Every process has directory:**
```bash
/proc/<PID>/
```

**Key files:**
```bash
/proc/<PID>/cmdline      # Command line
/proc/<PID>/environ      # Environment variables
/proc/<PID>/status       # Status information
/proc/<PID>/fd/          # Open file descriptors
/proc/<PID>/cwd          # Current working directory
/proc/<PID>/exe          # Executable path
/proc/<PID>/limits       # Resource limits
```

**View process info:**
```bash
cat /proc/1234/cmdline   # Command that started process
ls -l /proc/1234/fd/     # Open files
cat /proc/1234/status    # Detailed status
```

---

## Process States

| State | Symbol | Meaning | When It Happens |
|-------|--------|---------|-----------------|
| **Running** | R | Currently executing or runnable | Active process on CPU |
| **Sleeping** | S | Interruptible sleep | Waiting for event (I/O, timer) |
| **Disk Sleep** | D | Uninterruptible sleep | Waiting for I/O (cannot be killed) |
| **Zombie** | Z | Terminated but not reaped | Parent hasn't called wait() |
| **Stopped** | T | Stopped by signal | Ctrl+Z or SIGSTOP |
| **Tracing Stop** | t | Stopped by debugger | GDB debugging |

**Check state:**
```bash
ps aux | awk '{print $1, $2, $8, $11}'
# Shows USER, PID, STATE, COMMAND

ps -eo pid,state,cmd
```

---

### Zombie Processes

**What is a zombie?**
- Process finished execution
- Parent hasn't collected exit status
- Takes up PID but no resources

**Find zombies:**
```bash
ps aux | awk '$8=="Z"'
ps -eo pid,ppid,state,cmd | grep "^Z"
```

**Fix zombies:**
```bash
# Find parent
ps -o ppid= -p <zombie_pid>

# Kill parent (not ideal)
kill -TERM <parent_pid>

# Better: Fix parent to properly wait() for children
```

---

## Process Management Commands

### Start Process

**Foreground:**
```bash
./myapp
```

**Background:**
```bash
./myapp &
# Returns PID
```

**Nohup (survive logout):**
```bash
nohup ./myapp > output.log 2>&1 &
```

**Screen/tmux (persistent session):**
```bash
screen -S myapp
./myapp
# Ctrl+A, D to detach

screen -r myapp    # Reattach
```

---

### Kill Process

**Signals:**

| Signal | Number | Effect | Use Case |
|--------|--------|--------|----------|
| SIGTERM | 15 | Graceful termination | Default kill |
| SIGKILL | 9 | Force kill | When TERM fails |
| SIGHUP | 1 | Hang up | Reload config |
| SIGINT | 2 | Interrupt (Ctrl+C) | Terminal interrupt |
| SIGSTOP | 19 | Pause process | Debugging |
| SIGCONT | 18 | Continue process | Resume after STOP |

**Kill commands:**
```bash
kill <pid>              # SIGTERM (graceful)
kill -15 <pid>          # Explicit SIGTERM
kill -9 <pid>           # SIGKILL (force)
kill -TERM <pid>        # Named signal
kill -HUP <pid>         # Reload config

killall nginx           # Kill by name
pkill nginx             # Kill by pattern
killall -u username     # Kill all by user
```

**Kill process tree:**
```bash
kill -TERM -$(ps -o pgid= <pid> | grep -o [0-9]*)
# Kills process and all children
```

---

### Process Priority (Nice Values)

**Nice values:** -20 (highest priority) to 19 (lowest)

**View priority:**
```bash
ps -eo pid,ni,cmd
# ni = nice value
```

**Start with priority:**
```bash
nice -n 10 ./myapp      # Lower priority
nice -n -5 ./myapp      # Higher (requires root)
```

**Change priority:**
```bash
renice 10 -p <pid>      # Lower priority
sudo renice -5 -p <pid> # Higher priority
```

---

## 🧠 CPU Diagnostics

### CPU Architecture Info

```bash
lscpu
# Shows:
# - Architecture (x86_64)
# - CPU cores
# - Threads per core
# - CPU MHz
# - Cache sizes
```

**Count cores:**
```bash
nproc                           # Total cores
nproc --all                     # All cores
grep -c processor /proc/cpuinfo # Alternative
```

**View detailed CPU info:**
```bash
cat /proc/cpuinfo
```

---

### top - Real-time Monitoring

```bash
top
```

**Key fields:**
```
PID     Process ID
USER    Owner
PR      Priority
NI      Nice value
VIRT    Virtual memory
RES     Resident memory (physical RAM)
SHR     Shared memory
S       State (R/S/D/Z/T)
%CPU    CPU usage
%MEM    Memory usage
TIME+   Total CPU time
COMMAND Process name
```

**top commands (while running):**
```
1       Toggle per-CPU display
P       Sort by CPU
M       Sort by memory
c       Show full command
k       Kill process
r       Renice process
h       Help
q       Quit
```

**Batch mode (for scripts):**
```bash
top -bn1 > top_snapshot.txt
# -b = batch mode
# -n1 = one iteration
```

---

### htop - Enhanced Interactive Monitor

```bash
htop
```

**Features:**
- Color-coded display
- Mouse support
- Process tree view (F5)
- Per-core CPU graphs
- Easier to use than top

**Install:**
```bash
sudo apt install htop     # Debian/Ubuntu
sudo yum install htop     # RHEL/CentOS
```

**Navigation:**
```
F1      Help
F2      Setup
F3      Search
F4      Filter
F5      Tree view
F6      Sort by
F9      Kill
F10     Quit
Space   Tag process
```

---

### Load Average

**Check load:**
```bash
uptime
# 10:30:00 up 5 days, 3:25, 2 users, load average: 0.52, 0.60, 0.70

cat /proc/loadavg
# 0.52 0.60 0.70 2/180 12345
# 1min 5min 15min running/total last_pid
```

**Interpretation:**
```
Load Average = Number of processes waiting for CPU

Example (4-core system):
- 4.0  = 100% utilized (healthy)
- 2.0  = 50% utilized (good)
- 8.0  = 200% utilized (overloaded)
- 12.0 = 300% utilized (severe bottleneck)

Rule of thumb:
Load per core < 0.7  = Healthy
Load per core = 1.0  = Fully utilized
Load per core > 1.0  = Waiting/queued
```

**Calculate load per core:**
```bash
uptime | awk '{print $(NF-2)}' | sed 's/,//' | awk -v cores=$(nproc) '{print $1/cores}'
```

---

### mpstat - Multi-Processor Statistics

```bash
mpstat
# Overall CPU statistics

mpstat -P ALL
# Per-CPU statistics

mpstat -P ALL 1 5
# Update every 1 second, 5 times
```

**Install:**
```bash
sudo apt install sysstat
```

---

### pidstat - Per-Process Statistics

```bash
pidstat
# CPU statistics per process

pidstat -p <pid>
# Specific process

pidstat -p <pid> 1
# Update every second

pidstat -r
# Memory statistics

pidstat -d
# Disk I/O statistics
```

---

### Find CPU-Intensive Processes

**Top CPU consumers:**
```bash
ps aux --sort=-%cpu | head -10

# Or with custom format
ps -eo pid,ppid,cmd,%cpu --sort=-%cpu | head -10
```

**Processes using more than 50% CPU:**
```bash
ps aux | awk '$3 > 50.0 {print $0}'
```

**Monitor specific process:**
```bash
watch -n 1 'ps -p <pid> -o %cpu,cmd'
```

---

## 🧠 Memory Diagnostics

### free - Memory Overview

```bash
free -h
# -h = human-readable (GB, MB)
```

**Output explained:**
```
              total        used        free      shared  buff/cache   available
Mem:           16Gi       8.0Gi       2.0Gi       500Mi       6.0Gi        7.5Gi
Swap:          8.0Gi       1.0Gi       7.0Gi
```

**Fields:**
- **total:** Total physical RAM
- **used:** Used by processes (excluding cache/buffers)
- **free:** Completely unused memory
- **shared:** Memory used by tmpfs
- **buff/cache:** Used by kernel for caching (can be reclaimed)
- **available:** Memory available for new processes (includes reclaimable cache)

**Key insight:** `available` is more important than `free`

**Update every second:**
```bash
watch -n 1 free -h
```

---

### Memory by Process

**Top memory consumers:**
```bash
ps aux --sort=-%mem | head -10

# With custom format
ps -eo pid,ppid,cmd,pmem --sort=-pmem | head -10
```

**Specific process memory:**
```bash
ps -p <pid> -o pid,vsz,rss,cmd
# vsz = Virtual memory (KB)
# rss = Resident memory / physical RAM (KB)
```

**Sum memory by user:**
```bash
ps aux | awk '{arr[$1]+=$6} END {for (i in arr) print i, arr[i]/1024, "MB"}'
```

---

### /proc/meminfo - Detailed Memory Info

```bash
cat /proc/meminfo
```

**Key fields:**
```
MemTotal:       Total RAM
MemFree:        Free memory
MemAvailable:   Available for new processes
Buffers:        Buffer cache
Cached:         Page cache
SwapTotal:      Total swap
SwapFree:       Free swap
Dirty:          Modified pages (not yet written to disk)
Writeback:      Being written to disk
AnonPages:      Anonymous memory (not file-backed)
Mapped:         Memory-mapped files
Slab:           Kernel data structures
```

**Check specific value:**
```bash
grep MemAvailable /proc/meminfo
awk '/MemAvailable/ {print $2/1024 " MB"}' /proc/meminfo
```

---

### vmstat - Virtual Memory Statistics

```bash
vmstat 1 10
# Update every 1 second, 10 times
```

**Output columns:**
```
procs:
  r: Runnable processes (CPU queue)
  b: Blocked processes (I/O wait)

memory:
  swpd: Swapped memory
  free: Free memory
  buff: Buffer cache
  cache: Page cache

swap:
  si: Swap in (from disk)
  so: Swap out (to disk)

io:
  bi: Blocks in (read from disk)
  bo: Blocks out (written to disk)

system:
  in: Interrupts per second
  cs: Context switches per second

cpu:
  us: User time
  sy: System time
  id: Idle time
  wa: I/O wait
  st: Stolen time (VM)
```

**High swap activity (si/so) = memory pressure**

---

### smem - Memory Reporting Tool

```bash
sudo smem
# Memory usage by process

sudo smem -u
# Per user

sudo smem -r
# Reverse sort (highest first)
```

**Install:**
```bash
sudo apt install smem
```

---

### Check Memory Limits

**System limits:**
```bash
ulimit -a
# Shows all limits

ulimit -m          # Max memory size
ulimit -v          # Virtual memory
```

**Process limits:**
```bash
cat /proc/<pid>/limits
```

**Cgroup memory limits:**
```bash
cat /sys/fs/cgroup/memory/memory.limit_in_bytes
cat /sys/fs/cgroup/memory/memory.usage_in_bytes
```

---

### Swap Management

**View swap:**
```bash
swapon --show
# Shows active swap devices

free -h | grep Swap
```

**Create swap file:**
```bash
# Create 2GB swap
sudo fallocate -l 2G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile

# Make permanent
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
```

**Disable swap:**
```bash
sudo swapoff -a
```

**Swappiness (0-100):**
```bash
cat /proc/sys/vm/swappiness
# 60 = default
# 0 = use swap only when necessary
# 100 = swap aggressively

# Change temporarily
sudo sysctl vm.swappiness=10

# Change permanently
echo "vm.swappiness=10" | sudo tee -a /etc/sysctl.conf
```

---

### OOM Killer

**What is OOM Killer?**
- Out-Of-Memory Killer
- Kernel mechanism when system runs out of memory
- Kills processes to free memory

**View OOM scores:**
```bash
# Lower score = less likely to be killed
ps -eo pid,comm,oom_score | sort -k3 -n
```

**Set OOM adjust:**
```bash
# -1000 = never kill
# 1000 = kill first
echo -1000 > /proc/<pid>/oom_score_adj
```

**Check OOM events:**
```bash
dmesg | grep -i "out of memory"
grep -i "killed process" /var/log/syslog
journalctl -k | grep -i "out of memory"
```

---

## 🧰 Disk & I/O Diagnostics

### iostat - I/O Statistics

```bash
iostat
# CPU and device I/O

iostat -x
# Extended statistics

iostat -x 1 10
# Update every second
```

**Key metrics:**
```
%iowait     CPU waiting for I/O
tps         Transactions per second
kB_read/s   Read throughput
kB_wrtn/s   Write throughput
%util       Device utilization
```

**High %iowait = disk bottleneck**

---

### iotop - I/O by Process

```bash
sudo iotop
# Real-time I/O monitor

sudo iotop -o
# Only show processes doing I/O
```

**Install:**
```bash
sudo apt install iotop
```

---

### Disk Usage

**Filesystem usage:**
```bash
df -h
# -h = human-readable

df -i
# Inode usage
```

**Directory usage:**
```bash
du -sh *
# Size of each item in current directory

du -sh /var/log
# Size of specific directory

du -h --max-depth=1 /
# Top-level directories
```

**Find large files:**
```bash
find / -type f -size +1G 2>/dev/null
# Files larger than 1GB

du -ah / | sort -rh | head -20
# Largest 20 files/directories
```

---

## ⚙️ systemd – Init System

**systemd is:**
- **PID 1** - First process started by kernel
- **Init system** - Manages system startup
- **Service manager** - Controls services/daemons
- **Replaced:** SysV init, Upstart

**Manages:**
- Services (daemons)
- Sockets (socket activation)
- Devices
- Mounts (filesystems)
- Timers (cron-like scheduling)
- Targets (runlevels)

---

### systemd Unit Types

| Unit Type | Extension | Purpose | Example |
|-----------|-----------|---------|---------|
| **Service** | .service | Background services | nginx.service |
| **Socket** | .socket | Socket activation | docker.socket |
| **Timer** | .timer | Scheduled tasks | backup.timer |
| **Target** | .target | Group of units (like runlevels) | multi-user.target |
| **Mount** | .mount | Filesystem mounts | home.mount |
| **Automount** | .automount | Automount points | proc-sys-fs-binfmt_misc.automount |
| **Device** | .device | Device units | dev-sda1.device |
| **Swap** | .swap | Swap files/partitions | dev-sda2.swap |
| **Path** | .path | Path-based activation | maildir.path |
| **Slice** | .slice | Resource management | user.slice |

---

### Manage Services

**Basic operations:**
```bash
systemctl start nginx           # Start service
systemctl stop nginx            # Stop service
systemctl restart nginx         # Restart service
systemctl reload nginx          # Reload config (if supported)
systemctl status nginx          # Show status
systemctl is-active nginx       # Check if running
systemctl is-enabled nginx      # Check if auto-start
```

**Enable/Disable (auto-start):**
```bash
systemctl enable nginx          # Start on boot
systemctl enable --now nginx    # Enable and start immediately
systemctl disable nginx         # Don't start on boot
systemctl mask nginx            # Completely disable (cannot be started)
systemctl unmask nginx          # Remove mask
```

**View service details:**
```bash
systemctl show nginx            # All properties
systemctl cat nginx             # Show unit file
systemctl list-dependencies nginx   # Dependencies
```

---

### List Units

**All units:**
```bash
systemctl list-units
```

**Services only:**
```bash
systemctl list-units --type=service

systemctl list-units --type=service --state=active
systemctl list-units --type=service --state=failed
```

**All installed units:**
```bash
systemctl list-unit-files
systemctl list-unit-files --type=service
```

**Timers:**
```bash
systemctl list-timers
```

---

### System Targets (Runlevels)

| Target | Traditional Runlevel | Purpose |
|--------|---------------------|---------|
| poweroff.target | 0 | Shutdown |
| rescue.target | 1 | Single-user mode |
| multi-user.target | 3 | Multi-user, no GUI |
| graphical.target | 5 | Multi-user with GUI |
| reboot.target | 6 | Reboot |

**Change target:**
```bash
systemctl isolate multi-user.target
systemctl isolate graphical.target
```

**Get default target:**
```bash
systemctl get-default
```

**Set default target:**
```bash
systemctl set-default multi-user.target
```

---

### Service File Locations

**Priority order (highest to lowest):**
```
1. /etc/systemd/system/          # Admin overrides
2. /run/systemd/system/          # Runtime units
3. /lib/systemd/system/          # Package-installed
   /usr/lib/systemd/system/      # (same, different distros)
```

**Find unit file:**
```bash
systemctl cat nginx
systemctl show -p FragmentPath nginx
```

---

### Create Custom Service

**Service file: `/etc/systemd/system/myapp.service`**

```ini
[Unit]
Description=My Application
Documentation=https://example.com/docs
After=network.target
Wants=docker.service
Requires=postgresql.service

[Service]
Type=simple
User=myapp
Group=myapp
WorkingDirectory=/opt/myapp
ExecStart=/usr/bin/python3 /opt/myapp/app.py
ExecReload=/bin/kill -HUP $MAINPID
Restart=always
RestartSec=10
StandardOutput=journal
StandardError=journal

# Resource limits
LimitNOFILE=65536
MemoryLimit=2G
CPUQuota=200%

# Security
PrivateTmp=yes
NoNewPrivileges=true
ProtectSystem=strict
ProtectHome=true

[Install]
WantedBy=multi-user.target
```

**Sections explained:**

**[Unit]:**
- `Description` - Human-readable description
- `After` - Start after these units
- `Wants` - Weak dependency
- `Requires` - Strong dependency (service fails if dependency fails)

**[Service]:**
- `Type` - Service type (simple, forking, oneshot, notify, dbus)
- `User/Group` - Run as this user/group
- `WorkingDirectory` - Working directory
- `ExecStart` - Command to start service
- `ExecStop` - Command to stop (optional)
- `ExecReload` - Command to reload config
- `Restart` - Restart policy (no, always, on-failure, on-abnormal)
- `RestartSec` - Time between restarts

**[Install]:**
- `WantedBy` - Target that wants this service

**Reload and start:**
```bash
sudo systemctl daemon-reload
sudo systemctl start myapp
sudo systemctl enable myapp
sudo systemctl status myapp
```

---

### Service Types

| Type | When to Use | Behavior |
|------|-------------|----------|
| **simple** | Default, process doesn't fork | systemd considers started immediately |
| **forking** | Daemon forks (like Nginx) | systemd waits for parent to exit |
| **oneshot** | One-time tasks (scripts) | Waits for completion before continuing |
| **notify** | Service sends ready notification | Uses sd_notify() |
| **dbus** | Service takes D-Bus name | Waits for D-Bus name acquisition |

---

### systemd-analyze - Boot Performance

**Total boot time:**
```bash
systemd-analyze
# Startup finished in 3.2s (kernel) + 12.5s (userspace) = 15.7s
```

**Time per unit:**
```bash
systemd-analyze blame
# Lists units sorted by startup time
```

**Critical chain:**
```bash
systemd-analyze critical-chain
# Shows bottleneck in boot process
```

**Plot boot:**
```bash
systemd-analyze plot > boot.svg
# Creates visual timeline
```

---

## 📜 journald – Centralized Logging

**journald** is systemd's logging service.

**Collects logs from:**
- Systemd services
- Kernel messages
- Syslog
- Standard output/error of services
- Audit logs

**Storage:**
```
/var/log/journal/        # Persistent (if directory exists)
/run/log/journal/        # Volatile (RAM, lost on reboot)
```

**Format:** Binary (structured, indexed, compressed)

---

### journalctl - Query Logs

**Basic viewing:**
```bash
journalctl
# All logs (paged)

journalctl -e
# Jump to end

journalctl -r
# Reverse order (newest first)

journalctl -n 50
# Last 50 lines

journalctl --no-pager
# No paging (for scripts)
```

---

### Follow Logs (Real-time)

```bash
journalctl -f
# Like tail -f

journalctl -f -n 100
# Follow, starting with last 100 lines
```

---

### Filter by Service

```bash
journalctl -u nginx
# All logs for nginx

journalctl -u nginx -f
# Follow nginx logs

journalctl -u nginx -u mysql
# Multiple services
```

---

### Filter by Time

```bash
journalctl --since "2026-02-23 10:00:00"
journalctl --until "2026-02-23 12:00:00"

journalctl --since "1 hour ago"
journalctl --since "30 min ago"
journalctl --since "yesterday"
journalctl --since "today"

journalctl --since "2 days ago" --until "1 day ago"
```

---

### Filter by Boot

```bash
journalctl -b
# Current boot

journalctl -b -1
# Previous boot

journalctl -b -2
# Two boots ago

journalctl --list-boots
# List all boots
```

---

### Filter by Priority

| Priority | Number | Meaning |
|----------|--------|---------|
| emerg | 0 | System unusable |
| alert | 1 | Action required immediately |
| crit | 2 | Critical condition |
| err | 3 | Error condition |
| warning | 4 | Warning condition |
| notice | 5 | Normal but significant |
| info | 6 | Informational |
| debug | 7 | Debug messages |

```bash
journalctl -p err
# Errors and above (err, crit, alert, emerg)

journalctl -p warning
# Warnings and above

journalctl -p err -b
# Errors from current boot
```

---

### Filter by User

```bash
journalctl _UID=1000
# Logs from UID 1000

journalctl _UID=$(id -u ketan)
# Logs from user ketan
```

---

### Filter by Process

```bash
journalctl _PID=1234
# Logs from PID 1234

journalctl _COMM=nginx
# Logs from nginx command
```

---

### Kernel Messages

```bash
journalctl -k
# Kernel messages only (like dmesg)

journalctl -k -b
# Kernel messages from current boot
```

---

### Output Formats

```bash
journalctl -o short
# Default format

journalctl -o verbose
# All fields

journalctl -o json
# JSON format

journalctl -o json-pretty
# Pretty-printed JSON

journalctl -o cat
# Message only (no metadata)
```

---

### Export and Analyze

**Export to file:**
```bash
journalctl -u nginx --since today > nginx-today.log

journalctl -b -o json > boot.json
```

**Disk usage:**
```bash
journalctl --disk-usage
```

**Vacuum (clean old logs):**
```bash
sudo journalctl --vacuum-time=7d
# Keep only 7 days

sudo journalctl --vacuum-size=1G
# Keep only 1GB

sudo journalctl --vacuum-files=10
# Keep only 10 files
```

---

### journald Configuration

**Config file:** `/etc/systemd/journald.conf`

**Key settings:**
```ini
[Journal]
Storage=persistent         # Store on disk
SystemMaxUse=1G           # Max disk usage
RuntimeMaxUse=100M        # Max RAM usage
MaxRetentionSec=1month    # Keep logs for 1 month
ForwardToSyslog=yes       # Forward to syslog
Compress=yes              # Compress logs
```

**Restart after config change:**
```bash
sudo systemctl restart systemd-journald
```

---

## 🧪 DevOps & SRE Use Cases

### Scenario 1: Debug Failing Service

**Step-by-step:**
```bash
# 1. Check service status
systemctl status myapp

# 2. View recent logs
journalctl -u myapp -n 100

# 3. Follow logs in real-time
journalctl -u myapp -f

# 4. Check for errors
journalctl -u myapp -p err

# 5. Check resource usage
ps aux | grep myapp
top -p $(pgrep myapp)

# 6. Check file descriptors
ls -l /proc/$(pgrep myapp)/fd/

# 7. Restart with logging
sudo systemctl restart myapp
journalctl -u myapp -f
```

---

### Scenario 2: Find High CPU Process

```bash
# 1. Overall CPU usage
top

# 2. Sort by CPU
ps aux --sort=-%cpu | head -10

# 3. Monitor specific process
top -p $(pgrep suspicious-process)

# 4. Check process tree
pstree -p $(pgrep suspicious-process)

# 5. Check what it's doing
strace -p $(pgrep suspicious-process)

# 6. If legitimate, lower priority
sudo renice 10 $(pgrep suspicious-process)
```

---

### Scenario 3: Memory Leak Detection

```bash
# 1. Find memory-hungry processes
ps aux --sort=-%mem | head -10

# 2. Monitor over time
watch -n 5 'ps aux --sort=-%mem | head -10'

# 3. Check specific process
ps -p <pid> -o pid,vsz,rss,cmd

# 4. Detailed memory map
pmap <pid>
cat /proc/<pid>/smaps

# 5. Check for OOM events
dmesg | grep -i "out of memory"
journalctl | grep -i "oom"

# 6. Monitor with valgrind (if possible)
valgrind --leak-check=full ./myapp
```

---

### Scenario 4: System Performance Baseline

**Create performance snapshot:**
```bash
#!/bin/bash
# performance-snapshot.sh

echo "=== System Performance Snapshot ==="
echo "Date: $(date)"
echo ""

echo "=== CPU ==="
lscpu | grep -E '^CPU\(s\)|Model name|MHz'
echo "Load: $(uptime | awk '{print $(NF-2), $(NF-1), $NF}')"
echo ""

echo "=== Memory ==="
free -h
echo ""

echo "=== Disk ==="
df -h /
echo ""

echo "=== Top CPU Processes ==="
ps aux --sort=-%cpu | head -6
echo ""

echo "=== Top Memory Processes ==="
ps aux --sort=-%mem | head -6
echo ""

echo "=== Failed Services ==="
systemctl --failed
```

---

### Scenario 5: Auto-Restart Critical Services

**Service with auto-restart:**
```ini
[Service]
Restart=always
RestartSec=10
StartLimitInterval=200
StartLimitBurst=5

# If fails 5 times in 200 seconds, give up
```

**Monitor restarts:**
```bash
systemctl show myapp | grep Restart
journalctl -u myapp | grep -i restart
```

**Count restarts:**
```bash
journalctl -u myapp --since today | grep -c "Started"
```

---

## 🔐 Security & Best Practices

### 1. Run Services as Non-Root

```ini
[Service]
User=myapp
Group=myapp
```

### 2. Resource Limits

```ini
[Service]
LimitNOFILE=65536
LimitNPROC=512
MemoryLimit=2G
CPUQuota=200%
```

### 3. Security Hardening

```ini
[Service]
PrivateTmp=yes              # Private /tmp
NoNewPrivileges=true        # No SUID
ProtectSystem=strict        # Read-only system
ProtectHome=true            # No access to /home
ReadOnlyPaths=/var          # Specific paths read-only
InaccessiblePaths=/root     # Deny access
```

### 4. Logging Best Practices

```bash
# Centralize logs
StandardOutput=journal
StandardError=journal

# Forward to external logging
# Use filebeat/fluentd to send to:
# - ELK Stack
# - Splunk
# - Azure Monitor
# - CloudWatch
```

### 5. Monitoring

```bash
# Set up monitoring for:
- CPU usage (alert if >80% for 5 min)
- Memory usage (alert if >90%)
- Load average (alert if >cores*2)
- Service failures (alert immediately)
- Disk usage (alert if >85%)
```

---

## 📊 Performance Tuning

### CPU Tuning

**CPU governor:**
```bash
cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor
# powersave, performance, ondemand, etc.

echo performance | sudo tee /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor
```

**Disable CPU C-states (for low latency):**
```bash
# In GRUB: processor.max_cstate=1 intel_idle.max_cstate=0
```

---

### Memory Tuning

**Swappiness:**
```bash
# 0 = avoid swap
# 60 = default
# 100 = swap aggressively
sudo sysctl vm.swappiness=10
```

**Transparent Huge Pages:**
```bash
cat /sys/kernel/mm/transparent_hugepage/enabled
echo never | sudo tee /sys/kernel/mm/transparent_hugepage/enabled
```

---

### I/O Scheduler

**Check scheduler:**
```bash
cat /sys/block/sda/queue/scheduler
# [mq-deadline] kyber none
```

**Change scheduler:**
```bash
echo kyber | sudo tee /sys/block/sda/queue/scheduler
```

**Schedulers:**
- **mq-deadline** - Default, good general purpose
- **kyber** - Low latency
- **none** - For NVMe (direct dispatch)

---

## 🧠 Interview Questions & Answers

### Q1: "What is PID 1 and why is it important?"

**Answer:**

"PID 1 is the first process started by the kernel during boot, typically systemd on modern Linux systems. It's important because:

1. **Init system** - Manages system startup and service lifecycle
2. **Process reaper** - Adopts orphaned processes whose parents die
3. **Signal handling** - Different signal handling than other processes
4. **Cannot be killed** - System depends on it

If PID 1 dies, kernel panics and system crashes."

---

### Q2: "How do you troubleshoot high CPU usage?"

**Answer:**

"I would follow these steps:

1. **Identify process:** `top` or `ps aux --sort=-%cpu`
2. **Check load average:** Compare with CPU core count
3. **Examine process:** `ps -ef --forest` to see process tree
4. **Monitor over time:** `top -d 5` or `htop`
5. **Check if legitimate:** Expected behavior vs. runaway process
6. **Investigate cause:** 
   - Logs: `journalctl -u service`
   - System calls: `strace -p <pid>`
   - Open files: `lsof -p <pid>`
7. **Take action:**
   - Renice: `renice 10 <pid>` to lower priority
   - Restart service if stuck
   - Fix application if bug
   - Scale horizontally if load is legitimate"

---

### Q3: "What's the difference between SIGTERM and SIGKILL?"

**Answer:**

"SIGTERM (15):
- Graceful termination signal
- Process can catch and handle it
- Allows cleanup (close files, save state)
- Default kill signal
- Use: `kill <pid>`

SIGKILL (9):
- Force kill, cannot be caught or ignored
- Immediate termination
- No cleanup possible
- Last resort
- Use: `kill -9 <pid>`

Best practice: Try SIGTERM first, wait a few seconds, then SIGKILL if needed."

---

### Q4: "How do you create a systemd service?"

**Answer:**

"Steps to create a systemd service:

1. Create unit file: `/etc/systemd/system/myapp.service`

```ini
[Unit]
Description=My Application
After=network.target

[Service]
Type=simple
User=myapp
ExecStart=/usr/bin/python3 /opt/myapp/app.py
Restart=always

[Install]
WantedBy=multi-user.target
```

2. Reload systemd: `sudo systemctl daemon-reload`
3. Start service: `sudo systemctl start myapp`
4. Enable auto-start: `sudo systemctl enable myapp`
5. Check status: `sudo systemctl status myapp`
6. View logs: `journalctl -u myapp -f`"

---

### Q5: "How do you view logs for a specific service in systemd?"

**Answer:**

"Using journalctl:

```bash
# All logs for service
journalctl -u nginx

# Follow in real-time
journalctl -u nginx -f

# Last 100 lines
journalctl -u nginx -n 100

# Since 1 hour ago
journalctl -u nginx --since '1 hour ago'

# Errors only
journalctl -u nginx -p err

# Current boot only
journalctl -u nginx -b

# Export to file
journalctl -u nginx --since today > nginx.log
```

Advantages over traditional logs:
- Structured data (can filter by fields)
- Binary format (compressed, indexed)
- Integrated with systemd
- Automatic rotation"

---

## 🎯 Quick Reference Card

```
PROCESS MANAGEMENT
==================
ps aux              # All processes
pstree              # Process tree
top / htop          # Real-time monitor
kill <pid>          # SIGTERM
kill -9 <pid>       # SIGKILL
nice -n 10 cmd      # Start with low priority
renice 10 -p <pid>  # Change priority

CPU DIAGNOSTICS
===============
lscpu               # CPU info
nproc               # Core count
uptime              # Load average
top                 # Real-time monitor
mpstat -P ALL       # Per-CPU stats
ps aux --sort=-%cpu # Top CPU processes

MEMORY DIAGNOSTICS
==================
free -h             # Memory overview
vmstat 1            # Virtual memory stats
ps aux --sort=-%mem # Top memory processes
pmap <pid>          # Process memory map
cat /proc/meminfo   # Detailed memory
swapon --show       # Swap usage

SYSTEMD
=======
systemctl start/stop/restart <service>
systemctl status <service>
systemctl enable/disable <service>
systemctl list-units --type=service
systemctl daemon-reload         # Reload configs
systemctl --failed              # Failed services
systemd-analyze blame           # Boot time

JOURNALD
========
journalctl -u <service>         # Service logs
journalctl -f                   # Follow logs
journalctl -b                   # Current boot
journalctl -p err               # Errors only
journalctl --since "1 hour ago"
journalctl --disk-usage         # Log space
journalctl --vacuum-time=7d     # Clean old logs
```

---

## 📚 Additional Resources

### Man Pages
```bash
man ps
man top
man systemctl
man journalctl
man systemd.service
man systemd.unit
```

### Books
- "The Linux Programming Interface" by Michael Kerrisk
- "Systems Performance" by Brendan Gregg
- "Linux Performance Tuning" by various authors

### Online Resources
- [systemd documentation](https://www.freedesktop.org/wiki/Software/systemd/)
- [Brendan Gregg's Linux Performance page](http://www.brendangregg.com/linuxperf.html)
- [Red Hat systemd guide](https://access.redhat.com/documentation/en-us/red_hat_enterprise_linux/8/html/configuring_basic_system_settings/managing-services-with-systemd_configuring-basic-system-settings)

---

## Quick Revision for Interviews

**Process Hierarchy:**
- PID 1 = systemd (init system)
- Parent-child relationship
- View with: `pstree`, `ps -ef --forest`
- Process states: R, S, D, Z, T
- Kill signals: SIGTERM (15), SIGKILL (9)

**CPU Diagnostics:**
- `top`/`htop` for real-time monitoring
- Load average: 1min, 5min, 15min averages
- Load > cores = CPU bottleneck
- `ps aux --sort=-%cpu` for top consumers

**Memory Diagnostics:**
- `free -h` shows memory overview
- `available` more important than `free`
- `vmstat` for virtual memory stats
- High swap activity = memory pressure
- OOM killer terminates processes when out of memory

**systemd:**
- Service manager (PID 1)
- Unit types: .service, .timer, .target, .socket
- `systemctl` command for management
- Unit files in `/etc/systemd/system/`
- `Restart=always` for auto-restart
- `systemd-analyze` for boot performance

**journald:**
- Centralized binary logs
- `journalctl` to query logs
- Filter by: service (-u), time (--since), priority (-p), boot (-b)
- Persistent storage in `/var/log/journal/`
- Vacuum old logs: `--vacuum-time`, `--vacuum-size`

**Best Practices:**
- Run services as non-root
- Use systemd for process supervision
- Monitor CPU and memory
- Centralize logs
- Set resource limits
- Use auto-restart for critical services

---

**Last Updated:** February 2026  
**Difficulty:** Fundamentals to Advanced  
**Topics:** Linux, Processes, systemd, Performance, Monitoring, DevOps, SRE