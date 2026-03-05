# SSH (Secure Shell)

## Topic Level
**Fundamentals → Advanced (DevOps, Cloud, Security)**

---

## What is SSH?

SSH (Secure Shell) is a **cryptographic network protocol** for secure remote access and command execution over an unsecured network.

**Primary uses:**
- Remote login to systems
- Execute commands remotely
- Transfer files securely
- Create secure tunnels
- Port forwarding
- X11 forwarding (GUI apps)

**Default port:** `22/TCP`

**Protocol:** TCP-based, application layer (Layer 7)

---

## SSH Architecture

```mermaid
flowchart LR
    A[SSH Client] -->|Encrypted Channel| B[SSH Server - sshd]
    B --> C[Shell / Command Execution]
    B --> D[SFTP Server]
    B --> E[Port Forwarding]
```

**Components:**
- **SSH Client:** Initiates connection (ssh, scp, sftp)
- **SSH Server (sshd):** Accepts connections
- **Key Exchange:** Establishes encrypted channel
- **Authentication:** Verifies identity
- **Session:** Encrypted communication

---

## SSH Encryption

### Three Layers of Encryption

**1. Asymmetric Encryption (Key Exchange)**
- Used during initial handshake
- Establishes shared secret
- Algorithms: RSA, DSA, ECDSA, Ed25519

**2. Symmetric Encryption (Session)**
- Encrypts actual data transfer
- Much faster than asymmetric
- Algorithms: AES, ChaCha20

**3. Hashing (Integrity)**
- Verifies data integrity
- Prevents tampering
- Algorithms: SHA-256, HMAC

---

## SSH Connection Process

```
1. TCP Handshake (port 22)
2. Protocol Version Exchange
3. Key Exchange (establish shared secret)
4. Server Authentication (host key verification)
5. User Authentication (password/key)
6. Session Establishment
7. Encrypted Communication
```

---

## Basic SSH Commands

### Connect to Remote Host

**Basic syntax:**
```bash
ssh user@hostname
ssh user@ip-address
```

**Examples:**
```bash
ssh azureuser@20.51.10.5
ssh ketan@server.example.com
ssh -p 2222 user@host           # Custom port
ssh user@host command           # Execute single command
ssh user@host "ls -la && pwd"   # Multiple commands
```

**Without username (uses current user):**
```bash
ssh hostname
```

---

### First-Time Connection

**Host Key Verification:**
```
The authenticity of host '20.51.10.5 (20.51.10.5)' can't be established.
ED25519 key fingerprint is SHA256:abc123def456...
Are you sure you want to continue connecting (yes/no/[fingerprint])?
```

**What happens:**
1. Server sends its public host key
2. Client verifies fingerprint (manual check)
3. Accepted key stored in `~/.ssh/known_hosts`
4. Future connections verify against stored key

**Known hosts file:**
```bash
cat ~/.ssh/known_hosts
```

**Remove host key (if changed):**
```bash
ssh-keygen -R hostname
ssh-keygen -R 20.51.10.5
```

---

### SSH with Verbose Output

**Debug connection issues:**
```bash
ssh -v user@host           # Verbose
ssh -vv user@host          # More verbose
ssh -vvv user@host         # Very verbose (maximum debug)
```

**Use cases:**
- Connection troubleshooting
- Authentication debugging
- Key exchange verification

---

## SSH Authentication Methods

### 1. Password Authentication

**How it works:**
```bash
ssh user@host
# Prompts for password
```

**Pros:**
✅ Simple to set up
✅ No key management

**Cons:**
❌ Less secure
❌ Vulnerable to brute force
❌ No automation (interactive)

**Not recommended for:**
- Production servers
- Automated deployments
- CI/CD pipelines

---

### 2. Key-Based Authentication (Recommended)

**How it works:**
- Public key on server (`~/.ssh/authorized_keys`)
- Private key on client (`~/.ssh/id_rsa`)
- Client proves possession of private key
- No password transmitted

---

### Generate SSH Key Pair

**RSA (legacy, still common):**
```bash
ssh-keygen -t rsa -b 4096 -C "your_email@example.com"
```

**Ed25519 (modern, recommended):**
```bash
ssh-keygen -t ed25519 -C "your_email@example.com"
```

**ECDSA (good alternative):**
```bash
ssh-keygen -t ecdsa -b 521 -C "your_email@example.com"
```

**Options explained:**
```
-t TYPE         Key type (rsa, ed25519, ecdsa)
-b BITS         Key size (4096 for RSA, 256/384/521 for ECDSA)
-C COMMENT      Comment (usually email)
-f FILE         Output file
-N PASSPHRASE   Passphrase (empty for no passphrase)
```

