# Linux Users and Groups

## Topic Level
**Beginner → Fundamentals → DevOps Context**

---

## Why Users and Groups Exist

Linux is a **multi-user system** designed from the ground up for concurrent access.

**Users & groups provide:**

- **Authentication** - Who are you?
- **Authorization** - What can you do?
- **Process ownership** - Who ran this?
- **File permissions** - Who can access what?
- **Isolation** - Keep users separated
- **Auditing** - Track who did what

**Used heavily in:**
- Servers (multiple admins)
- Containers (non-root execution)
- CI/CD agents (dedicated service accounts)
- Multi-tenant environments

---

## Types of Users

### 1. Root User (Superuser)

**UID:** `0` (always)  
**Username:** `root`  
**Home:** `/root`  
**Privileges:** Unrestricted access to everything

**Characteristics:**
```bash
# Root can do anything:
- Read/write/execute any file
- Kill any process
- Modify system configuration
- Install/remove software
- Change any user's password
```

**Security Note:** ⚠️ Never run services as root!

**Check if you're root:**
```bash
whoami          # root
id -u           # 0
echo $UID       # 0
```

---

### 2. System Users (Service Accounts)

**Purpose:** Run system services and daemons

**UID Range:** 
- Traditional: 1-999
- Modern systemd: 1-999 (static), 1000+ (dynamic)

**Common System Users:**
```bash
nobody      # UID 65534 (unprivileged operations)
daemon      # UID 1 or 2 (background services)
bin         # UID 1 or 2 (binaries owner)
sys         # System processes
sync        # Sync command
mail        # Mail server
www-data    # Apache/Nginx web server
mysql       # MySQL database
postgres    # PostgreSQL database
redis       # Redis server
nginx       # Nginx web server
docker      # Docker daemon
sshd        # SSH daemon
```

**Characteristics:**
```bash
# Typical system user:
- No interactive login shell (/usr/sbin/nologin or /bin/false)
- No password (cannot login)
- No home directory (or /nonexistent)
- Created automatically by package installation
- Used solely for process ownership
```

**View system users:**
```bash
awk -F: '$3 < 1000 {print $1, $3}' /etc/passwd
```

---

### 3. Regular Users (Human Users)

**UID Range:** 
- Ubuntu/Debian: 1000+
- RHEL/CentOS: 1000+ (modern), 500+ (older)

**Characteristics:**
```bash
# Regular user:
- Interactive login shell (/bin/bash, /bin/zsh)
- Password authentication
- Home directory (/home/username)
- Can use sudo (if authorized)
- Personal environment
```

**First user:** Often UID 1000

**Examples:**
```bash
ketan       # UID 1000
alice       # UID 1001
bob         # UID 1002
```

---

## User Identification

Each user has multiple identifiers:

| Field | Meaning | Example | Source |
|-------|---------|---------|--------|
| **Username** | Login name | ketan | /etc/passwd |
| **UID** | User ID (numeric) | 1000 | /etc/passwd |
| **GID** | Primary group ID | 1000 | /etc/passwd |
| **GECOS** | Full name/comment | Ketan pardhi | /etc/passwd |
| **Home** | Home directory | /home/ketan | /etc/passwd |
| **Shell** | Default shell | /bin/bash | /etc/passwd |

---

### View Current User Information

**Who am I?**
```bash
whoami
# Output: ketan
```

**Detailed user info:**
```bash
id
# Output: uid=1000(ketan) gid=1000(ketan) groups=1000(ketan),27(sudo),999(docker)
```

**Specific user info:**
```bash
id ketan
id -u ketan         # UID only
id -g ketan         # Primary GID only
id -G ketan         # All GIDs
id -un ketan        # Username
id -gn ketan        # Primary group name
```

**Current logged-in users:**
```bash
who                 # Currently logged in
w                   # Who with activity
users               # Simple list
last                # Login history
```

---

## User Information Files

### /etc/passwd

**Purpose:** Stores user account information

**Format:** 7 colon-separated fields

**Example entry:**
```
ketan:x:1000:1000:Ketan pardhi,,,:/home/ketan:/bin/bash
```

