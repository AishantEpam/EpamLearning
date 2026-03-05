# Linux Networking – Complete Guide (VirtualBox → Firewall & NAT)

## Interview-Ready | DevOps Perspective

---

## Table of Contents

1. [VirtualBox Networking](#virtualbox-networking)
2. [Linux Networking Basics](#linux-networking-basics)
3. [DHCP in Linux](#dhcp-in-linux)
4. [Linux IP Routing](#linux-ip-routing)
5. [Network Troubleshooting](#network-troubleshooting)
6. [Linux Firewall & NAT](#linux-firewall--nat)

---

## 1️⃣ VirtualBox Networking

VirtualBox provides multiple network modes to simulate real-world networking scenarios.

### Network Modes Overview

| Mode | VM → Internet | VM → Host | VM → VM | Host → VM | External → VM |
|------|--------------|-----------|---------|-----------|---------------|
| **NAT** | ✅ | ❌ | ❌ | ❌ | ❌ |
| **NAT Network** | ✅ | ❌ | ✅ | ❌ | ❌ |
| **Bridged** | ✅ | ✅ | ✅ | ✅ | ✅ |
| **Internal** | ❌ | ❌ | ✅ | ❌ | ❌ |
| **Host-Only** | ❌ | ✅ | ✅ | ✅ | ❌ |

---

### 1. NAT (Network Address Translation) - Default

**Characteristics:**
- VM gets private IP (10.0.2.0/24 typically)
- Internet access via host's NAT
- No direct inbound access from external network
- Each VM is isolated from other VMs
- Automatic IP assignment

**IP Range:** Usually `10.0.2.15`

**Gateway:** `10.0.2.2` (VirtualBox's virtual router)

**DNS:** `10.0.2.3` (VirtualBox's virtual DNS)

**Use Cases:**
- Simple internet access testing
- Development environments
- Downloading packages/updates
- Default quick setup

**Pros:**
✅ Easy setup (default)  
✅ Internet access  
✅ No network configuration needed  

**Cons:**
❌ No VM-to-VM communication  
❌ No inbound connections  
❌ Cannot run servers accessible from host  

**Diagram:**
```mermaid
flowchart LR
    A[VM1 - 10.0.2.15] --> B[VirtualBox NAT]
    C[VM2 - 10.0.2.15] --> B
    B --> D[Host Network]
    D --> E[Internet]
```

**Port Forwarding (NAT):**
To access services in NAT VM from host:
```
VM Settings → Network → Advanced → Port Forwarding
Host Port: 8080 → Guest Port: 80
```

---

### 2. NAT Network

**Characteristics:**
- Like NAT but VMs can communicate with each other
- All VMs share same NAT network
- Isolated from other NAT networks

**Use Cases:**
- Multiple VMs that need to communicate
- Simulating a private network with internet

**Configuration:**
```
VirtualBox → File → Preferences → Network → NAT Networks
Create new NAT Network: 192.168.100.0/24
```

---

### 3. Bridged Adapter

**Characteristics:**
- VM gets IP from real LAN router (DHCP)
- Acts like physical machine on network
- Fully accessible from LAN
- Same subnet as host

**IP Range:** Same as LAN (e.g., 192.168.1.0/24)

**Use Cases:**
- Running servers accessible from LAN
- Network testing with real topology
- Simulating production environment
- SSH from any machine on network

**Pros:**
✅ Full network access  
✅ VM appears as real machine  
✅ No port forwarding needed  
✅ Best for server simulation  

**Cons:**
❌ Requires DHCP server  
❌ Exposes VM to network  
❌ IP may change  

**Diagram:**
```mermaid
flowchart TB
    A[VM - 192.168.1.100] --> B[Physical Network Switch]
    C[Host - 192.168.1.50] --> B
    D[Other Devices] --> B
    B --> E[Router/Gateway]
    E --> F[Internet]
```

---

### 4. Host-Only Adapter

**Characteristics:**
- VM communicates only with host
- No internet access (unless routed through host)
- Private network between host and VMs

**IP Range:** 192.168.56.0/24 (default)

**Use Cases:**
- Lab environments
- Isolated testing
- Security testing
- Learning networking concepts

**Pros:**
✅ Isolated environment  
✅ Safe testing  
✅ Host ↔ VM communication  

**Cons:**
❌ No internet by default  
❌ Cannot access from external network  

**Diagram:**
```mermaid
flowchart LR
    A[Host - 192.168.56.1] <--> B[VM1 - 192.168.56.101]
    A <--> C[VM2 - 192.168.56.102]
    B <--> C
```

**Enable internet (advanced):**
```bash
# On host, enable IP forwarding and NAT
sudo sysctl -w net.ipv4.ip_forward=1
sudo iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
```

---

### 5. Internal Network

**Characteristics:**
- VM-to-VM communication only
- Completely isolated from host and internet
- Custom network name

**Use Cases:**
- Simulating isolated networks
- Security labs
- Multi-tier application testing

**Configuration:**
```
Network → Adapter → Attached to: Internal Network
Name: intnet1
```

---

### Common VirtualBox Network Scenarios

**Scenario 1: Web Server Development**
- Adapter 1: NAT (internet for updates)
- Adapter 2: Bridged or Host-Only (access server from host)

**Scenario 2: Database + Application**
- Both VMs: Internal Network (isolated communication)
- Plus NAT Network (internet access)

**Scenario 3: Multi-tier Application**
- Web: Bridged (public access)
- App: Internal Network (secure backend)
- DB: Internal Network (most secure)

---

## 2️⃣ Linux Networking Basics

Linux networking is controlled through:
- Network interfaces
- IP addressing
- Routing table
- DNS configuration
- Firewall rules

---

### Network Interfaces

**View all interfaces:**
```bash
ip addr
ip a              # Short version
ip link show      # Link layer only
```

**Output explained:**
```
1: lo: <LOOPBACK,UP,LOWER_UP> mtu 65536
    inet 127.0.0.1/8 scope host lo
    
2: eth0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500
    inet 192.168.1.100/24 brd 192.168.1.255 scope global eth0
    inet6 fe80::a00:27ff:fe4d:3b5f/64 scope link
```

**Interface states:**
- `UP` - Interface is active
- `DOWN` - Interface is inactive
- `LOWER_UP` - Physical link detected

---

### Legacy Commands (Still Common)

**ifconfig (deprecated but widely used):**
```bash
ifconfig
ifconfig eth0
```

**Why use `ip` instead of `ifconfig`:**
- More powerful and flexible
- Part of iproute2 (modern)
- Actively maintained
- Better IPv6 support

---

### Manage Network Interfaces

**Bring interface up:**
```bash
sudo ip link set eth0 up
sudo ifconfig eth0 up       # Legacy
```

**Bring interface down:**
```bash
sudo ip link set eth0 down
sudo ifconfig eth0 down      # Legacy
```

**Assign IP address (temporary):**
```bash
sudo ip addr add 192.168.1.100/24 dev eth0
sudo ifconfig eth0 192.168.1.100 netmask 255.255.255.0  # Legacy
```

**Remove IP address:**
```bash
sudo ip addr del 192.168.1.100/24 dev eth0
```

---

### Persistent Network Configuration

**Ubuntu/Debian (netplan):**
```yaml
# /etc/netplan/01-netcfg.yaml
network:
  version: 2
  ethernets:
    eth0:
      dhcp4: true
      
# Or static:
    eth0:
      dhcp4: false
      addresses:
        - 192.168.1.100/24
      gateway4: 192.168.1.1
      nameservers:
        addresses:
          - 8.8.8.8
          - 8.8.4.4
```

**Apply:**
```bash
sudo netplan apply
```

---

**RHEL/CentOS (NetworkManager):**
```ini
# /etc/sysconfig/network-scripts/ifcfg-eth0
TYPE=Ethernet
BOOTPROTO=static
NAME=eth0
DEVICE=eth0
ONBOOT=yes
IPADDR=192.168.1.100
NETMASK=255.255.255.0
GATEWAY=192.168.1.1
DNS1=8.8.8.8
```

**Restart network:**
```bash
sudo systemctl restart NetworkManager
sudo nmcli connection reload
```

---

### Check Connectivity

**Ping (ICMP):**
```bash
ping 8.8.8.8
ping -c 4 google.com       # 4 packets only
ping -i 0.5 192.168.1.1    # 0.5 second interval
```

**Test specific port (TCP):**
```bash
telnet google.com 80
nc -zv google.com 80       # Netcat
curl -I http://google.com  # HTTP
```

**Check gateway:**
```bash
ping $(ip route | grep default | awk '{print $3}')
```

---

### DNS Configuration

**View DNS servers:**
```bash
cat /etc/resolv.conf
```

**Example content:**
```
nameserver 8.8.8.8
nameserver 8.8.4.4
search localdomain
```

**Test DNS resolution:**
```bash
nslookup google.com
dig google.com
host google.com
```

**DNS cache (systemd-resolved):**
```bash
systemd-resolve --status
systemd-resolve --flush-caches
```

---

### Network Configuration Files

| File | Purpose |
|------|---------|
| `/etc/hosts` | Static hostname to IP mapping |
| `/etc/hostname` | System hostname |
| `/etc/resolv.conf` | DNS servers |
| `/etc/nsswitch.conf` | Name service switch |
| `/etc/netplan/*.yaml` | Ubuntu network config |
| `/etc/network/interfaces` | Debian network config (legacy) |
| `/etc/sysconfig/network-scripts/` | RHEL network config |

---

## 3️⃣ DHCP in Linux

DHCP (Dynamic Host Configuration Protocol) automatically assigns:
- IP address
- Subnet mask
- Default gateway
- DNS servers
- Domain name

---

### DHCP Client

**Request/Renew IP (dhclient):**
```bash
sudo dhclient eth0
sudo dhclient -v eth0          # Verbose
```

**Release IP:**
```bash
sudo dhclient -r eth0
```

**Release and renew:**
```bash
sudo dhclient -r eth0 && sudo dhclient eth0
```

---

**Alternative: NetworkManager (nmcli):**
```bash
nmcli connection up eth0
nmcli connection down eth0
nmcli device status
```

---

**Check DHCP lease:**
```bash
cat /var/lib/dhcp/dhclient.leases
```

**Example lease:**
```
lease {
  interface "eth0";
  fixed-address 192.168.1.100;
  option subnet-mask 255.255.255.0;
  option routers 192.168.1.1;
  option domain-name-servers 8.8.8.8, 8.8.4.4;
  renew 2 2026/02/25 10:00:00;
  expire 3 2026/02/26 10:00:00;
}
```

---

### DHCP Server

**Install (ISC DHCP Server):**
```bash
sudo apt install isc-dhcp-server     # Debian/Ubuntu
sudo yum install dhcp                # RHEL/CentOS
```

**Configuration:** `/etc/dhcp/dhcpd.conf`

**Basic example:**
```conf
# Global options
option domain-name "example.com";
option domain-name-servers 8.8.8.8, 8.8.4.4;
default-lease-time 600;
max-lease-time 7200;

# Subnet declaration
subnet 192.168.1.0 netmask 255.255.255.0 {
  range 192.168.1.100 192.168.1.200;
  option routers 192.168.1.1;
  option subnet-mask 255.255.255.0;
  option domain-name-servers 192.168.1.1;
}

# Static IP for specific MAC
host server1 {
  hardware ethernet 08:00:27:4d:3b:5f;
  fixed-address 192.168.1.50;
}
```

**Specify interface:** `/etc/default/isc-dhcp-server`
```
INTERFACESv4="eth0"
```

**Start DHCP server:**
```bash
sudo systemctl start isc-dhcp-server
sudo systemctl enable isc-dhcp-server
sudo systemctl status isc-dhcp-server
```

**View leases:**
```bash
cat /var/lib/dhcp/dhcpd.leases
```

---

### DHCP Troubleshooting

**Check if DHCP server is running:**
```bash
sudo systemctl status isc-dhcp-server
sudo netstat -uln | grep :67      # DHCP port
sudo ss -uln | grep :67
```

**Client not getting IP:**
```bash
# 1. Check interface is up
ip link show eth0

# 2. Try manual DHCP request
sudo dhclient -v eth0

# 3. Check DHCP server logs
sudo journalctl -u isc-dhcp-server -f
sudo tail -f /var/log/syslog | grep dhcp

# 4. Capture DHCP traffic
sudo tcpdump -i eth0 port 67 or port 68
```

---

## 4️⃣ Linux IP Routing

Routing determines where packets go based on destination IP.

### View Routing Table

**Modern command:**
```bash
ip route
ip route show
ip r                # Short version
```

**Example output:**
```
default via 192.168.1.1 dev eth0 proto dhcp metric 100
10.0.0.0/24 via 192.168.1.10 dev eth0
192.168.1.0/24 dev eth0 proto kernel scope link src 192.168.1.100
```

**Explained:**
- `default via 192.168.1.1` - Default gateway
- `dev eth0` - Via interface eth0
- `proto dhcp` - Learned from DHCP
- `metric 100` - Route priority (lower = higher priority)

---

**Legacy command:**
```bash
route -n
netstat -rn
```

---

### Routing Table Entry Types

| Type | Description | Example |
|------|-------------|---------|
| **Default Route** | Catch-all route (0.0.0.0/0) | default via 192.168.1.1 |
| **Network Route** | Specific network | 10.0.0.0/24 via 192.168.1.10 |
| **Host Route** | Single IP | 192.168.2.5 via 192.168.1.10 |
| **Direct Route** | Connected network | 192.168.1.0/24 dev eth0 |

---

### Manage Routes

**Add default gateway:**
```bash
sudo ip route add default via 192.168.1.1
sudo ip route add default via 192.168.1.1 dev eth0
```

**Add static route:**
```bash
sudo ip route add 10.0.0.0/24 via 192.168.1.10
sudo ip route add 172.16.0.0/16 via 192.168.1.20 dev eth0
```

**Add host route:**
```bash
sudo ip route add 192.168.2.5 via 192.168.1.10
```

**Delete route:**
```bash
sudo ip route del 10.0.0.0/24
sudo ip route del default via 192.168.1.1
```

**Replace route:**
```bash
sudo ip route replace default via 192.168.1.254
```

---

### Persistent Static Routes

**Ubuntu/Debian (netplan):**
```yaml
network:
  version: 2
  ethernets:
    eth0:
      addresses:
        - 192.168.1.100/24
      gateway4: 192.168.1.1
      routes:
        - to: 10.0.0.0/24
          via: 192.168.1.10
        - to: 172.16.0.0/16
          via: 192.168.1.20
```

---

**RHEL/CentOS:**
```bash
# /etc/sysconfig/network-scripts/route-eth0
10.0.0.0/24 via 192.168.1.10
172.16.0.0/16 via 192.168.1.20
```

---

### IP Forwarding (Router/NAT)

**What is IP forwarding?**
- Allows Linux to route packets between interfaces
- Required for Linux to act as a router
- Disabled by default (security)

**Check status:**
```bash
sysctl net.ipv4.ip_forward
cat /proc/sys/net/ipv4/ip_forward
# 0 = disabled, 1 = enabled
```

**Enable temporarily:**
```bash
sudo sysctl -w net.ipv4.ip_forward=1
echo 1 | sudo tee /proc/sys/net/ipv4/ip_forward
```

**Enable permanently:**
```bash
# Edit /etc/sysctl.conf
net.ipv4.ip_forward=1

# Apply changes
sudo sysctl -p
```

**Use cases:**
- Linux router
- VPN server
- NAT gateway
- Container networking

---

### Routing Example Scenarios

**Scenario 1: Multi-homed host (2 networks)**
```bash
# eth0: 192.168.1.0/24 (internal)
# eth1: 203.0.113.0/24 (external)

ip route add default via 203.0.113.1 dev eth1
ip route add 192.168.0.0/16 via 192.168.1.1 dev eth0
```

**Scenario 2: VPN routing**
```bash
# Route specific network through VPN
ip route add 10.8.0.0/24 via 10.8.0.1 dev tun0
```

**Scenario 3: Policy-based routing**
```bash
# Different gateway for different source IPs
ip rule add from 192.168.1.0/24 table 100
ip route add default via 192.168.1.1 table 100
```

---

### Routing Flow Diagram

```mermaid
flowchart TB
    A[Packet arrives] --> B{Destination local?}
    B -->|Yes| C[Deliver to local application]
    B -->|No| D{IP forwarding enabled?}
    D -->|No| E[Drop packet]
    D -->|Yes| F{Route in table?}
    F -->|No| G[Drop packet]
    F -->|Yes| H[Forward to next hop]
```

---

## 5️⃣ Network Troubleshooting

Essential tools and techniques for diagnosing network issues.

### Essential Tools

| Tool | Purpose | Example |
|------|---------|---------|
| **ping** | Test connectivity | `ping 8.8.8.8` |
| **traceroute** | Trace packet path | `traceroute google.com` |
| **netstat** | Network connections | `netstat -tuln` |
| **ss** | Socket statistics (modern) | `ss -tuln` |
| **ip** | Network configuration | `ip addr show` |
| **tcpdump** | Packet capture | `tcpdump -i eth0` |
| **nmap** | Port scanning | `nmap -p 80 192.168.1.1` |
| **dig** | DNS lookup | `dig google.com` |
| **nslookup** | DNS lookup | `nslookup google.com` |
| **mtr** | Combined ping+traceroute | `mtr google.com` |
| **iperf** | Bandwidth testing | `iperf -s` (server) |
| **nc** | Netcat (swiss army knife) | `nc -zv host 80` |

---

### Check Listening Ports and Connections

**List all listening ports:**
```bash
sudo ss -tuln
sudo netstat -tuln        # Legacy

# Options:
# -t: TCP
# -u: UDP
# -l: Listening
# -n: Numeric (don't resolve names)
```

**Example output:**
```
State    Recv-Q Send-Q Local Address:Port  Peer Address:Port
LISTEN   0      128    0.0.0.0:22          0.0.0.0:*
LISTEN   0      128    0.0.0.0:80          0.0.0.0:*
LISTEN   0      128    127.0.0.1:3306      0.0.0.0:*
```

**Explained:**
- Port 22: SSH (all interfaces)
- Port 80: HTTP (all interfaces)
- Port 3306: MySQL (localhost only)

---

**Show established connections:**
```bash
ss -tn
ss -tn state established
```

**Show process using port:**
```bash
sudo ss -tlnp | grep :80
sudo lsof -i :80
sudo netstat -tlnp | grep :80
```

---

### Check Specific Port

**Test if port is open:**
```bash
nc -zv 192.168.1.1 80
telnet 192.168.1.1 80
```

**Scan multiple ports:**
```bash
nmap -p 80,443,3306 192.168.1.1
nmap -p 1-1000 192.168.1.1
```

---

### Trace Route

**traceroute (ICMP/UDP):**
```bash
traceroute google.com
traceroute -n google.com          # No DNS resolution
traceroute -I google.com          # Use ICMP
traceroute -T -p 443 google.com   # Use TCP port 443
```

**tracepath (no root required):**
```bash
tracepath google.com
```

**mtr (better than traceroute):**
```bash
mtr google.com
mtr -n google.com                 # Numeric
mtr -r -c 10 google.com          # Report mode, 10 cycles
```

---

### Packet Capture (tcpdump)

**Capture all traffic:**
```bash
sudo tcpdump -i eth0
```

**Capture specific:**
```bash
sudo tcpdump -i eth0 port 80                    # HTTP
sudo tcpdump -i eth0 host 192.168.1.1          # Specific host
sudo tcpdump -i eth0 net 192.168.1.0/24        # Entire network
sudo tcpdump -i eth0 tcp                        # TCP only
```

**Write to file:**
```bash
sudo tcpdump -i eth0 -w capture.pcap
tcpdump -r capture.pcap                         # Read file
```

**Advanced filters:**
```bash
# Capture HTTP GET requests
sudo tcpdump -i eth0 -s 0 -A 'tcp port 80 and (tcp[((tcp[12:1] & 0xf0) >> 2):4] = 0x47455420)'

# Capture SYN packets
sudo tcpdump -i eth0 'tcp[tcpflags] & tcp-syn != 0'

# Capture DHCP
sudo tcpdump -i eth0 port 67 or port 68
```

---

### DNS Troubleshooting

**nslookup:**
```bash
nslookup google.com
nslookup google.com 8.8.8.8      # Use specific DNS
```

**dig (more detailed):**
```bash
dig google.com
dig google.com +short             # Short output
dig google.com @8.8.8.8          # Use specific DNS
dig google.com MX                 # Mail exchange records
dig -x 8.8.8.8                   # Reverse DNS
```

**host:**
```bash
host google.com
host 8.8.8.8                     # Reverse lookup
```

**Check DNS resolution order:**
```bash
cat /etc/nsswitch.conf | grep hosts
# hosts: files dns
# Means check /etc/hosts first, then DNS
```

---

### Check Firewall Rules

**View iptables:**
```bash
sudo iptables -L -n -v
sudo iptables -L INPUT -n -v     # Specific chain
sudo iptables -t nat -L -n -v    # NAT table
```

**Check if firewall is blocking:**
```bash
# Temporarily flush rules (DANGEROUS!)
sudo iptables -F

# Or temporarily allow port
sudo iptables -I INPUT -p tcp --dport 80 -j ACCEPT
```

---

### Bandwidth Testing

**iperf3 (requires server+client):**
```bash
# Server
iperf3 -s

# Client
iperf3 -c server-ip
iperf3 -c server-ip -t 30 -i 1   # 30 second test, 1 second intervals
iperf3 -c server-ip -R            # Reverse (download)
```

---

### Network Troubleshooting Workflow

```
1. Check interface status
   → ip link show eth0

2. Check IP address
   → ip addr show eth0

3. Check routing
   → ip route

4. Ping gateway
   → ping gateway-ip

5. Ping external IP
   → ping 8.8.8.8

6. Check DNS
   → ping google.com
   → dig google.com

7. Check firewall
   → sudo iptables -L -n -v

8. Check service
   → sudo ss -tlnp | grep :80
```

---

## 6️⃣ Linux Firewall & NAT
( too much optional content dont panic :))

Linux firewall controls network traffic based on rules.

### Firewall Options

| Tool | Type | Complexity | Use Case |
|------|------|-----------|----------|
| **iptables** | Low-level | Complex | Traditional, powerful |
| **nftables** | Low-level | Medium | Modern replacement for iptables |
| **firewalld** | High-level | Easy | RHEL/CentOS default |
| **ufw** | High-level | Very easy | Ubuntu default |

---

### iptables Basics

**Tables:**
- **filter** (default): Packet filtering (INPUT, OUTPUT, FORWARD)
- **nat**: Network address translation (PREROUTING, POSTROUTING, OUTPUT)
- **mangle**: Packet alteration
- **raw**: Connection tracking exceptions

**Chains:**
- **INPUT**: Incoming packets to local system
- **OUTPUT**: Outgoing packets from local system
- **FORWARD**: Packets routed through system
- **PREROUTING**: Alter packets before routing
- **POSTROUTING**: Alter packets after routing

---

### iptables Commands

**View rules:**
```bash
sudo iptables -L                              # List all rules
sudo iptables -L -n -v                        # Numeric, verbose
sudo iptables -L INPUT -n --line-numbers      # With line numbers
sudo iptables -t nat -L -n -v                 # NAT table
```

---

**Basic rules:**
```bash
# Allow incoming SSH
sudo iptables -A INPUT -p tcp --dport 22 -j ACCEPT

# Allow incoming HTTP
sudo iptables -A INPUT -p tcp --dport 80 -j ACCEPT

# Allow incoming HTTPS
sudo iptables -A INPUT -p tcp --dport 443 -j ACCEPT

# Allow established connections
sudo iptables -A INPUT -m state --state ESTABLISHED,RELATED -j ACCEPT

# Allow loopback
sudo iptables -A INPUT -i lo -j ACCEPT

# Drop all other incoming
sudo iptables -A INPUT -j DROP
```

---

**Delete rules:**
```bash
# By rule specification
sudo iptables -D INPUT -p tcp --dport 80 -j ACCEPT

# By line number
sudo iptables -D INPUT 3

# Flush all rules
sudo iptables -F
sudo iptables -t nat -F          # Flush NAT table
```

---

**Insert rule at position:**
```bash
sudo iptables -I INPUT 1 -p tcp --dport 22 -j ACCEPT
# Inserts at position 1 (top of chain)
```

---

**Block specific IP:**
```bash
sudo iptables -A INPUT -s 192.168.1.100 -j DROP
```

**Block IP range:**
```bash
sudo iptables -A INPUT -s 192.168.1.0/24 -j DROP
```

---

### Complete iptables Firewall Script

```bash
#!/bin/bash
# Basic firewall script

# Flush existing rules
iptables -F
iptables -X
iptables -t nat -F
iptables -t nat -X

# Default policies
iptables -P INPUT DROP
iptables -P FORWARD DROP
iptables -P OUTPUT ACCEPT

# Allow loopback
iptables -A INPUT -i lo -j ACCEPT

# Allow established connections
iptables -A INPUT -m state --state ESTABLISHED,RELATED -j ACCEPT

# Allow SSH
iptables -A INPUT -p tcp --dport 22 -j ACCEPT

# Allow HTTP/HTTPS
iptables -A INPUT -p tcp --dport 80 -j ACCEPT
iptables -A INPUT -p tcp --dport 443 -j ACCEPT

# Allow ping
iptables -A INPUT -p icmp --icmp-type echo-request -j ACCEPT

# Log dropped packets (optional)
iptables -A INPUT -j LOG --log-prefix "iptables-dropped: "

# Drop everything else
iptables -A INPUT -j DROP
```

---

### NAT (Network Address Translation)

**What is NAT?**
- Translates private IPs to public IP
- Allows multiple devices to share one public IP
- Hides internal network topology

**Types:**
- **SNAT** (Source NAT): Change source IP (outbound)
- **DNAT** (Destination NAT): Change destination IP (inbound, port forwarding)
- **MASQUERADE**: Dynamic SNAT (for dynamic IP addresses)

---

### NAT Configuration

**Enable IP forwarding (required):**
```bash
sudo sysctl -w net.ipv4.ip_forward=1
echo "net.ipv4.ip_forward=1" | sudo tee -a /etc/sysctl.conf
```

---

**MASQUERADE (Share internet):**
```bash
sudo iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
```

**Scenario:**
```
Private network: 192.168.1.0/24 → Internet via Linux router
```

**Complete NAT router:**
```bash
# Enable forwarding
echo 1 > /proc/sys/net/ipv4/ip_forward

# Allow forwarding of established connections
iptables -A FORWARD -m state --state ESTABLISHED,RELATED -j ACCEPT

# Allow forwarding from internal network
iptables -A FORWARD -s 192.168.1.0/24 -j ACCEPT

# MASQUERADE (NAT)
iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
```

---

**SNAT (static public IP):**
```bash
sudo iptables -t nat -A POSTROUTING -o eth0 -j SNAT --to-source 203.0.113.5
```

**Use SNAT when:**
- You have static public IP
- Slightly more efficient than MASQUERADE

---

**DNAT (Port Forwarding):**
```bash
# Forward port 8080 to internal web server
sudo iptables -t nat -A PREROUTING -p tcp --dport 8080 -j DNAT --to-destination 192.168.1.10:80

# Also need to allow forwarding
sudo iptables -A FORWARD -p tcp -d 192.168.1.10 --dport 80 -j ACCEPT
```

**Example:**
```
External: 203.0.113.5:8080 → Internal: 192.168.1.10:80
```

---

### NAT Flow Diagram

```mermaid
flowchart LR
    A[Private Network<br/>192.168.1.0/24] --> B[Linux Router<br/>NAT/MASQUERADE]
    B --> C[Public IP<br/>203.0.113.5]
    C --> D[Internet]
    
    E[Return Traffic] --> C
    C --> B
    B --> A
```

---

### Save and Restore iptables Rules

**Save rules:**
```bash
# Ubuntu/Debian
sudo iptables-save > /etc/iptables/rules.v4
sudo ip6tables-save > /etc/iptables/rules.v6

# RHEL/CentOS
sudo service iptables save
sudo iptables-save > /etc/sysconfig/iptables
```

**Restore rules:**
```bash
sudo iptables-restore < /etc/iptables/rules.v4
```

**Auto-restore on boot (Ubuntu):**
```bash
sudo apt install iptables-persistent
# Automatically saves and restores rules
```

---

### UFW (Uncomplicated Firewall)

**Simple alternative for Ubuntu/Debian.**

**Enable/Disable:**
```bash
sudo ufw enable
sudo ufw disable
sudo ufw status
sudo ufw status verbose
```

**Allow services:**
```bash
sudo ufw allow ssh
sudo ufw allow 22
sudo ufw allow 22/tcp
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
```

**Allow from specific IP:**
```bash
sudo ufw allow from 192.168.1.100
sudo ufw allow from 192.168.1.0/24
sudo ufw allow from 192.168.1.100 to any port 22
```

**Deny:**
```bash
sudo ufw deny 23
sudo ufw deny from 192.168.1.100
```

**Delete rule:**
```bash
sudo ufw status numbered
sudo ufw delete 2              # Delete rule number 2
sudo ufw delete allow 80
```

**Default policies:**
```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
```

**Reset (remove all rules):**
```bash
sudo ufw reset
```

---

### firewalld (RHEL/CentOS)

**Status:**
```bash
sudo firewall-cmd --state
sudo firewall-cmd --list-all
```

**Zones:**
```bash
sudo firewall-cmd --get-zones
sudo firewall-cmd --get-default-zone
sudo firewall-cmd --set-default-zone=public
```

**Allow services:**
```bash
sudo firewall-cmd --add-service=http
sudo firewall-cmd --add-service=https
sudo firewall-cmd --add-port=8080/tcp

# Make permanent
sudo firewall-cmd --add-service=http --permanent
sudo firewall-cmd --reload
```

**Remove:**
```bash
sudo firewall-cmd --remove-service=http
sudo firewall-cmd --remove-port=8080/tcp
```

---

## Interview Key Concepts

### VirtualBox Networking

**Question:** "Explain VirtualBox network modes."

**Answer:**
"VirtualBox provides several network modes:
- **NAT**: VM gets internet via host's NAT, isolated from other VMs
- **Bridged**: VM gets IP from LAN router, acts like real machine
- **Host-Only**: VM communicates only with host, no internet
- **Internal Network**: VMs communicate with each other only, completely isolated

For a web server, I'd use Bridged for direct LAN access, or NAT with port forwarding for internet-only access."

---

### Linux Networking

**Question:** "How do you configure a static IP in Linux?"

**Answer:**
"On Ubuntu with netplan, edit `/etc/netplan/01-netcfg.yaml`:
```yaml
network:
  version: 2
  ethernets:
    eth0:
      addresses:
        - 192.168.1.100/24
      gateway4: 192.168.1.1
      nameservers:
        addresses: [8.8.8.8, 8.8.4.4]
```
Then apply with `sudo netplan apply`.

For RHEL/CentOS, edit `/etc/sysconfig/network-scripts/ifcfg-eth0` with BOOTPROTO=static, IPADDR, NETMASK, GATEWAY."

---

### DHCP

**Question:** "What is DHCP and how does it work?"

**Answer:**
"DHCP automatically assigns IP configuration to clients. 4-step process (DORA):
1. **Discover**: Client broadcasts to find DHCP server
2. **Offer**: Server offers IP address
3. **Request**: Client requests offered IP
4. **Acknowledge**: Server confirms assignment

DHCP assigns IP, subnet mask, gateway, and DNS servers. Leases are time-limited and must be renewed."

---

### Routing

**Question:** "Explain IP routing in Linux."

**Answer:**
"Linux routing table determines packet forwarding. Key concepts:
- **Default route**: Catch-all for non-matched destinations (0.0.0.0/0)
- **Static routes**: Manually configured routes for specific networks
- **Metric**: Route priority (lower = preferred)

View routes with `ip route`. For Linux to route between interfaces, enable IP forwarding: `sysctl -w net.ipv4.ip_forward=1`"

---

### Troubleshooting

**Question:** "How do you troubleshoot network connectivity?"

**Answer:**
"Systematic approach:
1. Check interface status: `ip link show`
2. Check IP configuration: `ip addr`
3. Check routing: `ip route`
4. Ping gateway: `ping <gateway>`
5. Ping external IP: `ping 8.8.8.8`
6. Check DNS: `dig google.com`
7. Check firewall: `sudo iptables -L -n`
8. Check services: `sudo ss -tlnp`

Use `tcpdump` for packet-level debugging and `mtr` for continuous path monitoring."

---

### Firewall & NAT

**Question:** "Explain iptables chains and NAT."

**Answer:**
"iptables has three main chains:
- **INPUT**: Incoming packets to local system
- **OUTPUT**: Outgoing packets from local system
- **FORWARD**: Packets routed through system

NAT (Network Address Translation) translates private IPs to public. MASQUERADE is dynamic SNAT for internet sharing:
```bash
iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
```

Requires IP forwarding enabled. Used in routers, VPN gateways, and cloud NAT gateways."

---

## DevOps Perspective

### Real-World Use Cases

**1. Container Networking (Docker/Kubernetes)**
- Bridge networking (default)
- Host networking (performance)
- Overlay networks (multi-host)
- CNI plugins (Calico, Flannel, Weave)

**2. Cloud VNet Routing**
- Route tables for subnets
- NAT gateways for outbound
- User-defined routes (UDR)
- VPN/ExpressRoute routing

**3. Load Balancer Troubleshooting**
- Health probe failures
- Backend pool connectivity
- NAT rules and port forwarding
- Network security group rules

**4. Reverse Proxy Debugging**
- Nginx upstream health
- HAProxy backend status
- SSL termination issues
- Connection timeouts

**5. Service Mesh (Istio/Linkerd)**
- sidecar proxy networking
- Traffic routing and splitting
- Circuit breaking
- Mutual TLS

---

## Quick Reference Card

```
VIRTUALBOX NETWORKS
===================
NAT               VM → Internet (isolated)
Bridged           VM = real machine on LAN
Host-Only         VM ↔ Host only
Internal          VM ↔ VM only

BASIC COMMANDS
==============
ip addr show                    Show IP addresses
ip link show                    Show interfaces
ip route                        Show routing table
ping 8.8.8.8                    Test connectivity
dig google.com                  DNS lookup

DHCP
====
sudo dhclient eth0              Request IP
sudo dhclient -r eth0           Release IP
cat /var/lib/dhcp/dhclient.leases  View lease

ROUTING
=======
ip route add default via 192.168.1.1
ip route add 10.0.0.0/24 via 192.168.1.10
sysctl -w net.ipv4.ip_forward=1    Enable forwarding

TROUBLESHOOTING
===============
ss -tuln                        Listening ports
lsof -i :80                     Process on port
tcpdump -i eth0 port 80         Capture HTTP
mtr google.com                  Path monitor
traceroute google.com           Trace path

FIREWALL
========
iptables -L -n -v               List rules
iptables -A INPUT -p tcp --dport 80 -j ACCEPT
ufw allow 22                    UFW allow SSH
ufw enable                      Enable UFW

NAT
===
iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
iptables -t nat -A PREROUTING -p tcp --dport 8080 \
  -j DNAT --to-destination 192.168.1.10:80
```

---

## Quick Revision for Interviews

**VirtualBox:**
- NAT (default, internet, isolated)
- Bridged (LAN access, real IP)
- Host-Only (host communication)
- Internal (VM-to-VM only)

**Linux Networking:**
- `ip addr` - show IPs
- `ip route` - routing table
- `ip link` - interfaces
- `/etc/resolv.conf` - DNS

**DHCP:**
- Automatic IP configuration
- DORA process (Discover, Offer, Request, Ack)
- Client: `dhclient`
- Server: ISC DHCP

**Routing:**
- Default route (0.0.0.0/0)
- Static routes for specific networks
- IP forwarding for routing
- Metric determines priority

**Troubleshooting:**
- `ping` - connectivity
- `traceroute`/`mtr` - path
- `ss`/`netstat` - ports
- `tcpdump` - packets
- `dig`/`nslookup` - DNS

**Firewall:**
- iptables: filter, nat, mangle tables
- INPUT, OUTPUT, FORWARD chains
- UFW: simple firewall (Ubuntu)
- firewalld: dynamic firewall (RHEL)

**NAT:**
- MASQUERADE for internet sharing
- SNAT for static public IP
- DNAT for port forwarding
- Requires IP forwarding enabled

**DevOps:**
- Container networking (Docker bridge)
- Kubernetes CNI
- Cloud VNet routing
- Load balancer backends
- NAT gateways

---

**Last Updated:** February 2026  
**Difficulty:** Fundamentals to Advanced  
**Topics:** Networking, Linux, VirtualBox, Firewall, NAT, DevOps