**Interactive prompts:**
```
Enter file in which to save the key (/home/user/.ssh/id_ed25519): [Enter]
Enter passphrase (empty for no passphrase): [Enter or type passphrase]
Enter same passphrase again: [Confirm]
```

**Files created:**
```
~/.ssh/id_ed25519       Private key (keep secret!)
~/.ssh/id_ed25519.pub   Public key (share freely)
```

**Generate without prompts:**
```bash
ssh-keygen -t ed25519 -f ~/.ssh/mykey -N "" -C "mykey"
# -N "" = no passphrase
```

---

### Key Algorithm Comparison

| Algorithm | Key Size | Speed | Security | Recommended |
|-----------|----------|-------|----------|-------------|
| **Ed25519** | 256 bits | Very Fast | Very High | ✅ Yes (modern) |
| **ECDSA** | 256-521 bits | Fast | High | ✅ Yes |
| **RSA** | 2048-4096 bits | Slower | High | ⚠️ OK (4096 bits) |
| **DSA** | 1024 bits | Slow | Weak | ❌ No (deprecated) |

**Recommendation:** Use **Ed25519** for new keys

---

### Copy Public Key to Server

**Automated (recommended):**
```bash
ssh-copy-id user@host
ssh-copy-id -i ~/.ssh/id_ed25519.pub user@host
```

**Manual method:**
```bash
# On local machine
cat ~/.ssh/id_ed25519.pub

# Copy output, then on remote server
mkdir -p ~/.ssh
chmod 700 ~/.ssh
echo "ssh-ed25519 AAAAC3...your_key...user@host" >> ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
```

**One-liner (manual copy):**
```bash
cat ~/.ssh/id_ed25519.pub | ssh user@host "mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys"
```

---

### Login Using Key

**Default key:**
```bash
ssh user@host
# Uses ~/.ssh/id_rsa or ~/.ssh/id_ed25519 automatically
```

**Specific key:**
```bash
ssh -i ~/.ssh/custom_key user@host
```

**Verify which key is used:**
```bash
ssh -v user@host 2>&1 | grep "Offering public key"
```

---

### Key Permissions (Critical!)

**Required permissions:**
```bash
chmod 700 ~/.ssh
chmod 600 ~/.ssh/id_ed25519
chmod 644 ~/.ssh/id_ed25519.pub
chmod 600 ~/.ssh/authorized_keys
chmod 600 ~/.ssh/config
```

**Check permissions:**
```bash
ls -la ~/.ssh/
```

**Common error:** "Permissions 0644 for '/home/user/.ssh/id_rsa' are too open."

**Fix:**
```bash
chmod 600 ~/.ssh/id_*
```

---

## SSH Config File

**Location:** `~/.ssh/config`

**Syntax:**
```ini
Host nickname
    HostName hostname-or-ip
    User username
    Port port-number
    IdentityFile ~/.ssh/key-file
    ForwardAgent yes
    ServerAliveInterval 60
```

---

### Complete SSH Config Examples

**Basic host:**
```ini
Host prod
    HostName 20.51.10.5
    User azureuser
    IdentityFile ~/.ssh/id_ed25519
    Port 22
```

**Connect using:** `ssh prod`

---

**Multiple hosts with pattern:**
```ini
Host dev
    HostName dev.example.com
    User ketan

Host staging
    HostName staging.example.com
    User ketan

Host prod
    HostName prod.example.com
    User ubuntu

Host *
    User root
    IdentityFile ~/.ssh/id_ed25519
    ServerAliveInterval 60
    ServerAliveCountMax 3
    Compression yes
```

---

**Bastion/Jump host:**
```ini
Host bastion
    HostName bastion.example.com
    User bastionuser
    IdentityFile ~/.ssh/bastion_key

Host internal-*
    User appuser
    IdentityFile ~/.ssh/app_key
    ProxyJump bastion
    
Host internal-db
    HostName 10.0.1.5
    
Host internal-web
    HostName 10.0.1.10
```

**Connect using:** `ssh internal-db` (automatically goes through bastion)

---

**GitHub example:**
```ini
Host github.com
    HostName github.com
    User git
    IdentityFile ~/.ssh/github_key
    IdentitiesOnly yes
```

---

### Common SSH Config Options