**Field breakdown:**
```
1. Username:     ketan
2. Password:     x (placeholder, actual password in /etc/shadow)
3. UID:          1000
4. GID:          1000 (primary group)
5. GECOS:        Ketan pardhi,,, (full name, room, phone, etc.)
6. Home:         /home/ketan
7. Shell:        /bin/bash
```

**View file:**
```bash
cat /etc/passwd
grep ketan /etc/passwd
awk -F: '{print $1, $3, $6}' /etc/passwd    # username, UID, home
```

**Get specific field:**
```bash
awk -F: '/^ketan/ {print $6}' /etc/passwd   # Home directory
getent passwd ketan                          # Get entry (works with LDAP/NIS)
```

---

### /etc/shadow

**Purpose:** Stores encrypted passwords and password policies

**Permissions:** `rw-------` (readable only by root)

**Format:** 9 colon-separated fields

**Example entry:**
```
ketan:$6$rounds=5000$...:19000:0:99999:7:::
```

**Field breakdown:**
```
1. Username:              ketan
2. Encrypted password:    $6$... (SHA-512)
3. Last password change:  19000 (days since epoch)
4. Min days before change: 0
5. Max days before change: 99999
6. Warn days:             7
7. Inactive days:         (empty)
8. Expiration date:       (empty)
9. Reserved:              (empty)
```

**Password field prefixes:**
```
!       Locked account
*       No password set (system account)
!!      Never had password set
$1$     MD5 (old, insecure)
$5$     SHA-256
$6$     SHA-512 (recommended)
```

**View (requires root):**
```bash
sudo cat /etc/shadow
sudo grep ketan /etc/shadow
```

**Check password status:**
```bash
sudo passwd -S ketan
# Output: ketan P 02/23/2026 0 99999 7 -1
#         user  P(set)/L(locked) last-change min max warn inactive
```

---

### /etc/group

**Purpose:** Stores group information

**Format:** 4 colon-separated fields

**Example entry:**
```
docker:x:999:ketan,alice
```

**Field breakdown:**
```
1. Group name:    docker
2. Password:      x (rarely used, * if none)
3. GID:           999
4. Members:       ketan,alice (comma-separated)
```

**View file:**
```bash
cat /etc/group
grep docker /etc/group
getent group docker
```

**Find user's groups:**
```bash
groups ketan
id -Gn ketan
```

---

### /etc/gshadow

**Purpose:** Stores encrypted group passwords (rarely used)

**Permissions:** `rw-------`

**Format:**
```
docker:!::ketan,alice
```

---

## Creating and Managing Users

### Add User

**Basic user creation:**
```bash
sudo useradd ketan
```

**With options (recommended):**
```bash
sudo useradd -m -s /bin/bash -c "Ketan pardhi" ketan
```

**Options explained:**
```
-m, --create-home       Create home directory
-s, --shell SHELL       Login shell
-c, --comment COMMENT   GECOS field (full name)
-d, --home HOME_DIR     Custom home directory
-g, --gid GROUP         Primary group
-G, --groups GROUPS     Supplementary groups (comma-separated)
-u, --uid UID           Specific UID
-e, --expiredate DATE   Account expiration
-k, --skel SKEL_DIR     Skeleton directory (default /etc/skel)
```

**Complete example:**
```bash
sudo useradd -m \
  -s /bin/bash \
  -c "Ketan pardhi" \
  -G sudo,docker \
  ketan
```

---

### Set Password

**Interactive:**
```bash
sudo passwd ketan
# Enter password twice
```

**Non-interactive (scripting):**
```bash
echo "ketan:MyPassword123" | sudo chpasswd
```

**Generate random password:**
```bash
openssl rand -base64 12
pwgen 16 1
```

**Force password change on next login:**
```bash
sudo passwd -e ketan
sudo chage -d 0 ketan
```

---

### Modify User

**Change shell:**
```bash
sudo usermod -s /bin/zsh ketan
```

**Change home directory:**
```bash
sudo usermod -d /home/newdir -m ketan
# -m moves contents
```

**Add to supplementary groups:**
```bash
sudo usermod -aG docker,sudo ketan
# -a = append (without -a, replaces all groups)
```

**Change primary group:**
```bash
sudo usermod -g developers ketan
```

**Lock account:**
```bash
sudo usermod -L ketan       # Lock
sudo passwd -l ketan        # Alternative
```

