# Networking Services & Protocols – Comprehensive Interview Guide

> **Covers:** DHCP, DNS, FTP/SFTP, NAT, Traffic Analysis, NFS, Remote Access (Telnet/SSH/RDP), VPN, and more.  
> Each section includes: concept, flow, commands, security notes, cloud mappings, and interview tips.

---

## Table of Contents

1. [DHCP – Dynamic Host Configuration Protocol](#1-dhcp--dynamic-host-configuration-protocol)
2. [DNS – Domain Name System](#2-dns--domain-name-system)
3. [FTP, SFTP & FTPS](#3-ftp-sftp--ftps)
4. [NAT – Network Address Translation](#4-nat--network-address-translation)
5. [Network Traffic Analysis](#5-network-traffic-analysis)
6. [NFS – Network File System](#6-nfs--network-file-system)
7. [Remote Access: Telnet vs SSH vs RDP](#7-remote-access-telnet-vs-ssh-vs-rdp)
8. [VPN – Virtual Private Network](#8-vpn--virtual-private-network)
9. [Additional Services Reference](#9-additional-services-reference)
10. [Interview Cheat Sheet](#10-interview-cheat-sheet)

---

## 1. DHCP – Dynamic Host Configuration Protocol

### What It Does

DHCP automatically assigns network configuration to clients so they don't need manual IP setup.

**What DHCP provides:**

| Parameter | Example |
|-----------|---------|
| IP Address | 192.168.1.50 |
| Subnet Mask | 255.255.255.0 (/24) |
| Default Gateway | 192.168.1.1 |
| DNS Server(s) | 8.8.8.8, 8.8.4.4 |
| Lease Duration | 24 hours |
| Domain Name | corp.local |

### Ports

| Role | Port | Protocol |
|------|------|----------|
| DHCP Server | 67 | UDP |
| DHCP Client | 68 | UDP |

> DHCP uses **UDP** because the client has no IP yet — it cannot establish a TCP connection before receiving an address.

---

### The DORA Process (4-Step Handshake)

```
Client                          DHCP Server
  |                                  |
  |── DISCOVER (broadcast) ─────────>|   "I need an IP address!"
  |      src: 0.0.0.0:68             |   (sent to 255.255.255.255)
  |      dst: 255.255.255.255:67     |
  |                                  |
  |<──────────── OFFER ──────────────|   "Here's 192.168.1.50, valid for 24h"
  |      offered IP: 192.168.1.50    |   (includes gateway, DNS, lease time)
  |                                  |
  |── REQUEST (broadcast) ──────────>|   "I'd like to accept 192.168.1.50"
  |      (still broadcast — other    |   (other DHCP servers release their offers)
  |       servers see this)          |
  |                                  |
  |<──────────── ACK ────────────────|   "Confirmed. Lease starts now."
  |                                  |
  [Client configures interface with offered parameters]
```

**Mnemonic: D-O-R-A** — **D**iscover → **O**ffer → **R**equest → **A**cknowledge

---

### DHCP Lease Lifecycle

```
Lease Granted (T=0)
       |
       |--- 50% of lease time → Client tries to RENEW (unicast to server)
       |--- 87.5% of lease time → Client tries to REBIND (broadcast to any server)
       |--- 100% → Lease expires → Client loses IP, restarts DORA
```

### DHCP Relay Agent

When the DHCP server is on a **different subnet**, a DHCP Relay Agent (typically the router) forwards broadcast DHCP messages as unicast to the server.

```
Subnet A (no DHCP server)              Subnet B
Client ─→ [Broadcast] ─→ Router ─→ [Unicast] ─→ DHCP Server
                         (relay agent forwards with gateway IP info)
```

The relay agent inserts the `giaddr` (gateway IP address) field so the DHCP server knows which subnet to allocate from.

---

### DHCP Security Concerns

| Attack | Description | Mitigation |
|--------|-------------|------------|
| DHCP Starvation | Attacker floods server with fake DISCOVERs, exhausting the IP pool | DHCP snooping, port security |
| Rogue DHCP Server | Attacker runs a fake DHCP server, assigns malicious gateway/DNS | DHCP snooping (trust only specific ports) |
| DHCP Spoofing | Attacker ACKs before legitimate server | DHCP snooping |

### Cloud DHCP

In cloud environments, DHCP is managed by the platform — you don't run your own DHCP server:

| Cloud | DHCP Handling |
|-------|--------------|
| AWS | Automatic per VPC; configurable via DHCP Option Sets |
| Azure | Built into VNet; configure via DNS settings |
| GCP | Managed per subnet; custom DNS via metadata server |

---

### Key DHCP Commands

```bash
# Linux – request/renew DHCP lease
dhclient eth0                    # Request new lease
dhclient -r eth0                 # Release lease

# Systemd-based systems
systemctl restart systemd-networkd

# View current DHCP lease info
cat /var/lib/dhclient/dhclient.leases
cat /var/lib/NetworkManager/dhclient-eth0.conf

# Windows
ipconfig /release                # Release IP
ipconfig /renew                  # Request new IP
ipconfig /all                    # View full IP config including DHCP server
```

> **Interview Tip:** "Why does DHCP use UDP and not TCP?" — The client has no IP address before DHCP completes, so a TCP connection (which requires an IP) is impossible. DHCP uses broadcasts over UDP to discover servers.

---

## 2. DNS – Domain Name System

### What It Does

DNS is the internet's phone book — it translates human-readable domain names into IP addresses that computers use to route traffic.

```
www.google.com  →  142.250.80.46
```

### Port

| Protocol | Port | When Used |
|----------|------|-----------|
| UDP | 53 | Standard queries (fast, single packet) |
| TCP | 53 | Large responses (>512 bytes), zone transfers |
| DoT (DNS over TLS) | 853 | Encrypted DNS |
| DoH (DNS over HTTPS) | 443 | Encrypted DNS via HTTPS |

---

### DNS Hierarchy

```
                         . (Root)
                        / | \
                      /   |   \
                   .com  .org  .net   ← TLD (Top-Level Domain)
                   / \
               google amazon          ← Second-Level Domain
               /  \
            www   mail                ← Subdomain
```

### Full DNS Resolution Flow

```mermaid
flowchart LR
    C[Client] -->|1. Query: www.google.com| OS[OS DNS Cache]
    OS -->|2. Cache miss| R[Recursive Resolver\n8.8.8.8 / ISP]
    R -->|3. Cache miss → ask root| Root[Root Nameserver\n13 clusters]
    Root -->|4. Go ask .com TLD| R
    R -->|5. Query .com TLD| TLD[.com TLD Server]
    TLD -->|6. Go ask google.com NS| R
    R -->|7. Query google.com NS| Auth[Authoritative NS\nns1.google.com]
    Auth -->|8. 142.250.80.46 TTL 300| R
    R -->|9. Cached + returned| C
    C -->|10. Connect to IP| Server[142.250.80.46]
```

**Resolution path check order on a Linux client:**

```
1. /etc/hosts                   ← static overrides
2. Local DNS cache (nscd/systemd-resolved)
3. /etc/resolv.conf nameservers ← recursive resolver
4. Root → TLD → Authoritative
```

---

### DNS Record Types – Complete Reference

| Record | Full Name | Purpose | Example |
|--------|-----------|---------|---------|
| A | Address | Domain → IPv4 | `google.com → 142.250.80.46` |
| AAAA | IPv6 Address | Domain → IPv6 | `google.com → 2607:f8b0::...` |
| CNAME | Canonical Name | Alias to another name | `www → google.com` |
| MX | Mail Exchanger | Mail server with priority | `@ → mail.google.com (priority 10)` |
| NS | Nameserver | Delegates DNS authority | `google.com → ns1.google.com` |
| TXT | Text | Arbitrary text | SPF, DKIM, domain verification |
| PTR | Pointer | Reverse DNS: IP → domain | `142.250.80.46 → google.com` |
| SOA | Start of Authority | Zone metadata | Serial, refresh, retry, TTL |
| SRV | Service | Service location with port | `_http._tcp → host:8080` |
| CAA | Certification Authority | Which CAs can issue certs | `0 issue "letsencrypt.org"` |
| ALIAS / ANAME | Alias at zone apex | CNAME-like for root domains | `@ → load-balancer.aws.com` |

---

### TTL (Time to Live)

TTL controls how long DNS records are cached.

| TTL | Use Case |
|-----|---------|
| 30–60 seconds | Planned maintenance, failover |
| 300 seconds (5 min) | Dynamic services, frequent changes |
| 3600 seconds (1 hr) | Normal web services |
| 86400 seconds (1 day) | Stable, rarely-changing records |

> **Tip:** Lower TTL before a migration so clients pick up the new IP faster. After migration, raise it again.

---

### DNS Security

| Mechanism | Purpose |
|-----------|---------|
| DNSSEC | Digitally signs DNS records to prevent spoofing |
| DNS over TLS (DoT) | Encrypts DNS queries to prevent eavesdropping |
| DNS over HTTPS (DoH) | DNS inside HTTPS — hides DNS from ISPs |
| SPF (TXT record) | Specifies authorized mail senders |
| DKIM (TXT record) | Signs email to prove authenticity |
| DMARC (TXT record) | Policy for failing SPF/DKIM |

### DNS Attack Types

| Attack | Description | Mitigation |
|--------|-------------|------------|
| DNS Spoofing / Cache Poisoning | Inject false DNS records into resolver cache | DNSSEC |
| DNS Amplification (DDoS) | Use DNS servers to amplify traffic to victim | Rate limiting, response rate limiting (RRL) |
| DNS Hijacking | Redirect queries to attacker-controlled server | DNSSEC, DoH, DoT |
| Zone Transfer Attack | Dump all DNS records | Restrict AXFR to trusted IPs |

---

### DNS Commands

```bash
# Basic lookup
dig google.com
nslookup google.com

# Query specific record types
dig google.com A
dig google.com AAAA
dig google.com MX
dig google.com NS
dig google.com TXT

# Reverse DNS lookup
dig -x 8.8.8.8
nslookup 8.8.8.8

# Query a specific DNS server
dig @8.8.8.8 google.com
dig @1.1.1.1 google.com

# Trace full resolution chain
dig +trace google.com

# Short output only
dig +short google.com

# Check local DNS config
cat /etc/resolv.conf
resolvectl status              # systemd-resolved

# Flush DNS cache
systemd-resolve --flush-caches
sudo killall -HUP mDNSResponder   # macOS
ipconfig /flushdns                 # Windows
```

### DNS in DevOps & Kubernetes

```
Kubernetes Internal DNS (CoreDNS):

Pod → coredns ClusterIP (10.96.0.10) → resolves:
  my-service.my-namespace.svc.cluster.local
  my-pod.my-namespace.pod.cluster.local

Service discovery = DNS in Kubernetes
```

| Use Case | DNS Feature |
|----------|------------|
| Service discovery | Internal DNS (CoreDNS, Consul) |
| Traffic routing | GeoDNS, weighted routing (Route 53) |
| Health failover | DNS health checks + failover |
| Blue/green deployments | DNS switch / TTL lowering |
| Multi-region | Latency-based routing |

> **Interview Tip:** "What is a CNAME and when can't you use it?" — A CNAME aliases one name to another. You **cannot** use a CNAME at the zone apex (e.g., `example.com`) because the root must have an SOA and NS record. Use ALIAS/ANAME records instead.

---

## 3. FTP, SFTP & FTPS

### FTP (File Transfer Protocol)

FTP transfers files between a client and a server. It uses **two separate connections**:

| Connection | Port | Purpose |
|------------|------|---------|
| Control | 21 | Commands and responses |
| Data | 20 (active) / dynamic (passive) | Actual file data |

### Active vs. Passive Mode

**Active Mode:**
```
Client → Server:21  (control)
Server → Client:random-high-port  (data — SERVER initiates)
❌ Problem: Client firewall blocks incoming connection from server
```

**Passive Mode (PASV):**
```
Client → Server:21  (control)
Client asks server: "What port should I connect to?"
Server replies: "Connect to me on port X"
Client → Server:X  (data — CLIENT initiates)
✅ Firewall-friendly — client initiates both connections
```

> **Almost all modern FTP clients use passive mode** because clients are usually behind NAT/firewalls.

---

### FTP vs. SFTP vs. FTPS

| Feature | FTP | FTPS | SFTP |
|---------|-----|------|------|
| Encryption | ❌ None | ✅ TLS/SSL | ✅ SSH |
| Port | 21 (control), 20 (data) | 21 (implicit: 990) | 22 |
| Protocol base | FTP | FTP + TLS | SSH subsystem |
| Certificate needed | No | Yes | No (uses SSH keys) |
| Firewall friendly | No (active mode) | No (active mode) | Yes (single port) |
| Recommended | ❌ Avoid | ✅ Acceptable | ✅ Preferred |

### SFTP Commands

```bash
# Connect to SFTP server
sftp user@host
sftp -P 2222 user@host          # Custom port

# Inside SFTP session:
ls                              # List remote files
lls                             # List local files
pwd                             # Remote working directory
lpwd                            # Local working directory
get remote_file local_dest      # Download
put local_file remote_dest      # Upload
mget *.log                      # Download multiple files
mput *.csv                      # Upload multiple files
rm remote_file                  # Delete remote file
exit

# Non-interactive transfer (scripted)
sftp user@host <<EOF
put /local/file.txt /remote/dir/
EOF

# Using scp (simpler than sftp)
scp file.txt user@host:/remote/path/
scp -r folder/ user@host:/remote/path/
scp user@host:/remote/file.txt ./
```

> **Interview Tip:** "What's the difference between SFTP and FTPS?" — SFTP runs over SSH (port 22, single connection, no certs needed). FTPS adds TLS to the FTP protocol (still uses port 21/990, requires certificates). SFTP is generally preferred in DevOps environments.

---

## 4. NAT – Network Address Translation

### Why NAT Exists

IPv4 only provides ~4.3 billion addresses — far fewer than the number of connected devices. NAT lets thousands of devices behind a router share a single public IP address.

### NAT Types

| Type | Full Name | Direction | Description |
|------|-----------|-----------|-------------|
| SNAT | Source NAT | Outbound | Rewrites source IP to public IP |
| DNAT | Destination NAT | Inbound | Rewrites destination IP (port forwarding) |
| PAT | Port Address Translation | Both | NAT overload — uses ports to distinguish sessions |
| Static NAT | 1:1 NAT | Both | One private IP mapped to one public IP permanently |
| Dynamic NAT | Pool NAT | Outbound | Maps to any available IP from a public pool |

---

### How PAT Works (Most Common Type)

PAT is what your home router does. It tracks sessions using **port numbers**.

```
Internal Network              NAT Table (in router)          Internet
192.168.1.10:4521 ──→  203.0.113.1:41000 ──────────────→ 8.8.8.8:53
192.168.1.11:7823 ──→  203.0.113.1:41001 ──────────────→ 8.8.8.8:53
192.168.1.12:3345 ──→  203.0.113.1:41002 ──────────────→ 1.1.1.1:443

NAT Table:
Private IP:Port      →    Public IP:Port       →  Destination
192.168.1.10:4521        203.0.113.1:41000        8.8.8.8:53
192.168.1.11:7823        203.0.113.1:41001        8.8.8.8:53
```

Return traffic hits `203.0.113.1:41000` and the NAT table tells the router to send it back to `192.168.1.10:4521`.

---

### SNAT Flow (Outbound)

```
[Private Host]   →   [NAT Router]   →   [Internet]
192.168.1.10:5500    rewrites src IP     203.0.113.1:5500  →  google.com:443
                     to public IP
```

### DNAT Flow (Inbound / Port Forwarding)

```
[Internet User]  →   [NAT Router]   →   [Private Server]
User:any             rewrites dst IP     192.168.1.50:80
→ 203.0.113.1:80     from public to      (internal web server)
                     private
```

---

### NAT in Linux (iptables)

```bash
# SNAT: masquerade outbound traffic (dynamic public IP)
iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE

# SNAT: static public IP
iptables -t nat -A POSTROUTING -o eth0 -j SNAT --to-source 203.0.113.1

# DNAT: port forward 80 → internal server
iptables -t nat -A PREROUTING -p tcp --dport 80 -j DNAT --to-destination 192.168.1.50:80

# View NAT table
iptables -t nat -L -n -v
```

### NAT in Kubernetes

```
External Traffic → LoadBalancer/NodePort
                 → kube-proxy uses DNAT rules (iptables/IPVS)
                 → rewrites destination to pod IP:port
                 → Pod receives traffic
```

Each Kubernetes Service uses DNAT to route to backend pods.

---

### Cloud NAT Equivalents

| Scenario | AWS | Azure | GCP |
|----------|-----|-------|-----|
| Outbound (SNAT) | NAT Gateway | Azure NAT Gateway | Cloud NAT |
| Inbound (DNAT) | ALB / NLB + Security Group | Load Balancer Inbound NAT | Forwarding Rules |
| 1:1 Static NAT | Elastic IP on instance | Public IP on NIC | External IP on instance |

### NAT Limitations

| Limitation | Description |
|-----------|-------------|
| Breaks end-to-end connectivity | Protocols like SIP/FTP that embed IPs in payload break |
| Connection tracking overhead | Large NAT tables consume router memory |
| Not needed with IPv6 | IPv6 has enough addresses for every device |
| Port exhaustion | PAT has a finite number of ports (~65,000 per public IP) |

> **Interview Tip:** "What is the difference between SNAT and DNAT?" — SNAT modifies the **source** IP (outbound traffic from private to internet). DNAT modifies the **destination** IP (inbound traffic, port forwarding). In Kubernetes, `kube-proxy` sets up DNAT rules so traffic to a Service IP gets forwarded to the correct pod.

---

## 5. Network Traffic Analysis

### Why It Matters

Traffic analysis is used for:
- Debugging intermittent connectivity issues
- Finding packet loss or high latency
- Detecting security incidents or anomalous behavior
- Validating firewall rules and routing
- Protocol-level debugging (TLS handshake failures, etc.)

---

### tcpdump – Command-Line Packet Capture

`tcpdump` captures raw packets at the network interface level.

```bash
# Capture all traffic on an interface
sudo tcpdump -i eth0

# Capture with verbose output
sudo tcpdump -i eth0 -v
sudo tcpdump -i eth0 -vvv              # Extra verbose

# Capture specific port
sudo tcpdump -i eth0 port 80
sudo tcpdump -i eth0 port 443

# Capture traffic to/from a specific host
sudo tcpdump -i eth0 host 8.8.8.8

# Combine filters
sudo tcpdump -i eth0 host 10.0.0.5 and port 443

# Capture only TCP
sudo tcpdump -i eth0 tcp

# Capture only UDP
sudo tcpdump -i eth0 udp

# Don't resolve hostnames (faster, shows IPs)
sudo tcpdump -i eth0 -n

# Don't resolve ports to service names
sudo tcpdump -i eth0 -nn

# Limit capture to N packets
sudo tcpdump -i eth0 -c 100

# Save capture to file (for Wireshark)
sudo tcpdump -i eth0 -w capture.pcap

# Read saved capture
sudo tcpdump -r capture.pcap

# Show capture in ASCII
sudo tcpdump -i eth0 -A port 80

# Capture on all interfaces
sudo tcpdump -i any

# Capture ICMP (ping)
sudo tcpdump icmp

# Show packet size
sudo tcpdump -i eth0 -s 0             # Full packet size
```

### tcpdump Filter Syntax

```bash
# By host
host 192.168.1.10                     # any traffic to/from
src host 192.168.1.10                 # only traffic FROM
dst host 192.168.1.10                 # only traffic TO

# By network
net 192.168.1.0/24
src net 10.0.0.0/8

# By port
port 80
portrange 8000-9000

# By protocol
tcp
udp
icmp
arp

# Logical operators
tcp and port 80
host 8.8.8.8 or host 1.1.1.1
not port 22
```

---

### Wireshark – GUI Packet Analyzer

Wireshark provides deep protocol inspection with a visual interface.

**Key features:**
- Color-coded protocol packets
- Protocol dissection (HTTP headers, TLS handshake steps)
- Follow TCP/UDP stream (reassemble conversation)
- Statistics: packet lengths, protocol hierarchy, I/O graphs
- Filter by any protocol field

**Useful Wireshark display filters:**

```
# Filter by IP
ip.addr == 192.168.1.10
ip.src == 192.168.1.10
ip.dst == 8.8.8.8

# Filter by port
tcp.port == 443
udp.port == 53

# Filter by protocol
http
dns
tls
icmp
arp

# Find TCP resets
tcp.flags.reset == 1

# Find retransmissions
tcp.analysis.retransmission

# Find HTTP errors
http.response.code >= 400

# DNS queries only
dns.flags.response == 0

# TLS handshake
tls.handshake
```

**Workflow: capture on server, analyze on desktop:**
```bash
# Capture on remote server
sudo tcpdump -i eth0 -w /tmp/capture.pcap -c 1000

# Copy to local machine
scp user@server:/tmp/capture.pcap ./

# Open in Wireshark
wireshark capture.pcap
```

---

### ss – Socket Statistics (Modern netstat)

`ss` shows current socket connections, listening ports, and more.

```bash
# All connections
ss -a

# TCP connections
ss -t

# UDP connections
ss -u

# Listening ports only
ss -l

# Numeric (no hostname resolution)
ss -n

# Show process/PID
ss -p

# Combine flags (most common)
ss -tuln                       # TCP+UDP, listening, numeric
ss -tnp                        # TCP, numeric, with process
ss -anp                        # All sockets with process

# Filter by port
ss -tnp sport = :22
ss -tnp dport = :80

# Filter by state
ss -t state established
ss -t state time-wait
ss -t state listen

# Show socket memory info
ss -tm

# Show detailed timer info
ss -to
```

**ss output columns:**

| Column | Meaning |
|--------|---------|
| Netid | Socket type (tcp, udp, u_str) |
| State | ESTABLISHED, LISTEN, TIME_WAIT, etc. |
| Recv-Q | Bytes in receive queue |
| Send-Q | Bytes in send queue |
| Local Address:Port | Local endpoint |
| Peer Address:Port | Remote endpoint |
| Process | PID and process name (with -p) |

---

### netstat (Legacy — Prefer ss)

```bash
netstat -tulnp               # Same as ss -tulnp
netstat -an                  # All connections numeric
netstat -rn                  # Routing table
netstat -s                   # Protocol statistics
```

---

### Other Useful Analysis Tools

| Tool | Purpose | Command |
|------|---------|---------|
| `ping` | Basic reachability | `ping -c 4 host` |
| `traceroute` | Path to destination | `traceroute host` |
| `mtr` | Real-time traceroute + stats | `mtr host` |
| `nmap` | Port scanning | `nmap -sV host` |
| `curl -v` | HTTP-level debugging | `curl -v https://host` |
| `nc` (netcat) | Test port connectivity | `nc -zv host 443` |
| `iperf3` | Bandwidth testing | `iperf3 -s` / `iperf3 -c host` |
| `ethtool` | NIC stats & settings | `ethtool eth0` |
| `ip -s link` | Interface packet counters | `ip -s link show eth0` |

---

### Identifying Common Issues via Traffic Analysis

| Symptom | What to Look For |
|---------|-----------------|
| High latency | Large RTT in ping/mtr, TCP retransmissions in Wireshark |
| Packet loss | Missing sequence numbers, TCP retransmissions |
| Connection refused | TCP RST packets immediately after SYN |
| Firewall blocking | SYN with no SYN-ACK (timeout instead of RST) |
| DNS failure | DNS queries with NXDOMAIN or timeout |
| TLS failure | Alert message in TLS handshake |
| Port exhaustion | Many TIME_WAIT sockets in ss output |

> **Interview Tip:** "How would you debug a slow API call?" — Start with `curl -v` to check HTTP timing, `ping` for basic latency, `traceroute`/`mtr` for path issues, `tcpdump` to capture the actual packets, and Wireshark to inspect the conversation. Look for retransmissions, TLS overhead, or DNS delays.

---

## 6. NFS – Network File System

### What It Does

NFS allows a client to **mount a remote directory as if it were a local filesystem**. The client reads and writes files transparently over the network.

### Port

| Service | Port | Protocol |
|---------|------|----------|
| NFS | 2049 | TCP / UDP |
| rpcbind (portmapper) | 111 | TCP / UDP |
| mountd, statd (NFS v3) | Dynamic | TCP / UDP |

> **NFS v4** uses only port 2049 (simplified firewall rules). NFS v3 uses multiple dynamic ports.

---

### NFS Architecture

```
NFS Client (App Server)          NFS Server (Storage Server)
                                 /exports/data  ← actual disk
mount -t nfs server:/data /mnt
                   ↓
/mnt/  appears local but reads/writes go to server over network
```

### NFS Server Setup

```bash
# Install NFS server
apt install nfs-kernel-server      # Ubuntu/Debian
yum install nfs-utils              # RHEL/CentOS

# Define exports in /etc/exports
# Format: /path  client(options)
/data/shared    192.168.1.0/24(rw,sync,no_subtree_check)
/data/readonly  *(ro,sync,no_subtree_check)

# Options explained:
# rw / ro           → read-write or read-only
# sync              → write to disk before replying (safe)
# async             → reply before writing (faster, riskier)
# no_subtree_check  → don't verify file is in exported dir (performance)
# no_root_squash    → allow root on client to act as root on server (⚠️ risky)
# root_squash       → map client root to anonymous user (default, safer)
# all_squash        → map all users to anonymous

# Apply exports
exportfs -a                        # Export all
exportfs -v                        # Show current exports
exportfs -r                        # Re-read /etc/exports

# Start services
systemctl start nfs-kernel-server
systemctl enable nfs-kernel-server
```

### NFS Client Setup

```bash
# Install NFS client
apt install nfs-common

# Show available exports from server
showmount -e server_ip

# Mount an NFS share
mount -t nfs server_ip:/data /mnt/nfs

# Mount with options
mount -t nfs -o rw,soft,timeo=30 server_ip:/data /mnt/nfs

# Common mount options:
# soft      → fail with error if server unreachable (vs. hard = hang forever)
# hard      → keep retrying (default, safer for critical data)
# timeo=N   → timeout in tenths of a second
# retrans=N → number of retransmissions before error
# vers=4    → force NFS version 4
# rsize=N   → read buffer size (default 1048576)
# wsize=N   → write buffer size

# Persistent mount (add to /etc/fstab)
server_ip:/data  /mnt/nfs  nfs  defaults,_netdev  0  0
# _netdev ensures network is up before mounting

# Unmount
umount /mnt/nfs

# Force unmount (if hung)
umount -l /mnt/nfs                 # Lazy unmount
umount -f /mnt/nfs                 # Force unmount
```

---

### NFS Versions Comparison

| Feature | NFSv2 | NFSv3 | NFSv4 |
|---------|-------|-------|-------|
| Max file size | 2 GB | 16 EB | 16 EB |
| Stateful | No | No | Yes |
| Security | None | Kerberos optional | Kerberos built-in |
| Port | Multiple | Multiple | 2049 only |
| ACLs | No | No | Yes |
| Status | Obsolete | Common | Recommended |

---

### NFS Use Cases in DevOps

| Use Case | How NFS Helps |
|----------|--------------|
| Kubernetes PersistentVolumes | NFS-backed PV shared across pods |
| CI/CD artifact sharing | Build artifacts stored centrally |
| Shared config files | Config mounted on multiple app servers |
| Log aggregation | All nodes write logs to central NFS |
| Database backups | Backup to NFS before offsite transfer |

```yaml
# Kubernetes NFS PersistentVolume
apiVersion: v1
kind: PersistentVolume
metadata:
  name: nfs-pv
spec:
  capacity:
    storage: 10Gi
  accessModes:
    - ReadWriteMany          # Multiple pods can mount simultaneously
  nfs:
    server: 192.168.1.100
    path: /data/shared
```

### NFS Security

| Risk | Mitigation |
|------|-----------|
| No authentication (v2/v3) | Use NFSv4 with Kerberos |
| Network sniffing | Use VPN or private network |
| Root squashing | Enable `root_squash` (default) |
| Unauthorized access | Restrict exports to specific IPs/subnets |
| Open ports | Firewall port 2049, allow only NFS clients |

### NFS Troubleshooting

```bash
# Check if NFS server is reachable
showmount -e server_ip

# Check NFS mounts on client
mount | grep nfs
df -h | grep nfs

# Check NFS server exports
exportfs -v

# Check NFS service status
systemctl status nfs-kernel-server
rpcinfo -p server_ip              # List RPC services

# Debug slow NFS
nfsstat -c                        # Client stats
nfsstat -s                        # Server stats

# Check for stale NFS handles
dmesg | grep nfs
```

---

## 7. Remote Access: Telnet vs SSH vs RDP

### Quick Comparison

| Feature | Telnet | SSH | RDP |
|---------|--------|-----|-----|
| Port | 23 | 22 | 3389 |
| Protocol | TCP | TCP | TCP |
| Encryption | ❌ None | ✅ Full | ✅ Full |
| Authentication | Basic | Password / Key / Certificate | Password / Kerberos / SmartCard |
| OS | Any | Linux/Unix/Mac | Windows (primary) |
| GUI | ❌ Text only | ❌ Text (+ X11 forwarding) | ✅ Full GUI |
| Use today | ❌ Testing only | ✅ Standard | ✅ Windows VMs |
| Key feature | Simple | Secure shell | Remote desktop |

---

### Telnet

Telnet sends everything in **plaintext** — credentials, commands, data. Anyone on the network can capture and read it.

```bash
# Never use for production — only for protocol testing
telnet host 80                    # Test if port 80 is open
# (Then type: GET / HTTP/1.0 and press Enter twice)

telnet smtp.example.com 25        # Test SMTP manually
```

> **Telnet is only safe on loopback or trusted lab environments.** It has been replaced by SSH for all practical purposes.

---

### SSH – Secure Shell

SSH provides an encrypted, authenticated tunnel for remote command execution, file transfer, and port forwarding.

#### SSH Authentication Methods

| Method | Security | Use Case |
|--------|---------|---------|
| Password | Low–Medium | Simple setup |
| Public Key | High | Servers, automation |
| Certificate | Very High | Large-scale managed access |
| 2FA / MFA | Very High | Privileged access |

#### SSH Key Setup

```bash
# Generate key pair (ed25519 is modern and recommended)
ssh-keygen -t ed25519 -C "your_email@example.com"
# Files created:
#   ~/.ssh/id_ed25519       ← private key (NEVER share)
#   ~/.ssh/id_ed25519.pub   ← public key (safe to share)

# RSA alternative (4096-bit)
ssh-keygen -t rsa -b 4096

# Copy public key to server
ssh-copy-id user@server
# Or manually:
cat ~/.ssh/id_ed25519.pub >> ~/.ssh/authorized_keys  # on server

# Connect
ssh user@server
ssh -i ~/.ssh/custom_key user@server    # Specify key
ssh -p 2222 user@server                 # Custom port

# Connect with verbose output (debugging)
ssh -v user@server
ssh -vvv user@server                    # Very verbose
```

#### SSH Config File (~/.ssh/config)

```
Host myserver
    HostName 192.168.1.100
    User ubuntu
    Port 2222
    IdentityFile ~/.ssh/my_key
    ServerAliveInterval 60

Host bastion
    HostName 10.0.0.5
    User ec2-user
    IdentityFile ~/.ssh/aws_key

Host private-server
    HostName 10.0.1.50
    User ubuntu
    ProxyJump bastion              # SSH through bastion host
```

#### SSH Tunneling (Port Forwarding)

```bash
# Local port forwarding
# Access remote_host:5432 as localhost:5432
ssh -L 5432:remote_host:5432 user@ssh_server

# Remote port forwarding (expose local service to remote)
ssh -R 8080:localhost:3000 user@ssh_server

# Dynamic port forwarding (SOCKS proxy)
ssh -D 8080 user@ssh_server
# Configure browser to use SOCKS5 proxy localhost:8080

# Jump host / bastion (single command)
ssh -J user@bastion user@private_server
```

#### SSH Hardening (/etc/ssh/sshd_config)

```bash
# Key settings to secure SSH server
Port 2222                          # Change default port
PermitRootLogin no                 # Disable root SSH
PasswordAuthentication no          # Keys only
PubkeyAuthentication yes
MaxAuthTries 3
AllowUsers ubuntu deploy           # Whitelist users
X11Forwarding no
ClientAliveInterval 300
ClientAliveCountMax 2

# Restart after changes
systemctl restart sshd
```

---

### RDP – Remote Desktop Protocol

RDP provides full GUI access to Windows systems over the network.

#### Port

```
TCP 3389 (default)
UDP 3389 (for RemoteFX, video/audio)
```

#### How RDP Works

```
Client (Remote Desktop app)     Server (Windows)
         ↓
  Connects TCP:3389
         ↓
  Authentication (NLA preferred)
         ↓
  Encrypted session established
         ↓
  Screen data streamed to client
  Keyboard/mouse sent to server
```

**NLA (Network Level Authentication):** Authenticates the user before a full session is established — more secure and reduces attack surface.

#### RDP Security

| Risk | Mitigation |
|------|-----------|
| Brute force on port 3389 | Firewall to specific IPs, account lockout, fail2ban |
| RDP vulnerabilities (BlueKeep, etc.) | Keep Windows patched |
| Credential theft | Use NLA, strong passwords, MFA |
| Exposed publicly | Use VPN or Azure Bastion, not direct internet |

#### Cloud RDP Access

```
Best practice: Never expose port 3389 directly to internet

Instead:
Option 1: VPN → then RDP to private IP
Option 2: Azure Bastion → browser-based RDP without exposing port
Option 3: AWS Systems Manager Session Manager → no port 3389 needed
Option 4: Jump host → SSH tunnel RDP: ssh -L 3389:win-server:3389 user@linux-jump
```

---

### SSH vs RDP Summary for DevOps

| Scenario | Use |
|----------|-----|
| Linux server administration | SSH |
| Windows VM GUI access | RDP |
| Automation / scripting | SSH |
| Database access via tunnel | SSH local port forwarding |
| CI/CD pipeline remote execution | SSH |
| Windows GUI apps remotely | RDP |

> **Interview Tip:** "You need to access a Windows VM in a private subnet. How?" — Use a VPN or a bastion host (Linux with SSH), then create an SSH tunnel to forward RDP traffic: `ssh -L 3389:windows-vm:3389 user@bastion`. Connect `localhost:3389` in Remote Desktop.

---

## 8. VPN – Virtual Private Network

### What It Does

A VPN creates an **encrypted tunnel over an untrusted network** (usually the internet) so traffic appears to travel through a private network.

**VPN provides:**
- **Confidentiality:** Traffic is encrypted
- **Integrity:** Data hasn't been tampered with
- **Authentication:** Peers verify each other's identity
- **Private routing:** Access resources as if on the internal network

---

### VPN Types

| Type | Connects | Use Case |
|------|---------|---------|
| Site-to-Site | Network ↔ Network | Office A to Office B, On-prem to Cloud |
| Remote Access (Client VPN) | Device ↔ Network | Work-from-home employees |
| Point-to-Site | Single client ↔ Cloud VNet | Developer accessing Azure/AWS |
| SSL VPN | Browser ↔ Resources | Clientless web-based VPN |

---

### Site-to-Site VPN Architecture

```
[Office Network]          [Encrypted Tunnel]        [Cloud VNet / Remote Office]
10.0.0.0/24    ←──────── Internet (IPsec) ────────→    172.16.0.0/24
[VPN Gateway]                                           [VPN Gateway]

- Routers on each side establish the tunnel
- All traffic between the networks flows through the tunnel
- Users don't need to do anything — routing handles it
```

### Remote Access VPN Architecture

```
[Employee Laptop]   ←── Encrypted Tunnel ──→   [VPN Server / Concentrator]
 10.200.0.5 (VPN IP)                             192.168.0.0/16 (corporate)

- Client installs VPN software
- VPN server assigns a virtual IP
- Employee can now reach internal resources as if in the office
```

---

### VPN Protocols Comparison

| Protocol | Port | Encryption | Speed | Notes |
|----------|------|-----------|-------|-------|
| WireGuard | 51820 UDP | ChaCha20/Poly1305 | ⚡ Fastest | Modern, simple, ~4000 lines of code |
| OpenVPN | 1194 UDP / 443 TCP | AES-256 | Fast | Open source, highly configurable |
| IPsec/IKEv2 | 500, 4500 UDP | AES-256 | Fast | Enterprise standard, mobile-friendly |
| L2TP/IPsec | 1701 UDP | AES-256 | Medium | Common but older |
| PPTP | 1723 TCP | RC4 (weak) | Fast | ❌ Obsolete, broken encryption |
| SSTP | 443 TCP | AES-256 | Medium | Windows-native, uses HTTPS port |

---

### IPsec Deep Dive (Most Common Enterprise VPN)

IPsec operates in two modes and uses two phases:

**Modes:**

| Mode | Encrypts | Use |
|------|---------|-----|
| Transport | Payload only | Host-to-host |
| Tunnel | Entire original packet | Site-to-site (standard) |

**Phases:**

```
Phase 1 – IKE (Internet Key Exchange) SA:
  - Peers authenticate each other (PSK or certificates)
  - Agree on encryption/hash algorithms
  - Generate a shared secret (Diffie-Hellman)
  - Establish secure channel for Phase 2

Phase 2 – IPsec SA:
  - Negotiate traffic selectors (which traffic goes through tunnel)
  - Generate session keys
  - Begin encrypting and tunneling actual data

IPsec Protocols:
  AH  (Authentication Header)    → integrity only, no encryption
  ESP (Encapsulating Security Payload) → encryption + integrity (used in practice)
```

---

### WireGuard – Modern VPN

```bash
# Install WireGuard
apt install wireguard

# Generate key pair
wg genkey | tee privatekey | wg pubkey > publickey

# Server config (/etc/wireguard/wg0.conf)
[Interface]
Address = 10.200.0.1/24
PrivateKey = <server_private_key>
ListenPort = 51820
PostUp = iptables -A FORWARD -i wg0 -j ACCEPT; iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
PostDown = iptables -D FORWARD -i wg0 -j ACCEPT; iptables -t nat -D POSTROUTING -o eth0 -j MASQUERADE

[Peer]
PublicKey = <client_public_key>
AllowedIPs = 10.200.0.2/32

# Client config
[Interface]
Address = 10.200.0.2/24
PrivateKey = <client_private_key>
DNS = 8.8.8.8

[Peer]
PublicKey = <server_public_key>
Endpoint = server_ip:51820
AllowedIPs = 0.0.0.0/0              # Route all traffic through VPN
PersistentKeepalive = 25

# Start WireGuard
wg-quick up wg0
systemctl enable wg-quick@wg0

# Check status
wg show
```

---

### Split Tunneling

**Full tunnel:** All client traffic goes through VPN (even internet traffic).

**Split tunnel:** Only corporate traffic goes through VPN; internet goes direct.

```
Split Tunnel:
  192.168.0.0/16 → via VPN         ← corporate resources
  0.0.0.0/0      → via local ISP   ← internet traffic

Full Tunnel:
  0.0.0.0/0      → via VPN         ← everything through corporate
```

**Split tunnel pros:** Faster internet, less VPN load.  
**Split tunnel cons:** Corporate can't see/control internet traffic from the device.

---

### Cloud VPN

```
On-Premises ←→ VPN Gateway ←→ Internet ←→ Cloud VPN Gateway ←→ VPC/VNet

AWS:    Customer Gateway (on-prem) ←→ Virtual Private Gateway (AWS)
Azure:  Local Network Gateway (on-prem) ←→ VPN Gateway (Azure)
GCP:    Peer VPN Gateway ←→ Cloud VPN Gateway
```

**When to use VPN vs. Dedicated Connection:**

| Feature | VPN | Direct Connect / ExpressRoute |
|---------|-----|-------------------------------|
| Medium | Internet | Private fiber |
| Latency | Variable | Consistent, low |
| Bandwidth | Limited | Up to 100 Gbps |
| Cost | Low | High |
| Setup time | Minutes | Weeks |
| Security | Encrypted | Not encrypted by default |

> **Interview Tip:** "What is split tunneling and what are the security implications?" — Split tunneling routes only corporate traffic through VPN while internet traffic goes direct. It reduces VPN load but means the device can be used as a bridge if compromised — corporate traffic could be exposed via the internet-connected path.

---

## 9. Additional Services Reference

### SNMP – Simple Network Management Protocol

Used for monitoring and managing network devices.

| Version | Security | Notes |
|---------|---------|-------|
| SNMPv1 | Community string (plaintext) | Obsolete |
| SNMPv2c | Community string (plaintext) | Common but insecure |
| SNMPv3 | Authentication + Encryption | Use this |

```bash
# Query SNMP device
snmpwalk -v2c -c public 192.168.1.1
snmpget -v3 -u admin -l authPriv -a SHA -A password host oid
```

Port: `161 UDP` (queries) / `162 UDP` (traps)

---

### SMTP, IMAP, POP3 – Email Protocols

| Protocol | Port | Role |
|----------|------|------|
| SMTP | 25 / 587 | Send mail |
| SMTPS | 465 | SMTP over TLS |
| IMAP | 143 | Read mail (server-side) |
| IMAPS | 993 | IMAP over TLS |
| POP3 | 110 | Download and delete mail |
| POP3S | 995 | POP3 over TLS |

**SMTP relay test:**

```bash
telnet smtp.example.com 25
EHLO test.com
MAIL FROM:<sender@test.com>
RCPT TO:<recipient@example.com>
DATA
Subject: Test
Hello World
.
QUIT
```

---

### NTP – Network Time Protocol

Synchronizes clocks across systems. Critical for:
- Log correlation
- SSL certificate validation
- Kerberos authentication (fails if time differs by >5 min)
- Distributed systems (ordering events)

Port: `123 UDP`

```bash
# Check time sync status
timedatectl status
ntpq -p                        # Show NTP peers

# Sync immediately
ntpdate pool.ntp.org

# Configure (/etc/ntp.conf or /etc/chrony.conf)
server time.cloudflare.com iburst
server pool.ntp.org iburst
```

---

### LDAP – Lightweight Directory Access Protocol

Directory service for storing and querying user/group information. Used for centralized authentication (Active Directory, OpenLDAP).

| Protocol | Port | Notes |
|----------|------|-------|
| LDAP | 389 | Unencrypted |
| LDAPS | 636 | LDAP over TLS |
| LDAP + STARTTLS | 389 | Upgrade to TLS on same port |

```bash
# Query LDAP
ldapsearch -H ldap://server -b "dc=example,dc=com" -D "cn=admin,dc=example,dc=com" -W "(uid=username)"
```

---

## 10. Interview Cheat Sheet

### Service → Port Quick Reference

| Service | Port | Protocol |
|---------|------|----------|
| FTP control | 21 | TCP |
| FTP data (active) | 20 | TCP |
| SSH / SFTP | 22 | TCP |
| Telnet | 23 | TCP |
| SMTP | 25 | TCP |
| DNS | 53 | UDP/TCP |
| DHCP Server | 67 | UDP |
| DHCP Client | 68 | UDP |
| HTTP | 80 | TCP |
| Kerberos | 88 | TCP/UDP |
| NTP | 123 | UDP |
| IMAP | 143 | TCP |
| SNMP | 161 | UDP |
| HTTPS | 443 | TCP |
| SMTPS | 465 | TCP |
| SMTP Submission | 587 | TCP |
| LDAP | 389 | TCP |
| LDAPS | 636 | TCP |
| IMAPS | 993 | TCP |
| NFS | 2049 | TCP |
| MySQL | 3306 | TCP |
| RDP | 3389 | TCP |
| PostgreSQL | 5432 | TCP |
| WireGuard | 51820 | UDP |

---

### Common Interview Questions & Answers

**Q: Walk me through DHCP. What happens when a device joins a network?**

The device sends a DHCP Discover broadcast (it has no IP yet). The DHCP server responds with an Offer containing an available IP, mask, gateway, and DNS. The client sends a Request to accept the offer (still broadcast, so other DHCP servers retract their offers). The server sends an Acknowledgement confirming the lease. The client configures its interface with the assigned parameters.

**Q: What's the difference between A and CNAME records?**

An A record maps a domain directly to an IPv4 address. A CNAME maps a domain to another domain name (an alias). A records resolve in one step; CNAMEs require an additional lookup. You cannot use a CNAME at the zone apex (root domain) because it would conflict with SOA/NS records.

**Q: Why would you use SFTP instead of FTP?**

FTP sends everything in plaintext — credentials and data are easily intercepted. SFTP runs over SSH, providing full encryption and using a single port (22), which is also firewall-friendly. SFTP also supports key-based authentication, making it suitable for automated scripts without passwords.

**Q: Explain SNAT vs DNAT with an example.**

SNAT (Source NAT) rewrites the source IP on outbound packets. Example: your laptop (192.168.1.10) browses Google — the router rewrites the source to its public IP (203.0.113.1) before sending to the internet. DNAT (Destination NAT) rewrites the destination IP on inbound packets. Example: port forwarding — traffic arriving at 203.0.113.1:80 gets DNAT'd to internal web server 192.168.1.50:80.

**Q: How would you capture traffic on a production server without disrupting service?**

Use `tcpdump` with `-c` to limit packet count, `-w` to write to a file (zero processing overhead), filter aggressively to only capture relevant traffic, and copy the pcap to a local machine for Wireshark analysis. Example: `sudo tcpdump -i eth0 -c 500 -w /tmp/cap.pcap port 443`.

**Q: What is the difference between site-to-site and client VPN?**

Site-to-site VPN connects two entire networks — users don't need to do anything, routing handles it transparently. Client VPN (remote access) connects individual devices to a network — each user must install and connect a VPN client to get a virtual IP and access internal resources.

**Q: SSH is slow to connect — how do you troubleshoot?**

Run `ssh -v user@server` to see verbose output. Common causes: reverse DNS lookup taking too long (fix: `UseDNS no` in sshd_config), GSSAPI authentication timeout (fix: `GSSAPIAuthentication no`), or the server is under load. The `-v` output will show exactly which authentication step is stalling.

---

### DevOps Interview Focus Areas

```
☑ DHCP DORA process and relay agents
☑ DNS record types (A, CNAME, MX, TXT, PTR)
☑ DNS resolution chain (recursive → root → TLD → authoritative)
☑ FTP active vs passive mode and why passive is used behind NAT
☑ SFTP vs FTPS differences
☑ SNAT vs DNAT with concrete examples
☑ NAT in Kubernetes (iptables DNAT for Services)
☑ tcpdump filter syntax for targeted captures
☑ SSH key-based authentication setup
☑ SSH tunneling (local, remote, dynamic)
☑ SSH hardening best practices
☑ NFS v4 vs v3 and when to use NFS in Kubernetes
☑ Site-to-site vs remote access VPN
☑ VPN protocol selection (WireGuard for modern, IPsec for enterprise)
☑ Split tunneling pros and cons
```

---