| Option | Purpose | Example |
|--------|---------|---------|
| **HostName** | Actual hostname/IP | HostName 20.51.10.5 |
| **User** | Username | User azureuser |
| **Port** | SSH port | Port 2222 |
| **IdentityFile** | Private key path | IdentityFile ~/.ssh/key |
| **ProxyJump** | Jump host | ProxyJump bastion |
| **LocalForward** | Local port forward | LocalForward 5432 localhost:5432 |
| **RemoteForward** | Remote port forward | RemoteForward 8080 localhost:3000 |
| **ServerAliveInterval** | Keepalive (seconds) | ServerAliveInterval 60 |
| **ServerAliveCountMax** | Max keepalive attempts | ServerAliveCountMax 3 |
| **ForwardAgent** | Forward SSH agent | ForwardAgent yes |
| **Compression** | Enable compression | Compression yes |
| **IdentitiesOnly** | Only use specified key | IdentitiesOnly yes |

---

## SSH File Transfer

### SCP (Secure Copy)

**Upload file:**
```bash
scp file.txt user@host:/path/to/destination/
scp -r directory/ user@host:/path/       # Recursive (directory)
```

**Download file:**
```bash
scp user@host:/path/to/file.txt .
scp user@host:/path/to/file.txt /local/path/
```

**Copy between remote hosts:**
```bash
scp user1@host1:/file.txt user2@host2:/destination/
```

**Options:**
```bash
scp -P 2222 file.txt user@host:/path/     # Custom port (-P uppercase!)
scp -i ~/.ssh/key file.txt user@host:/    # Specific key
scp -r directory/ user@host:/path/        # Recursive
scp -C file.txt user@host:/path/          # Compression
scp -p file.txt user@host:/path/          # Preserve timestamps
scp -v file.txt user@host:/path/          # Verbose
```

**Limit bandwidth:**
```bash
scp -l 1000 file.txt user@host:/path/     # 1000 Kbps limit
```

---

### SFTP (SSH File Transfer Protocol)

**Connect:**
```bash
sftp user@host
sftp -P 2222 user@host                    # Custom port (-P uppercase!)
```

**Interactive commands:**
```bash
# Navigation
pwd             # Print remote working directory
lpwd            # Print local working directory
ls              # List remote directory
lls             # List local directory
cd /path        # Change remote directory
lcd /path       # Change local directory

# Upload
put file.txt                              # Upload file
put -r directory/                         # Upload directory
put file.txt remotefile.txt               # Upload with rename

# Download
get file.txt                              # Download file
get -r directory/                         # Download directory
get remotefile.txt localfile.txt          # Download with rename

# Other
mkdir dirname                             # Create remote directory
lmkdir dirname                            # Create local directory
rm file.txt                               # Delete remote file
rmdir dirname                             # Remove remote directory
chmod 644 file.txt                        # Change permissions
chown user:group file.txt                 # Change ownership

# Exit
exit / bye / quit
```

**Batch mode (non-interactive):**
```bash
sftp user@host <<EOF
cd /remote/path
put file.txt
get remote.txt
exit
EOF
```

---

### rsync over SSH (Most Powerful)

**Basic sync:**
```bash
rsync -avz /local/path/ user@host:/remote/path/
```

**Options:**
```
-a    Archive mode (recursive, preserve permissions, timestamps)
-v    Verbose
-z    Compress during transfer
-P    Show progress and allow resume
-e    Specify SSH command
--delete    Delete files on destination that don't exist on source
```

**Advanced examples:**
```bash
# Sync with progress
rsync -avzP /local/ user@host:/remote/

# Custom SSH port and key
rsync -avz -e "ssh -p 2222 -i ~/.ssh/key" /local/ user@host:/remote/

# Dry run (test without changes)
rsync -avzn /local/ user@host:/remote/

# Exclude files
rsync -avz --exclude '*.log' --exclude 'node_modules/' /local/ user@host:/remote/

# Delete extra files on destination
rsync -avz --delete /local/ user@host:/remote/
```

---

## SSH Tunneling (Port Forwarding)

### Local Port Forwarding

**Syntax:**
```bash
ssh -L [local_port]:[destination_host]:[destination_port] user@ssh_server
```

**Use case:** Access remote service on local machine

**Example - Database access:**
```bash
ssh -L 5432:localhost:5432 user@dbserver
# Now connect to localhost:5432 to access remote PostgreSQL
```

**Architecture:**
```mermaid
flowchart LR
    A[Local:5432] -->|SSH Tunnel| B[SSH Server]
    B --> C[Remote PostgreSQL:5432]
```

**Real-world examples:**
```bash
# Access remote MySQL
ssh -L 3306:localhost:3306 user@dbserver
mysql -h 127.0.0.1 -P 3306

# Access remote Redis
ssh -L 6379:localhost:6379 user@redis-server
redis-cli -h 127.0.0.1

# Access remote web service
ssh -L 8080:localhost:80 user@webserver
# Visit http://localhost:8080
```