**Unlock account:**
```bash
sudo usermod -U ketan       # Unlock
sudo passwd -u ketan        # Alternative
```

**Change UID:**
```bash
sudo usermod -u 2000 ketan
# Also update file ownership:
sudo find / -user 1000 -exec chown 2000 {} \;
```

---

### Delete User

**Remove user only:**
```bash
sudo userdel ketan
# Keeps home directory and files
```

**Remove user and home:**
```bash
sudo userdel -r ketan
# Removes home directory and mail spool
```

**Force remove (even if logged in):**
```bash
sudo userdel -rf ketan
```

**Best practice - check first:**
```bash
# 1. Check if user is logged in
who | grep ketan
ps -u ketan

# 2. Kill user processes
sudo pkill -u ketan

# 3. Archive home directory
sudo tar czf /backup/ketan-$(date +%F).tar.gz /home/ketan

# 4. Delete user
sudo userdel -r ketan
```

---

## Groups

Groups simplify permission management by organizing users.

**Why groups?**
- Share access to files/directories
- Manage permissions for multiple users
- Role-based access control
- Simplify administration

**One user can belong to:**
- **1 primary group** (used for new files)
- **Multiple supplementary groups** (additional permissions)

---

### Create Group

**Basic:**
```bash
sudo groupadd devops
```

**With specific GID:**
```bash
sudo groupadd -g 5000 devops
```

**System group:**
```bash
sudo groupadd -r sysgroup
# Creates with GID < 1000
```

---

### Add User to Group

**Add to supplementary groups:**
```bash
sudo usermod -aG devops ketan
# -a = append (IMPORTANT!)
# Without -a, removes from all other groups
```

**Add multiple users to group:**
```bash
sudo gpasswd -M ketan,alice,bob devops
# -M sets complete member list (replaces existing)
```

**Alternative using gpasswd:**
```bash
sudo gpasswd -a ketan devops
```

---

### Remove User from Group

**Using gpasswd:**
```bash
sudo gpasswd -d ketan devops
```

**Edit group file:**
```bash
sudo vigr
# Manually edit /etc/group
```

---

### Delete Group

**Remove group:**
```bash
sudo groupdel devops
```

**Cannot delete if it's primary group:**
```bash
# Check users with this primary group:
awk -F: '$4 == 1000 {print $1}' /etc/passwd
```

---

### View Groups

**User's groups:**
```bash
groups ketan
id ketan
id -Gn ketan            # Group names only
```

**Group members:**
```bash
getent group docker
grep docker /etc/group
```

**All groups:**
```bash
cat /etc/group
getent group
```

**Current user's groups:**
```bash
groups
id -Gn
```

---

## File Ownership and Permissions

Every file/directory has:
- **Owner** (user)
- **Group** (group)
- **Permissions** (rwx for user, group, others)

### Check Ownership

```bash
ls -l file.txt
# -rw-r--r-- 1 ketan devops 1024 Feb 23 10:00 file.txt
#            │ │     │
#            │ │     └── Group owner
#            │ └────────── User owner
#            └──────────── Link count
```

**Detailed info:**
```bash
stat file.txt
```

---

### Change Ownership

**Change user owner:**
```bash
sudo chown ketan file.txt
```

**Change group owner:**
```bash
sudo chown :devops file.txt
sudo chgrp devops file.txt      # Alternative
```

**Change both:**
```bash
sudo chown ketan:devops file.txt
```

**Recursive (directories):**
```bash
sudo chown -R ketan:devops /var/www/myapp
```

**Reference another file:**
```bash
sudo chown --reference=reference.txt file.txt
```

**Change only if currently owned by specific user:**
```bash
sudo chown --from=olduser:oldgroup newuser:newgroup file.txt
```

---

### Permissions Recap

**Permission Types:**
```
r = read    (4)
w = write   (2)
x = execute (1)
```

**Permission Groups:**
```
user → group → others
rwx    r-x     r--
```

**Numeric representation:**
```bash
chmod 755 file.txt
# 7 (rwx) = user
# 5 (r-x) = group
# 5 (r-x) = others
```

**Common patterns:**
```bash
chmod 644 file.txt      # rw-r--r--  (files)
chmod 755 script.sh     # rwxr-xr-x  (scripts)
chmod 600 key.pem       # rw-------  (private keys)
chmod 700 ~/.ssh        # rwx------  (ssh directory)
chmod 750 /var/www      # rwxr-x---  (web directory)
```

**Symbolic mode:**
```bash
chmod u+x file.txt      # Add execute for user
chmod g-w file.txt      # Remove write for group
chmod o=r file.txt      # Set others to read-only
chmod a+r file.txt      # Add read for all
```

---

## Special Permissions

### SUID (Set User ID)

**Purpose:** Execute file with owner's permissions

```bash
chmod u+s /usr/bin/passwd
# -rwsr-xr-x
```

**Example:** `passwd` command runs as root even when regular user executes it

**Find SUID files:**
```bash
find / -perm -4000 -type f 2>/dev/null
```

---

### SGID (Set Group ID)

**On files:** Execute with group's permissions
**On directories:** New files inherit directory's group

```bash
chmod g+s /shared/project
# drwxrws---
```

**Use case:** Shared project directories

---

### Sticky Bit

**Purpose:** Only owner can delete files (even if directory is writable)

```bash
chmod +t /tmp
# drwxrwxrwt
```

**Example:** `/tmp` directory - anyone can create, only owner can delete

**Numeric:**
```bash
chmod 1755 /shared      # Sticky bit
chmod 2755 /shared      # SGID
chmod 4755 /shared      # SUID
```

---

## Sudo Access

**Sudo** (superuser do) allows authorized users to run commands as root.

### Grant Sudo Access

**Add to sudo group (Ubuntu/Debian):**
```bash
sudo usermod -aG sudo ketan
```

**Add to wheel group (RHEL/CentOS):**
```bash
sudo usermod -aG wheel ketan
```

**Direct sudoers entry:**
```bash
sudo visudo
# Add:
ketan ALL=(ALL:ALL) ALL
```

---

### Sudoers File Format

**Location:** `/etc/sudoers`

**Never edit directly:** Always use `sudo visudo`

**Format:**
```
user    host=(runas_user:runas_group) commands
```

**Examples:**

**Full sudo access:**
```
ketan ALL=(ALL:ALL) ALL
```

**Specific commands:**
```
ketan ALL=(ALL) /usr/bin/systemctl, /usr/bin/docker
```

**No password:**
```
ketan ALL=(ALL) NOPASSWD: ALL
```

**Specific commands without password:**
```
ketan ALL=(ALL) NOPASSWD: /usr/bin/systemctl restart nginx
```

**Group sudo:**
```
%sudo ALL=(ALL:ALL) ALL
%devops ALL=(ALL) NOPASSWD: /usr/bin/docker
```

---

### Sudoers Drop-in Files

**Better practice:** Use `/etc/sudoers.d/`

```bash
sudo visudo -f /etc/sudoers.d/devops
```

**Content:**
```
# DevOps team sudo access
%devops ALL=(ALL) NOPASSWD: /usr/bin/docker, /usr/bin/systemctl
```

**Permissions must be 0440:**
```bash
sudo chmod 0440 /etc/sudoers.d/devops
```

---

### Sudo Command Examples

**Run as root:**
```bash
sudo apt update
```

**Run as different user:**
```bash
sudo -u www-data ls /var/www
```

**Run as different group:**
```bash
sudo -g developers touch /shared/file.txt
```

**Preserve environment:**
```bash
sudo -E script.sh
```

**Login shell:**
```bash
sudo -i             # Root shell with root's environment
sudo -s             # Root shell with user's environment
```

**List sudo privileges:**
```bash
sudo -l
```

---

## System Users vs Service Accounts

**Best practice:** Run services as dedicated non-root users

### Why Non-Root?

**Security:**
- Limit damage from compromise
- Principle of least privilege
- Easier auditing

**Examples:**

**Nginx:**
```bash
# User: www-data (Debian) or nginx (RHEL)
ps aux | grep nginx
# www-data 1234 ... nginx: worker process
```

**MySQL:**
```bash
# User: mysql
ps aux | grep mysql
# mysql 5678 ... /usr/sbin/mysqld
```