**Forward to different host:**
```bash
ssh -L 5432:db.internal.com:5432 user@jumphost
# Connects through jumphost to db.internal.com
```

---

### Remote Port Forwarding

**Syntax:**
```bash
ssh -R [remote_port]:[local_host]:[local_port] user@ssh_server
```

**Use case:** Expose local service to remote server

**Example:**
```bash
ssh -R 8080:localhost:3000 user@remote-server
# Remote users can access your local :3000 via remote :8080
```

**Architecture:**
```mermaid
flowchart RL
    A[Local:3000] <--|SSH Tunnel| B[SSH Server:8080]
    B <-- C[Remote Users]
```

**Use cases:**
- Demo local app to remote users
- Webhook testing (GitHub webhooks to local)
- Temporary external access

---

### Dynamic Port Forwarding (SOCKS Proxy)

**Syntax:**
```bash
ssh -D [local_port] user@ssh_server
```

**Example:**
```bash
ssh -D 1080 user@proxy-server
```

**Configure browser to use SOCKS proxy:**
- Set proxy: localhost:1080
- All traffic goes through SSH tunnel

**Use cases:**
- Secure browsing on public WiFi
- Bypass network restrictions
- Access internal networks

**With curl:**
```bash
curl --socks5 localhost:1080 http://internal.site
```

**With Firefox:**
```
Settings > Network Settings > Manual proxy configuration
SOCKS Host: localhost
Port: 1080
SOCKS v5: checked
```

---

### Multiple Port Forwards

**Combine multiple tunnels:**
```bash
ssh -L 5432:localhost:5432 \
    -L 6379:localhost:6379 \
    -L 8080:localhost:80 \
    user@server
```

**Background mode:**
```bash
ssh -f -N -L 5432:localhost:5432 user@server
# -f = background
# -N = no command execution (just forwarding)
```

**Keep alive:**
```bash
ssh -o ServerAliveInterval=60 -L 5432:localhost:5432 user@server
```

---

## SSH in Cloud Environments

### Azure VM SSH

**Connect to Linux VM:**
```bash
ssh azureuser@public-ip
ssh -i ~/.ssh/azure_key azureuser@vm.region.cloudapp.azure.com
```

**Requirements:**
1. **NSG rule:** Allow inbound port 22
2. **Public IP:** Or access via VPN/ExpressRoute
3. **SSH key:** Configured at VM creation or added later

**Add SSH key to Azure VM:**
```bash
# Via Azure CLI
az vm user update \
  --resource-group myRG \
  --name myVM \
  --username azureuser \
  --ssh-key-value "$(cat ~/.ssh/id_ed25519.pub)"
```

---

### AWS EC2 SSH

**Connect:**
```bash
ssh -i "keypair.pem" ec2-user@ec2-ip.compute.amazonaws.com
```

**Fix key permissions:**
```bash
chmod 400 keypair.pem
```

**Default users:**
- Amazon Linux: `ec2-user`
- Ubuntu: `ubuntu`
- Debian: `admin` or `debian`
- RHEL: `ec2-user` or `root`

---

### GCP Compute Engine SSH

**Using gcloud:**
```bash
gcloud compute ssh instance-name
```

**Direct SSH:**
```bash
ssh -i ~/.ssh/google_compute_engine username@external-ip
```

---

## Bastion / Jump Host Pattern

**Scenario:** VMs in private subnet with no public IP

**Architecture:**
```mermaid
flowchart LR
    A[Client] --> B[Bastion Host - Public Subnet]
    B --> C[Private VM 1 - Private Subnet]
    B --> D[Private VM 2 - Private Subnet]
    B --> E[Private VM 3 - Private Subnet]
```

---

### ProxyJump (Modern Method)

**Single jump:**
```bash
ssh -J bastionuser@bastion-ip vmuser@private-vm-ip
```

**Multiple jumps:**
```bash
ssh -J bastion1,bastion2 user@final-destination
```

**In SSH config:**
```ini
Host private-vm
    HostName 10.0.1.5
    User vmuser
    ProxyJump bastion

Host bastion
    HostName bastion.example.com
    User bastionuser
```

**Connect using:** `ssh private-vm`

---

### ProxyCommand (Legacy Method)

**SSH config:**
```ini
Host private-vm
    HostName 10.0.1.5
    User vmuser
    ProxyCommand ssh -W %h:%p bastionuser@bastion.example.com
```

---

### Bastion Best Practices

1. **Minimal software:** Only SSH server
2. **Hardened configuration:** See hardening section below
3. **Audit logging:** Enable detailed SSH logs
4. **MFA:** Use multi-factor authentication
5. **Temporary access:** Use time-limited credentials
6. **Monitoring:** Alert on unusual activity

---

## SSH Hardening Best Practices

**Configuration file:** `/etc/ssh/sshd_config`

### Security Checklist

**1. Disable root login:**
```ini
PermitRootLogin no
```

**2. Disable password authentication:**
```ini
PasswordAuthentication no
PubkeyAuthentication yes
```

**3. Use key-based auth only:**
```ini
AuthenticationMethods publickey
```

**4. Change default port:**
```ini
Port 2222
```

**5. Allow specific users only:**
```ini
AllowUsers ketan devops azureuser
```

**Or allow specific groups:**
```ini
AllowGroups sshusers
```

**6. Limit authentication attempts:**
```ini
MaxAuthTries 3
MaxSessions 2
```

**7. Set idle timeout:**
```ini
ClientAliveInterval 300
ClientAliveCountMax 2
```

**8. Disable empty passwords:**
```ini
PermitEmptyPasswords no
```

**9. Disable X11 forwarding (if not needed):**
```ini
X11Forwarding no
```

**10. Use strong ciphers only:**
```ini
Ciphers chacha20-poly1305@openssh.com,aes256-gcm@openssh.com,aes128-gcm@openssh.com
KexAlgorithms curve25519-sha256,curve25519-sha256@libssh.org,diffie-hellman-group-exchange-sha256
MACs hmac-sha2-512-etm@openssh.com,hmac-sha2-256-etm@openssh.com
```

**11. Enable logging:**
```ini
SyslogFacility AUTH
LogLevel VERBOSE
```

**12. Disable TCP forwarding (if not needed):**
```ini
AllowTcpForwarding no
GatewayPorts no
```

**13. Use fail2ban:**
```bash
sudo apt install fail2ban
# Automatically bans IPs after failed attempts
```

**14. Restrict IP addresses:**
```ini
# Only allow from specific IPs
ListenAddress 0.0.0.0
Match Address 203.0.113.0/24
    PermitRootLogin no
    PasswordAuthentication no
```

---

### Apply Configuration Changes

**Check syntax:**
```bash
sudo sshd -t
```

**Restart SSH service:**
```bash
sudo systemctl restart sshd
sudo service ssh restart          # Older systems
```

**⚠️ Warning:** Test new config in a separate session before closing current session!

---

## SSH Logs and Monitoring

### Log Locations

**Ubuntu/Debian:**
```bash
/var/log/auth.log
```

**RHEL/CentOS:**
```bash
/var/log/secure
```

**With systemd:**
```bash
journalctl -u sshd
journalctl -u sshd -f          # Follow
journalctl -u sshd --since today
```

---

### Monitor SSH Activity

**View authentication attempts:**
```bash
grep "Failed password" /var/log/auth.log
grep "Accepted publickey" /var/log/auth.log
```

**Current SSH sessions:**
```bash
who
w
last
```

**Active connections:**
```bash
ss -tnp | grep :22
netstat -tnp | grep :22
lsof -i :22
```

**Failed login attempts:**
```bash
lastb
```

---

## SSH Agent

**Purpose:** Avoid entering passphrase repeatedly

### Start SSH Agent

```bash
eval "$(ssh-agent -s)"
# Output: Agent pid 12345
```

**Add key to agent:**
```bash
ssh-add ~/.ssh/id_ed25519
# Enter passphrase once
```

**List loaded keys:**
```bash
ssh-add -l
```

**Remove all keys:**
```bash
ssh-add -D
```

**Remove specific key:**
```bash
ssh-add -d ~/.ssh/id_ed25519
```

---

### SSH Agent Forwarding

**Enable in SSH config:**
```ini
Host *
    ForwardAgent yes
```

**Or per-connection:**
```bash
ssh -A user@host
```

**How it works:**
1. Connect to server A
2. From server A, connect to server B
3. Uses keys from local machine (not stored on A)

**Security warning:** Only use on trusted hosts!

---

### Keychain (Persistent Agent)

**Install:**
```bash
sudo apt install keychain
```

**Add to ~/.bashrc:**
```bash
eval `keychain --eval id_ed25519`
```

---

## Common SSH Errors and Solutions

### 1. Permission Denied (publickey)

**Error:**
```
Permission denied (publickey).
```

**Solutions:**
```bash
# Check key permissions
chmod 700 ~/.ssh
chmod 600 ~/.ssh/id_ed25519
chmod 644 ~/.ssh/id_ed25519.pub

# Check authorized_keys on server
chmod 600 ~/.ssh/authorized_keys

# Verify key is added
ssh-add -l

# Test with verbose output
ssh -vvv user@host
```