**Docker:**
```bash
# User: root (daemon), containers can run as different users
docker run --user 1000:1000 ubuntu
```

---

### Creating Service Accounts

**Create system user for service:**
```bash
sudo useradd -r -s /usr/sbin/nologin -d /var/lib/myapp myapp
```

**Breakdown:**
```
-r              System account (UID < 1000)
-s /usr/sbin/nologin    No shell (cannot login)
-d /var/lib/myapp       Home directory for app data
myapp           Username
```

**Set up directories:**
```bash
sudo mkdir -p /var/lib/myapp
sudo mkdir -p /var/log/myapp
sudo chown -R myapp:myapp /var/lib/myapp
sudo chown -R myapp:myapp /var/log/myapp
```

**Systemd service:**
```ini
[Service]
User=myapp
Group=myapp
ExecStart=/opt/myapp/bin/start
```

---

## DevOps Use Cases

### Docker Group Access

**Problem:** Docker requires root or docker group

**Solution:** Add user to docker group

```bash
sudo usermod -aG docker ketan
```

**Apply immediately:**
```bash
newgrp docker
# or logout and login
```

**Verify:**
```bash
docker ps
# Should work without sudo
```

**Security note:** Docker group = root equivalent!

---

### CI/CD Agents

**Create dedicated user:**

```bash
# Jenkins
sudo useradd -r -m -s /bin/bash jenkins
sudo usermod -aG docker jenkins

# GitLab Runner
sudo useradd -r -m -s /bin/bash gitlab-runner
sudo usermod -aG docker gitlab-runner

# Azure DevOps
sudo useradd -r -m -s /bin/bash azureagent
```

**Benefits:**
- Isolation (separate user per service)
- Auditability (who did what)
- Security (least privilege)
- Resource limits (cgroups)

---

### Web Server File Permissions

**Setup:**

```bash
# Create shared group
sudo groupadd www-shared

# Add web server user
sudo usermod -aG www-shared www-data

# Add developer
sudo usermod -aG www-shared ketan

# Set directory ownership
sudo chown -R www-data:www-shared /var/www/myapp

# Set permissions
sudo chmod -R 775 /var/www/myapp

# Set SGID
sudo chmod g+s /var/www/myapp
```

**Result:**
- www-data can read/write
- Developers in www-shared can read/write
- New files inherit www-shared group
- Others have no access

---

### Kubernetes Pod Security

**Run container as non-root:**

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: myapp
spec:
  securityContext:
    runAsUser: 1000
    runAsGroup: 3000
    fsGroup: 2000
  containers:
  - name: myapp
    image: myapp:latest
    securityContext:
      allowPrivilegeEscalation: false
      runAsNonRoot: true
```

---

## Security Best Practices

### 1. Disable Root SSH Login

**Edit SSH config:**
```bash
sudo nano /etc/ssh/sshd_config
```

**Set:**
```
PermitRootLogin no
```

**Restart SSH:**
```bash
sudo systemctl restart sshd
```

---

### 2. Use Sudo Instead of Root

**Bad:**
```bash
su -            # Switch to root
# Do everything as root
```

**Good:**
```bash
sudo command    # Run single command as root
```

---

### 3. Principle of Least Privilege

**Only grant necessary permissions:**

```bash
# Bad: Full sudo
ketan ALL=(ALL:ALL) ALL

# Good: Specific commands
ketan ALL=(ALL) NOPASSWD: /usr/bin/systemctl restart nginx
```

---

### 4. Use Service Accounts

**Don't run services as root:**

```bash
# Bad
ExecStart=/usr/bin/myapp