---

### 2. Connection Refused

**Error:**
```
ssh: connect to host X.X.X.X port 22: Connection refused
```

**Check:**
```bash
# Is SSH service running?
sudo systemctl status sshd

# Is port 22 open?
sudo ss -tnlp | grep :22

# Firewall blocking?
sudo ufw status
sudo iptables -L

# NSG rules (cloud)?
# Check in Azure/AWS console
```

---

### 3. Too Many Authentication Failures

**Error:**
```
Received disconnect from X.X.X.X: Too many authentication failures
```

**Solution:**
```bash
# Specify exact key
ssh -o IdentitiesOnly=yes -i ~/.ssh/specific_key user@host

# Or in SSH config
Host problematic-host
    IdentitiesOnly yes
    IdentityFile ~/.ssh/specific_key
```

---

### 4. Host Key Verification Failed

**Error:**
```
WARNING: REMOTE HOST IDENTIFICATION HAS CHANGED!
IT IS POSSIBLE THAT SOMEONE IS DOING SOMETHING NASTY!
```

**Legitimate reasons:**
- Server was rebuilt
- IP address reassigned
- Legitimate server migration

**Solution (if you trust it):**
```bash
ssh-keygen -R hostname
ssh-keygen -R ip-address
```

---

### 5. Timeout Issues

**Error:**
```
ssh: connect to host X.X.X.X port 22: Connection timed out
```

**Solutions:**
```bash
# Try different port
ssh -p 2222 user@host

# Check network/firewall
ping host
telnet host 22
nc -zv host 22

# Keep connection alive
ssh -o ServerAliveInterval=60 user@host
```

---

## Advanced SSH Features

### X11 Forwarding (GUI Apps)

**Enable:**
```bash
ssh -X user@host
ssh -Y user@host          # Trusted X11 forwarding
```

**Run GUI app:**
```bash
ssh -X user@host
firefox &
```

---

### SSH ControlMaster (Multiplexing)

**Share connections for speed:**
```ini
Host *
    ControlMaster auto
    ControlPath ~/.ssh/sockets/%r@%h:%p
    ControlPersist 10m
```

**Create socket directory:**
```bash
mkdir -p ~/.ssh/sockets
```

**Benefits:**
- Subsequent connections are instant
- No re-authentication
- Reduced overhead

---

### SSH Escape Sequences

**While connected, press:**
```
~.    Disconnect
~^Z   Background SSH
~#    List forwarded connections
~&    Background SSH (wait for forwarding to close)
~?    Show escape help
```

**To use literally `~`, type it twice:** `~~`

---

### SSH Certificates (Advanced)

**More scalable than public keys:**
- Central CA signs user/host keys
- Short-lived credentials
- Automatic trust

**Generate CA:**
```bash
ssh-keygen -t ed25519 -f ca_key
```

**Sign user key:**
```bash
ssh-keygen -s ca_key -I user_id -n username -V +52w id_ed25519.pub
```

---

## DevOps Use Cases

### 1. CI/CD Deployments

**Deploy via SSH:**
```bash
# In CI/CD pipeline
ssh user@server 'bash -s' < deploy.sh

# Or
cat deploy.sh | ssh user@server 'bash -s'
```

**GitHub Actions example:**
```yaml
- name: Deploy to server
  uses: appleboy/ssh-action@master
  with:
    host: ${{ secrets.HOST }}
    username: ${{ secrets.USERNAME }}
    key: ${{ secrets.SSH_KEY }}
    script: |
      cd /app
      git pull
      docker-compose up -d
```

---

### 2. Git over SSH

**Clone repository:**
```bash
git clone git@github.com:user/repo.git
```

**SSH config for GitHub:**
```ini
Host github.com
    HostName github.com
    User git
    IdentityFile ~/.ssh/github_key
```

**Multiple GitHub accounts:**
```ini
Host github-personal
    HostName github.com
    User git
    IdentityFile ~/.ssh/personal_key

Host github-work
    HostName github.com
    User git
    IdentityFile ~/.ssh/work_key
```

**Clone using:**
```bash
git clone git@github-personal:user/repo.git
git clone git@github-work:company/repo.git
```

---

### 3. Ansible Remote Execution

**Inventory file:**
```ini
[webservers]
web1 ansible_host=10.0.1.10 ansible_user=ubuntu
web2 ansible_host=10.0.1.11 ansible_user=ubuntu

[webservers:vars]
ansible_ssh_private_key_file=~/.ssh/deploy_key
```

**Ansible config:**
```ini
[defaults]
host_key_checking = False
remote_user = ubuntu
private_key_file = ~/.ssh/deploy_key
```

---

### 4. Database Access via Tunnel

**PostgreSQL:**
```bash
ssh -L 5432:localhost:5432 user@dbserver
psql -h localhost -U postgres
```

**MySQL:**
```bash
ssh -L 3306:localhost:3306 user@dbserver
mysql -h 127.0.0.1 -u root -p
```

**MongoDB:**
```bash
ssh -L 27017:localhost:27017 user@dbserver
mongo --host localhost --port 27017
```

---

### 5. Remote Command Execution

**Single command:**
```bash
ssh user@host 'uptime'
ssh user@host 'systemctl status nginx'
```

**Multiple commands:**
```bash
ssh user@host 'cd /app && git pull && npm install && pm2 restart app'
```

**With heredoc:**
```bash
ssh user@host << 'EOF'
  cd /app
  git pull
  npm install
  pm2 restart app
EOF
```

---

## SSH Security Checklist

**Server Side:**
- [ ] Disable root login
- [ ] Disable password authentication
- [ ] Use key-based authentication only
- [ ] Change default port (optional)
- [ ] Limit users with AllowUsers/AllowGroups
- [ ] Set MaxAuthTries and MaxSessions
- [ ] Enable idle timeout
- [ ] Use strong ciphers only
- [ ] Enable verbose logging
- [ ] Install fail2ban
- [ ] Keep SSH updated
- [ ] Use firewall (allow only known IPs if possible)

**Client Side:**
- [ ] Use strong keys (Ed25519 or RSA 4096-bit)
- [ ] Protect private keys with passphrase
- [ ] Set correct key permissions (600)
- [ ] Use SSH config file for convenience
- [ ] Use SSH agent to avoid re-entering passphrase
- [ ] Enable StrictHostKeyChecking
- [ ] Verify host fingerprints on first connection
- [ ] Use ProxyJump for bastion access
- [ ] Don't share private keys
- [ ] Rotate keys periodically

---

## Interview Questions & Answers

### Q1: "Explain how SSH authentication works."

**Answer:**

"SSH authentication happens after the encrypted tunnel is established. The most secure method is key-based authentication:

1. **Key Generation:** Client generates a key pair (public + private)
2. **Public Key Distribution:** Public key is added to server's `~/.ssh/authorized_keys`
3. **Connection:** When client connects, server sends a challenge encrypted with the public key
4. **Proof:** Client decrypts with private key and sends response
5. **Access Granted:** Server verifies response and allows connection

The private key never leaves the client machine, and the authentication happens inside the encrypted tunnel."

---

### Q2: "How would you secure an SSH server?"

**Answer:**

"Key hardening steps:

1. **Disable root login:** PermitRootLogin no
2. **Disable passwords:** PasswordAuthentication no
3. **Use key-based auth only:** PubkeyAuthentication yes
4. **Limit users:** AllowUsers or AllowGroups
5. **Change default port:** Port 2222 (security through obscurity, but helps reduce noise)
6. **Install fail2ban:** Auto-ban brute force attempts
7. **Firewall rules:** Only allow SSH from known IPs if possible
8. **Strong ciphers:** Disable weak algorithms
9. **Idle timeout:** ClientAliveInterval and ClientAliveCountMax
10. **Logging:** Enable verbose logging and monitor regularly
11. **Updates:** Keep SSH and system updated

For cloud, also configure NSG/Security Groups to limit access by IP."

---

### Q3: "Explain SSH tunneling and its use cases."

**Answer:**

"SSH tunneling creates encrypted channels through SSH connections. Three types:

**Local Port Forwarding (-L):**
Access remote service on local port
```bash
ssh -L 5432:localhost:5432 user@dbserver
```
Use case: Access remote database from local machine

**Remote Port Forwarding (-R):**
Expose local service to remote
```bash
ssh -R 8080:localhost:3000 user@server
```
Use case: Demo local app to remote users, webhook testing

**Dynamic Port Forwarding (-D):**
SOCKS proxy for all traffic
```bash
ssh -D 1080 user@server
```
Use case: Secure browsing, bypass restrictions

In DevOps, commonly used for:
- Database access from developer machines
- Accessing internal services from outside network
- Webhook testing with tools like ngrok alternatives"

---

### Q4: "What is a bastion host and why is it needed?"

**Answer:**

"A bastion host (jump host) is a hardened server that acts as a single entry point to a private network.

**Why needed:**
- VMs in private subnets have no public IPs
- Direct internet access to all VMs would be security risk
- Centralized access control and auditing