# Good
[Service]
User=myapp
Group=myapp
ExecStart=/usr/bin/myapp
```

---

### 5. Regular Audits

**List all users:**
```bash
awk -F: '{print $1, $3, $6}' /etc/passwd
```

**Find users with UID 0 (should only be root):**
```bash
awk -F: '$3 == 0 {print $1}' /etc/passwd
```

**Check sudo access:**
```bash
sudo cat /etc/sudoers
sudo ls /etc/sudoers.d/
```

**List users in sudo group:**
```bash
getent group sudo
getent group wheel    # RHEL/CentOS
```

**Find SUID files (potential security risk):**
```bash
find / -perm -4000 -type f 2>/dev/null
```

---

### 6. Password Policies

**Set password expiration:**
```bash
sudo chage -M 90 ketan          # Max 90 days
sudo chage -m 7 ketan           # Min 7 days
sudo chage -W 14 ketan          # Warn 14 days before
```

**View policy:**
```bash
sudo chage -l ketan
```

**System-wide policy:**
```bash
sudo nano /etc/login.defs
```

**Set:**
```
PASS_MAX_DAYS   90
PASS_MIN_DAYS   7
PASS_WARN_AGE   14
```

---

### 7. Lock Inactive Accounts

**List last login:**
```bash
lastlog
```

**Lock account:**
```bash
sudo usermod -L username
sudo passwd -l username
```

**Expire account:**
```bash
sudo usermod -e 2026-12-31 username
```

---

## Common Interview Questions

### Q1: "What's the difference between /etc/passwd and /etc/shadow?"

**Answer:**

**/etc/passwd:**
- World-readable (644)
- Contains user account info
- Password field shows 'x' (placeholder)
- 7 fields: username, x, UID, GID, GECOS, home, shell

**/etc/shadow:**
- Readable only by root (600)
- Contains encrypted passwords
- Password aging information
- 9 fields including encrypted password and policy

**Why separated?**
- Security: Prevents password hash exposure
- /etc/passwd needs to be readable for basic user info
- Passwords need strict protection

---

### Q2: "How do you allow a user to run Docker without sudo?"

**Answer:**

```bash
# 1. Add user to docker group
sudo usermod -aG docker username

# 2. Apply changes
newgrp docker
# or logout/login

# 3. Verify
docker ps

# Security note:
# Docker group = root equivalent
# Only add trusted users
```

---

### Q3: "What's the difference between primary and supplementary groups?"

**Answer:**

**Primary Group:**
- Specified in /etc/passwd (4th field)
- Only one per user
- Default group for new files
- Changed with: `usermod -g`

**Supplementary Groups:**
- Listed in /etc/group
- Multiple allowed
- Additional permissions
- Changed with: `usermod -aG` (append)

**Example:**
```bash
id ketan
# uid=1000(ketan) gid=1000(ketan) groups=1000(ketan),27(sudo),999(docker)
#                 └── primary      └── supplementary groups
```

---

### Q4: "How do you create a system user for a service?"

**Answer:**

```bash
# Create system user
sudo useradd -r -s /usr/sbin/nologin -d /var/lib/myapp myapp

# Explanation:
# -r                    System account (UID < 1000)
# -s /usr/sbin/nologin  No shell (cannot login)
# -d /var/lib/myapp     Home/data directory
# myapp                 Username

# Set up directories
sudo mkdir -p /var/lib/myapp /var/log/myapp
sudo chown -R myapp:myapp /var/lib/myapp /var/log/myapp

# Use in systemd
[Service]
User=myapp
Group=myapp
```

---

### Q5: "How do you give a user sudo access for specific commands only?"

**Answer:**

```bash
# Use visudo to edit safely
sudo visudo -f /etc/sudoers.d/username

# Add entry:
username ALL=(ALL) NOPASSWD: /usr/bin/systemctl restart nginx, /usr/bin/systemctl status nginx

# Explanation:
# username      User
# ALL           All hosts
# (ALL)         Can run as any user
# NOPASSWD:     No password required
# commands      Specific commands only

# Set permissions
sudo chmod 0440 /etc/sudoers.d/username
```

---

## Troubleshooting Common Issues

### Issue 1: "Permission denied" after adding to group

**Problem:** Changes not applied

**Solution:**
```bash
# Option 1: Apply immediately
newgrp docker

# Option 2: Logout and login
exit

# Option 3: Restart session (SSH)
ssh user@host
```

**Verify:**
```bash
groups          # Should show new group
id              # Detailed info
```

---

### Issue 2: User can't login

**Check:**
```bash
# 1. Verify user exists
grep username /etc/passwd

# 2. Check if locked
sudo passwd -S username
# L = locked, P = password set

# 3. Check shell
grep username /etc/passwd | awk -F: '{print $7}'
# /usr/sbin/nologin = cannot login

# 4. Check password expiry
sudo chage -l username
```

**Fix:**
```bash
# Unlock
sudo passwd -u username

# Set valid shell
sudo usermod -s /bin/bash username

# Reset password
sudo passwd username
```

---

### Issue 3: Sudo not working

**Check:**
```bash
# 1. Verify sudo group membership
groups username
id username

# 2. Check sudoers
sudo visudo -c         # Check syntax
sudo cat /etc/sudoers
sudo ls /etc/sudoers.d/

# 3. Check permissions
ls -l /etc/sudoers     # Should be 0440
ls -l /etc/sudoers.d/  # Files should be 0440
```

**Fix:**
```bash
# Add to sudo group
sudo usermod -aG sudo username

# Fix sudoers permissions
sudo chmod 0440 /etc/sudoers
sudo chmod 0440 /etc/sudoers.d/*
```

---

## Quick Reference Commands

```bash
# User Management
useradd -m -s /bin/bash username        # Create user with home
passwd username                          # Set password
usermod -aG group username              # Add to group
userdel -r username                     # Delete user + home
chage -l username                       # Password aging info

# Group Management
groupadd groupname                      # Create group
gpasswd -a username group               # Add user to group
gpasswd -d username group               # Remove from group
groupdel groupname                      # Delete group

# Information
whoami                                  # Current user
id                                      # Current user details
id username                             # Specific user details
groups username                         # User's groups
getent passwd username                  # User entry
getent group groupname                  # Group entry

# Ownership
chown user:group file                   # Change owner + group
chown -R user:group directory           # Recursive
chgrp group file                        # Change group only

# Sudo
sudo command                            # Run as root
sudo -u user command                    # Run as user
sudo -i                                 # Root shell
sudo -l                                 # List privileges
visudo                                  # Edit sudoers safely

# Security
passwd -l username                      # Lock account
passwd -u username                      # Unlock account
passwd -S username                      # Password status
chage -l username                       # Aging info
last                                    # Login history
```

---

## Interview Quick Revision

### Core Concepts
* **Root UID = 0** (always, unrestricted access)
* **System users:** UID < 1000 (services, no login)
* **Regular users:** UID ≥ 1000 (humans, interactive)
* **Files:** `/etc/passwd` (user info), `/etc/shadow` (passwords), `/etc/group` (groups)

### User Management
* `useradd -m` creates with home
* `usermod -aG` adds to group (append!)
* `userdel -r` removes with home
* `passwd` sets password

### Group Management
* `groupadd` creates group
* `gpasswd -a` adds user
* `gpasswd -d` removes user
* One primary group, multiple supplementary

### Ownership
* `chown user:group file` changes owner/group
* Every file has user owner and group owner
* Permissions: rwx for user, group, others

### Sudo
* `/etc/sudoers` controls sudo access
* Edit with `visudo` (safe)
* `usermod -aG sudo user` grants access
* Docker group = root equivalent (security risk)

### Security Best Practices
* Disable root SSH
* Use sudo, not root
* Run services as non-root users
* Principle of least privilege
* Regular audits of /etc/passwd and sudoers

### DevOps Context
* Docker: Add user to docker group
* CI/CD: Create dedicated service accounts
* Web servers: Use www-data or nginx user
* Containers: Run as non-root (UID 1000)

---

## Additional Reading

### Man Pages
```bash
man useradd
man usermod
man passwd
man sudo
man sudoers
man chown
```

### Important Files
```bash
/etc/passwd         # User accounts
/etc/shadow         # Passwords
/etc/group          # Groups
/etc/sudoers        # Sudo config
/etc/login.defs     # Login defaults
/etc/skel/          # New user template
```

### Online Resources
- [Linux Users and Groups (Red Hat)](https://access.redhat.com/documentation/en-us/red_hat_enterprise_linux/8/html/configuring_basic_system_settings/managing-users-and-groups_configuring-basic-system-settings)
- [Ubuntu Server Guide - User Management](https://ubuntu.com/server/docs/security-users)
- [Sudo Manual](https://www.sudo.ws/docs/man/sudoers.man/)

---

**Last Updated:** February 2026  
**Difficulty:** Beginner to Intermediate  
**Topics:** Linux, Users, Groups, Permissions, Security, DevOps