**Architecture:**
```
Internet → Bastion (public subnet) → Private VMs (private subnet)
```

**Implementation:**
```bash
ssh -J bastion-user@bastion-ip vm-user@private-vm-ip
```

**Best practices:**
- Minimal software (SSH only)
- Heavily hardened configuration
- MFA enabled
- Detailed logging
- Regular security audits

In cloud (Azure/AWS), can use managed services like Azure Bastion or AWS Systems Manager Session Manager."

---

### Q5: "How do you troubleshoot SSH connection issues?"

**Answer:**

"Systematic debugging approach:

**1. Connectivity:**
```bash
ping host
telnet host 22
nc -zv host 22
```

**2. Verbose output:**
```bash
ssh -vvv user@host
```

**3. Service status:**
```bash
sudo systemctl status sshd
sudo ss -tnlp | grep :22
```

**4. Firewall/Security groups:**
- Check iptables/ufw
- Check cloud NSG rules

**5. Authentication:**
```bash
# Key permissions
ls -la ~/.ssh/
chmod 600 ~/.ssh/id_*

# Server authorized_keys
ls -la ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
```

**6. Configuration:**
```bash
# Check sshd_config
sudo grep -v '^#' /etc/ssh/sshd_config | grep -v '^$'

# Test configuration
sudo sshd -t
```

**7. Logs:**
```bash
sudo tail -f /var/log/auth.log
journalctl -u sshd -f
```

Common fixes:
- Fix key permissions (600 for private key, 644 for public)
- Correct authorized_keys file on server
- Open port 22 in firewall/NSG
- Restart sshd after config changes"

---

## Quick Reference Card

```
BASIC COMMANDS
==============
ssh user@host                     # Connect
ssh -p 2222 user@host            # Custom port
ssh -i key user@host             # Specific key
ssh user@host command            # Execute command

KEY GENERATION
==============
ssh-keygen -t ed25519            # Generate key (recommended)
ssh-keygen -t rsa -b 4096        # RSA 4096-bit
ssh-copy-id user@host            # Copy public key
ssh-add ~/.ssh/id_ed25519        # Add key to agent

FILE TRANSFER
=============
scp file.txt user@host:/path/    # Upload
scp user@host:/path/file.txt .   # Download
sftp user@host                   # Interactive FTP
rsync -avz /local/ user@host:/remote/  # Sync

PORT FORWARDING
===============
ssh -L 8080:localhost:80 user@host    # Local forward
ssh -R 8080:localhost:3000 user@host  # Remote forward
ssh -D 1080 user@host                 # SOCKS proxy

JUMP HOST
=========
ssh -J bastion@host1 user@host2  # ProxyJump
ssh -A user@host                 # Agent forwarding

CONFIG FILE (~/.ssh/config)
===========================
Host nickname
    HostName 1.2.3.4
    User username
    IdentityFile ~/.ssh/key
    Port 22

HARDENING (/etc/ssh/sshd_config)
=================================
PermitRootLogin no
PasswordAuthentication no
AllowUsers user1 user2
MaxAuthTries 3
ClientAliveInterval 300
```

---

## Quick Revision for Interviews

**SSH Fundamentals:**
- Secure remote access protocol (port 22)
- Three encryption layers: asymmetric (key exchange), symmetric (session), hashing (integrity)
- Authentication: password (weak) or key-based (strong)

**Key-Based Authentication:**
- Generate: `ssh-keygen -t ed25519`
- Copy: `ssh-copy-id user@host`
- Files: id_ed25519 (private 600), id_ed25519.pub (public 644)
- Server: `~/.ssh/authorized_keys` (600)

**SSH Config:**
- Location: `~/.ssh/config`
- Simplifies connections with aliases
- ProxyJump for bastion access

**Tunneling:**
- Local (-L): Access remote service locally
- Remote (-R): Expose local service remotely
- Dynamic (-D): SOCKS proxy for all traffic

**Security:**
- Disable root login and passwords
- Use keys only, strong ciphers
- fail2ban for brute force protection
- Bastion host for private networks
- Limit users, set timeouts

**Troubleshooting:**
- `ssh -vvv` for debugging
- Check permissions (700 .ssh, 600 keys)
- Verify service, firewall, NSG
- Check logs (auth.log or journalctl)

**DevOps Usage:**
- CI/CD deployments
- Git over SSH
- Ansible automation
- Database tunneling
- Bastion/jump host access

---

**Last Updated:** February 2026  
**Difficulty:** Fundamentals to Advanced  
**Topics:** SSH, Security, Networking, DevOps, Cloud