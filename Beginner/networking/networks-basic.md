# Networking Core Concepts – Comprehensive Interview Guide

---

## Table of Contents

1. [Network Types](#1-network-types)
2. [Network Topologies](#2-network-topologies)
3. [Network Devices](#3-network-devices)
4. [OSI Model (7 Layers)](#4-osi-model-7-layers)
5. [TCP/IP Model](#5-tcpip-model)
6. [IP Addressing](#6-ip-addressing)
7. [Subnetting & CIDR](#7-subnetting--cidr)
8. [Key Networking Protocols & Ports](#8-key-networking-protocols--ports)
9. [TCP vs UDP – Deep Dive](#9-tcp-vs-udp--deep-dive)
10. [Routing Basics](#10-routing-basics)
11. [ARP – Address Resolution Protocol](#11-arp--address-resolution-protocol)
12. [DNS – Domain Name System](#12-dns--domain-name-system)
13. [DHCP](#13-dhcp)
14. [NAT – Network Address Translation](#14-nat--network-address-translation)
15. [Load Balancing](#15-load-balancing)
16. [Firewalls & Security Groups](#16-firewalls--security-groups)
17. [VPN & Tunneling](#17-vpn--tunneling)
18. [Cloud Networking Concepts](#18-cloud-networking-concepts)
19. [Useful CLI Commands](#19-useful-cli-commands)
20. [Interview Cheat Sheet](#20-interview-cheat-sheet)

---

## 1. Network Types

Networks are classified by their geographic scope and use case.

| Type | Full Name | Scope | Speed | Real-World Example |
|------|-----------|-------|-------|---------------------|
| PAN | Personal Area Network | ~10 m | Low | Bluetooth headset, smartwatch |
| LAN | Local Area Network | Building / floor | High (1–100 Gbps) | Office Ethernet network |
| WLAN | Wireless LAN | Building / campus | Medium–High | Corporate Wi-Fi |
| MAN | Metropolitan Area Network | City-wide | High | Metro fiber ring |
| WAN | Wide Area Network | Country / global | Variable | Internet, MPLS links |
| SAN | Storage Area Network | Data center | Very high | iSCSI, Fibre Channel |
| CAN | Campus Area Network | University / campus | High | Multi-building LAN |

### DevOps / Cloud Mapping

| Network Type | Cloud Equivalent |
|---|---|
| LAN | VNet / VPC (on-prem or cloud) |
| WAN | Internet Gateway, ExpressRoute, Direct Connect |
| WLAN | Wireless access points for endpoints |
| MAN | Regional peering connections |

> **Interview Tip:** Know the scope of each type. The most commonly tested are LAN, WAN, and WLAN. Cloud engineers should also understand VPCs as virtual LANs.

---

## 2. Network Topologies

Topology describes how devices are physically or logically connected.

### 2.1 Bus

All devices share a single backbone cable. A failure in the cable brings down the entire network.

```
Host1 --- Host2 --- Host3 --- Host4
          [Backbone Cable]
```

- ❌ Single point of failure
- ❌ Collisions increase with more devices
- ✅ Simple and cheap
- **Status:** Obsolete – rarely used today

---

### 2.2 Star (Most Common in Modern Networks)

Every device connects to a central switch or hub. The switch manages all communication.

```mermaid
flowchart LR
    H1[Host1] --> SW[Switch/Hub]
    H2[Host2] --> SW
    H3[Host3] --> SW
    H4[Host4] --> SW
    H5[Host5] --> SW
```

- ✅ Easy to add/remove devices
- ✅ Failure of one cable only affects one device
- ❌ Central switch is a single point of failure
- **Used in:** Home networks, office LANs, cloud VNets

---

### 2.3 Ring

Devices form a closed loop. Data travels in one direction around the ring.

```
Host1 → Host2 → Host3 → Host4 → Host1
```

- ✅ Predictable performance
- ❌ A single break stops all communication (unless dual-ring)
- **Used in:** SONET/SDH fiber rings, some industrial networks

---

### 2.4 Mesh

Every device is connected to every other device. Provides maximum redundancy.

```mermaid
flowchart LR
    A --- B
    A --- C
    A --- D
    B --- C
    B --- D
    C --- D
```

- ✅ Extremely fault tolerant
- ✅ Multiple paths for data
- ❌ Expensive – many cables/connections needed
- **Full mesh connections formula:** `n(n-1)/2`
- **Used in:** Kubernetes control plane, BGP internet routing, SD-WAN

---

### 2.5 Hybrid

Combination of two or more topologies. Most real-world networks are hybrid.

**Example:** Star topology at each office floor, connected by a mesh backbone between buildings.

---

### Topology Summary Table

| Topology | Redundancy | Cost | Failure Impact | Use Case |
|----------|-----------|------|----------------|----------|
| Bus | None | Very Low | Total | Legacy |
| Star | Low | Low | Partial | LAN, home |
| Ring | Medium | Medium | Partial–Total | Fiber rings |
| Mesh | High | High | Minimal | Core networks |
| Hybrid | Variable | Variable | Depends | Enterprise |

---

## 3. Network Devices

Understanding what happens at each layer is key for troubleshooting.

| Device | OSI Layer | Function | Key Detail |
|--------|-----------|----------|------------|
| Repeater | Layer 1 | Amplifies signal | No intelligence, just extends range |
| Hub | Layer 1 | Broadcasts to all ports | Causes collisions; replaced by switches |
| Bridge | Layer 2 | Connects two LAN segments | Learns MAC addresses |
| Switch | Layer 2 | MAC-based frame forwarding | Builds MAC table; full-duplex |
| Router | Layer 3 | Routes packets between networks | Uses IP routing table |
| Firewall | Layer 3–7 | Filters traffic based on rules | Stateful or stateless |
| Load Balancer | Layer 4 or 7 | Distributes traffic across servers | L4 = TCP/UDP, L7 = HTTP |
| Gateway | Layer 7 | Protocol translation | Connects different network types |
| Access Point | Layer 1–2 | Wireless connectivity | Connects Wi-Fi to wired LAN |
| Modem | Layer 1 | Modulates/demodulates signal | Connects to ISP |

### How a Switch Builds its MAC Table

```
1. Frame arrives on port 3 from MAC AA:BB:CC
2. Switch records: "AA:BB:CC is on port 3"
3. Looks up destination MAC in table
4. If found → sends only to that port (unicast)
5. If not found → floods to all ports (broadcast)
```

### Cloud Device Mapping

| Physical Device | Azure | AWS | GCP |
|---|---|---|---|
| Router | VNet Gateway | VGW | Cloud Router |
| Firewall | NSG / Azure Firewall | Security Groups / NACL | Firewall Rules |
| Load Balancer | Azure LB / App Gateway | ALB / NLB | Cloud Load Balancing |
| Switch | Virtual Switch (internal) | VPC | VPC |
| NAT Gateway | Azure NAT Gateway | NAT Gateway | Cloud NAT |

> **Interview Tip:** "What's the difference between a switch and a router?" — Switch operates at Layer 2 using MAC addresses within the same network. Router operates at Layer 3 using IP addresses to connect different networks.

---

## 4. OSI Model (7 Layers)

The OSI model is a conceptual framework for understanding how data travels across a network. Data is **encapsulated** going down and **de-encapsulated** going up.

```
┌─────────────────────────────────────────────┐
│  7 – Application   │ HTTP, FTP, SSH, DNS    │
├─────────────────────────────────────────────┤
│  6 – Presentation  │ SSL/TLS, JPEG, ASCII   │
├─────────────────────────────────────────────┤
│  5 – Session       │ NetBIOS, RPC, PPTP     │
├─────────────────────────────────────────────┤
│  4 – Transport     │ TCP, UDP               │
├─────────────────────────────────────────────┤
│  3 – Network       │ IP, ICMP, OSPF, BGP    │
├─────────────────────────────────────────────┤
│  2 – Data Link     │ Ethernet, ARP, Wi-Fi   │
├─────────────────────────────────────────────┤
│  1 – Physical      │ Fiber, Copper, Radio   │
└─────────────────────────────────────────────┘
```

### Layer Details

| # | Layer | PDU (Data Unit) | Key Protocols | DevOps Relevance |
|---|-------|----------------|---------------|-----------------|
| 7 | Application | Data | HTTP, HTTPS, SSH, DNS, SMTP, FTP | App-layer debugging, API calls |
| 6 | Presentation | Data | SSL/TLS, MIME, JPEG, ASCII | Encryption, encoding |
| 5 | Session | Data | NetBIOS, RPC, PPTP | Session management, authentication |
| 4 | Transport | Segment | TCP, UDP, SCTP | Port-based comms, reliability |
| 3 | Network | Packet | IP, ICMP, OSPF, BGP | Routing, IP addressing |
| 2 | Data Link | Frame | Ethernet, Wi-Fi (802.11), ARP | MAC addressing, VLANs |
| 1 | Physical | Bit | Ethernet cable, Fiber, Radio | Hardware, NICs |

### Encapsulation Flow

```
App generates data
  → Transport adds TCP header + port numbers  [Segment]
    → Network adds IP header + source/dest IP  [Packet]
      → Data Link adds MAC header + trailer    [Frame]
        → Physical converts to bits            [Bits]
```

### Memory Aid

**Mnemonic (top to bottom):** "**A**ll **P**eople **S**eem **T**o **N**eed **D**ata **P**rocessing"

> **Interview Tip:** Be ready to place any protocol in its correct OSI layer. Common trick questions include: ARP (Layer 2), ICMP (Layer 3), TLS (Layer 6), and DNS (Layer 7 — but uses UDP at Layer 4).

---

## 5. TCP/IP Model

The practical, 4-layer model that the internet actually uses.

```
┌────────────────────────────────────┐
│  Application  (OSI 7, 6, 5)       │
├────────────────────────────────────┤
│  Transport    (OSI 4)              │
├────────────────────────────────────┤
│  Internet     (OSI 3)              │
├────────────────────────────────────┤
│  Network Access (OSI 2, 1)         │
└────────────────────────────────────┘
```

### OSI vs TCP/IP Mapping

| TCP/IP Layer | OSI Layers | Examples |
|---|---|---|
| Application | 7, 6, 5 | HTTP, SSH, FTP, DNS, SMTP |
| Transport | 4 | TCP, UDP |
| Internet | 3 | IP, ICMP, ARP |
| Network Access | 2, 1 | Ethernet, Wi-Fi, fiber |

> **Interview Tip:** OSI is the teaching model; TCP/IP is the working model. Interviewers may ask you to map between them.

---

## 6. IP Addressing

### IPv4

**Format:** 32-bit address written as 4 octets (dotted-decimal notation)

```
192  .  168  .   1   .  10
 |        |       |      |
Octet1  Octet2  Octet3  Octet4
```

- Range per octet: 0–255
- Total addresses: ~4.3 billion (2³²)

### Public vs. Private IP Addresses

| Type | Routable on Internet? | Assigned By |
|------|----------------------|-------------|
| Public | Yes | ISP / RIR |
| Private | No | You (local network) |

**RFC 1918 Private Ranges:**

| Range | CIDR | Hosts Available | Common Use |
|-------|------|-----------------|-----------|
| 10.0.0.0 – 10.255.255.255 | 10.0.0.0/8 | ~16.7 million | Enterprise, cloud VNets |
| 172.16.0.0 – 172.31.255.255 | 172.16.0.0/12 | ~1 million | Mid-size networks |
| 192.168.0.0 – 192.168.255.255 | 192.168.0.0/16 | ~65,000 | Home/small office |

**Special Addresses:**

| Address | Purpose |
|---------|---------|
| 127.0.0.1 | Loopback (localhost) |
| 0.0.0.0 | Unspecified / default route |
| 255.255.255.255 | Broadcast (all hosts) |
| 169.254.x.x | APIPA (auto-assigned when no DHCP) |

### IPv6

**Format:** 128-bit address written as 8 groups of 4 hex digits

```
2001:0db8:85a3:0000:0000:8a2e:0370:7334
```

- Can be compressed: `2001:db8:85a3::8a2e:370:7334`
- Total addresses: 2¹²⁸ (~340 undecillion)
- **No NAT needed** — enough addresses for every device
- Cloud VMs often get both IPv4 and IPv6 addresses

> **Interview Tip:** Know the private IPv4 ranges by heart — 10, 172.16, 192.168. These come up constantly in cloud and DevOps interviews.

---

## 7. Subnetting & CIDR

### Subnet Mask

Defines which part of an IP address is the **network** portion and which is the **host** portion.

```
IP Address:   192.168.1.10
Subnet Mask:  255.255.255.0
               |         |
           Network     Host
```

| Subnet Mask | CIDR | Network Bits | Host Bits | Usable Hosts |
|-------------|------|-------------|-----------|--------------|
| 255.0.0.0 | /8 | 8 | 24 | 16,777,214 |
| 255.255.0.0 | /16 | 16 | 16 | 65,534 |
| 255.255.255.0 | /24 | 24 | 8 | 254 |
| 255.255.255.128 | /25 | 25 | 7 | 126 |
| 255.255.255.192 | /26 | 26 | 6 | 62 |
| 255.255.255.224 | /27 | 27 | 5 | 30 |
| 255.255.255.240 | /28 | 28 | 4 | 14 |
| 255.255.255.252 | /30 | 30 | 2 | 2 (point-to-point links) |

> **Usable hosts = 2^(host bits) – 2** (subtract network address and broadcast address)

### CIDR Notation

Classless Inter-Domain Routing allows flexible allocation of IP blocks.

```
192.168.1.0/24

                ↑
        24 bits are network,
        8 bits are hosts
        → supports 254 hosts
```

### Subnetting Example

**Divide 192.168.1.0/24 into 4 equal subnets:**

| Subnet | Network Address | Range | Broadcast | Hosts |
|--------|----------------|-------|-----------|-------|
| 1 | 192.168.1.0/26 | .1–.62 | .63 | 62 |
| 2 | 192.168.1.64/26 | .65–.126 | .127 | 62 |
| 3 | 192.168.1.128/26 | .129–.190 | .191 | 62 |
| 4 | 192.168.1.192/26 | .193–.254 | .255 | 62 |

### How to Calculate Subnets Quickly

1. Identify the CIDR prefix: `/26`
2. Host bits = `32 - 26 = 6`
3. Hosts per subnet = `2^6 - 2 = 62`
4. Number of subnets from /24 = `2^(26-24) = 4`
5. Block size = `256 / 4 = 64`

> **Interview Tip:** Practice CIDR math. Common questions: "How many hosts fit in a /27?" (30). "What CIDR covers 10.0.0.0 to 10.0.0.255?" (/24).

---

## 8. Key Networking Protocols & Ports

### Essential Ports to Memorize

| Protocol | Port | Transport | Purpose |
|----------|------|-----------|---------|
| HTTP | 80 | TCP | Unencrypted web |
| HTTPS | 443 | TCP | Encrypted web (TLS) |
| SSH | 22 | TCP | Secure remote shell |
| DNS | 53 | UDP (TCP for zone transfers) | Name resolution |
| DHCP | 67 (server), 68 (client) | UDP | IP assignment |
| FTP | 21 (control), 20 (data) | TCP | File transfer |
| SMTP | 25 | TCP | Email sending |
| SMTPS | 587 | TCP | Secure email |
| IMAP | 143 | TCP | Email retrieval |
| IMAPS | 993 | TCP | Secure email retrieval |
| POP3 | 110 | TCP | Email retrieval |
| Telnet | 23 | TCP | Unencrypted remote (avoid!) |
| RDP | 3389 | TCP | Windows remote desktop |
| MySQL | 3306 | TCP | MySQL database |
| PostgreSQL | 5432 | TCP | PostgreSQL database |
| Redis | 6379 | TCP | Redis cache |
| MongoDB | 27017 | TCP | MongoDB database |
| Kubernetes API | 6443 | TCP | K8s API server |
| etcd | 2379–2380 | TCP | K8s cluster store |
| NTP | 123 | UDP | Time sync |
| SNMP | 161 | UDP | Network monitoring |
| LDAP | 389 | TCP | Directory services |
| LDAPS | 636 | TCP | Secure directory |

### ICMP (Internet Control Message Protocol)

ICMP is used for error reporting and diagnostics. It operates at Layer 3 and has no ports.

| ICMP Type | Name | Use |
|-----------|------|-----|
| 0 | Echo Reply | `ping` response |
| 3 | Destination Unreachable | Host/port not reachable |
| 8 | Echo Request | `ping` request |
| 11 | Time Exceeded | TTL expired (used by `traceroute`) |

---

## 9. TCP vs UDP – Deep Dive

### TCP (Transmission Control Protocol)

TCP provides **reliable, ordered, error-checked** delivery through a connection-oriented session.

**Three-Way Handshake (Connection Setup):**

```
Client          Server
  |── SYN ──────→ |   "Can we talk?"
  |← SYN-ACK ───  |   "Yes, ready!"
  |── ACK ──────→ |   "Great, let's go"
  |                |
  [Connection Established]
```

**Four-Way Termination:**

```
Client          Server
  |── FIN ──────→ |   "I'm done sending"
  |← ACK ───────  |   "Got it"
  |← FIN ───────  |   "I'm done too"
  |── ACK ──────→ |   "Acknowledged"
```

**TCP Features:**

- Sequence numbers track data order
- ACKs confirm receipt
- Retransmission on packet loss
- Flow control (sliding window)
- Congestion control

### UDP (User Datagram Protocol)

UDP is **connectionless and stateless** — fire and forget.

```
Client          Server
  |── Data ─────→ |   (no handshake, no confirmation)
  |── Data ─────→ |
  |── Data ─────→ |
```

### Comparison Table

| Feature | TCP | UDP |
|---------|-----|-----|
| Connection | Connection-oriented | Connectionless |
| Reliability | Guaranteed delivery | No guarantee |
| Ordering | Guaranteed in-order | No ordering |
| Error checking | Yes (retransmit) | Checksum only |
| Speed | Slower | Faster |
| Overhead | High | Low |
| Header size | 20–60 bytes | 8 bytes |
| Flow control | Yes | No |
| Use case | HTTP, SSH, FTP, email | DNS, VoIP, video, gaming |

### When to Use Which

| Use TCP when... | Use UDP when... |
|----------------|-----------------|
| Data must arrive completely | Speed is more important than completeness |
| Order matters (file download) | Some packet loss is tolerable (video call) |
| Reliability > performance | Low latency is critical |
| HTTP, database connections | DNS queries, live streaming |

> **Interview Tip:** "Why does DNS use UDP?" — Because queries are small (fit in one packet), and speed matters more than reliability. If a UDP DNS query fails, the client just retries.

---

## 10. Routing Basics

### How Routing Works

A router maintains a **routing table** — a list of known networks and where to send traffic for each.

```
Destination      Gateway          Interface    Metric
192.168.1.0/24   0.0.0.0          eth0         100     ← directly connected
10.0.0.0/8       192.168.1.1      eth0         110
0.0.0.0/0        192.168.1.1      eth0         100     ← default route
```

**Reading the table:** When a packet arrives, the router finds the most specific matching route (longest prefix match).

### Default Gateway

The default gateway is where traffic goes when no specific route matches.

```
Packet to 8.8.8.8
→ No specific route found
→ Use default route (0.0.0.0/0)
→ Forward to gateway: 192.168.1.1
```

### Static vs. Dynamic Routing

| Type | How routes are added | Pros | Cons |
|------|---------------------|------|------|
| Static | Manually by admin | Predictable, secure | Doesn't scale |
| Dynamic | Routing protocols | Auto-adapts | Complex |

### Routing Protocols

| Protocol | Type | Use Case | Metric |
|----------|------|----------|--------|
| OSPF | Link-state, interior | Enterprise LANs | Cost (bandwidth) |
| EIGRP | Hybrid, interior | Cisco networks | Composite |
| BGP | Path-vector, exterior | Internet routing | AS path |
| RIP | Distance-vector | Small networks | Hop count |

**BGP is the backbone of the internet** — every ISP uses BGP to exchange routes.

### Useful Commands

```bash
# View routing table (Linux)
ip route
ip route show table main

# Add a static route
ip route add 10.0.0.0/8 via 192.168.1.1

# View routing table (legacy)
route -n

# Trace path to a host
traceroute google.com        # Linux/Mac
tracert google.com           # Windows

# Test connectivity
ping 8.8.8.8
ping -c 4 google.com

# Check which interface would be used
ip route get 8.8.8.8
```

---

## 11. ARP – Address Resolution Protocol

ARP maps an **IP address to a MAC address** within a local network segment.

### Why ARP is Needed

Ethernet frames use MAC addresses, but applications use IP addresses. ARP bridges this gap.

### ARP Resolution Process

```
Host A wants to send to 192.168.1.20

1. Host A checks ARP cache → not found
2. Host A broadcasts: "Who has 192.168.1.20? Tell 192.168.1.10"
3. Host B (192.168.1.20) responds: "192.168.1.20 is at AA:BB:CC:DD:EE:FF"
4. Host A caches: 192.168.1.20 → AA:BB:CC:DD:EE:FF
5. Host A builds Ethernet frame with that MAC
```

```mermaid
flowchart LR
    A[Host A\n192.168.1.10] -->|ARP Broadcast: Who has .20?| SW[Switch]
    SW -->|Flood to all ports| B[Host B\n192.168.1.20]
    B -->|ARP Reply: .20 is at AA:BB:CC| A
```

### ARP Cache

ARP entries are cached to avoid repeated broadcasts.

```bash
# View ARP cache (Linux)
ip neigh
arp -n

# Flush ARP cache
ip neigh flush all

# Add a static ARP entry
arp -s 192.168.1.20 aa:bb:cc:dd:ee:ff
```

**ARP cache entry states:**

| State | Meaning |
|-------|---------|
| REACHABLE | Recently confirmed |
| STALE | Not recently confirmed, but not expired |
| FAILED | Resolution failed |
| PERMANENT | Manually added static entry |

### Gratuitous ARP

A device sends an ARP reply without being asked — used to:
- Announce its IP/MAC to the network
- Detect IP conflicts
- Update caches after a MAC change (e.g., failover)

### ARP Spoofing (Security)

An attacker sends fake ARP replies to redirect traffic through them (man-in-the-middle). Mitigated with **Dynamic ARP Inspection (DAI)** on managed switches.

---

## 12. DNS – Domain Name System

DNS translates human-readable domain names into IP addresses.

### DNS Hierarchy

```
                    Root (.)
                   /    |    \
             .com    .org    .net
            /    \
       google   amazon
       /    \
     www    mail
```

### DNS Resolution Flow

```mermaid
flowchart LR
    C[Client] -->|1. Query: google.com| R[Recursive Resolver\n ISP/8.8.8.8]
    R -->|2. Where is .com?| Root[Root Nameserver]
    Root -->|3. Ask .com TLD| R
    R -->|4. Where is google.com?| TLD[.com TLD Server]
    TLD -->|5. Ask Google's NS| R
    R -->|6. What is google.com?| Auth[Authoritative NS\ngoogle.com]
    Auth -->|7. 142.250.x.x| R
    R -->|8. 142.250.x.x + TTL| C
```

**Caching:** Each answer includes a TTL (Time To Live). Results are cached to reduce lookups.

### DNS Record Types

| Record | Purpose | Example |
|--------|---------|---------|
| A | IPv4 address | `google.com → 142.250.80.46` |
| AAAA | IPv6 address | `google.com → 2607:f8b0::` |
| CNAME | Alias to another name | `www → google.com` |
| MX | Mail server | `@ → mail.google.com` |
| NS | Nameserver | Delegates DNS authority |
| TXT | Arbitrary text | SPF, DKIM records |
| PTR | Reverse DNS (IP → name) | `142.250.x.x → google.com` |
| SOA | Start of Authority | Zone info, serial number |
| SRV | Service location | `_http._tcp → host:port` |

### DNS Commands

```bash
# Basic lookup
nslookup google.com
dig google.com

# Query specific record type
dig google.com MX
dig google.com A
dig -x 8.8.8.8          # Reverse DNS

# Query specific DNS server
dig @8.8.8.8 google.com

# Trace DNS delegation
dig +trace google.com

# Short answer only
dig +short google.com
```

### DNS in DevOps

- **Service discovery:** Kubernetes uses CoreDNS internally
- **Health-based routing:** DNS failover (Route 53, Azure Traffic Manager)
- **GeoDNS:** Route users to nearest region
- **Split-horizon DNS:** Different answers inside vs. outside the network

> **Interview Tip:** "What happens when you type a URL in a browser?" This question often covers DNS, TCP handshake, HTTP, TLS — it spans the full OSI model. Practice this end-to-end story.

---

## 13. DHCP

Dynamic Host Configuration Protocol automatically assigns IP configuration to devices.

### What DHCP Provides

- IP address
- Subnet mask
- Default gateway
- DNS server(s)
- Lease duration

### DHCP Process (DORA)

```
Client          Server
  |── DISCOVER → |   Broadcast: "Anyone have an IP for me?"
  |← OFFER ───  |   "Here's 192.168.1.50, valid for 24h"
  |── REQUEST → |   "I'd like to accept 192.168.1.50"
  |← ACK ──────  |   "Confirmed, it's yours"
```

**D**iscover → **O**ffer → **R**equest → **A**cknowledge

### DHCP Relay Agent

When the DHCP server is on a different subnet, a relay agent (usually the router) forwards DHCP broadcasts across subnets.

### Cloud DHCP

In cloud environments (AWS, Azure, GCP), DHCP is handled automatically by the platform. You configure address pools in subnets and the cloud DHCP service assigns IPs.

---

## 14. NAT – Network Address Translation

NAT allows devices with private IPs to communicate over the internet by translating addresses at the router/gateway.

### Why NAT Exists

IPv4 has ~4.3 billion addresses — not enough for every device. NAT lets thousands of devices share a single public IP.

### Types of NAT

| Type | Full Name | Direction | Description |
|------|-----------|-----------|-------------|
| SNAT | Source NAT | Outbound | Changes source IP to public IP |
| DNAT | Destination NAT | Inbound | Changes dest IP to private IP (port forwarding) |
| PAT | Port Address Translation | Both | Also called NAT overload; maps ports too |
| 1:1 NAT | Static NAT | Both | Maps one private IP to one public IP |

### SNAT Flow (Outbound)

```
Private Host       NAT Router         Internet
192.168.1.10:4521 → [translates to] → 203.0.113.1:41000 → 8.8.8.8:53

Return path:
8.8.8.8:53 → 203.0.113.1:41000 → [translates back] → 192.168.1.10:4521
```

The router maintains a **NAT table** to track which internal host sent which request.

### DNAT Flow (Inbound / Port Forwarding)

```
Internet User → 203.0.113.1:80
NAT Router:     203.0.113.1:80 → 192.168.1.50:80   (web server)
```

### Cloud NAT Equivalents

| Cloud | Outbound (SNAT) | Inbound (DNAT) |
|-------|----------------|----------------|
| AWS | NAT Gateway | Elastic IP + Security Group |
| Azure | Azure NAT Gateway | Load Balancer inbound rules |
| GCP | Cloud NAT | External IP + Firewall |

> **Interview Tip:** Know the difference between SNAT (outbound) and DNAT (inbound). In Kubernetes, `kube-proxy` uses DNAT rules (via iptables) to route traffic to pods.

---

## 15. Load Balancing

Load balancers distribute incoming traffic across multiple backend servers to ensure availability and scalability.

### Layer 4 vs. Layer 7 Load Balancing

| Feature | L4 (Transport) | L7 (Application) |
|---------|---------------|-----------------|
| Operates on | TCP/UDP | HTTP/HTTPS |
| Sees | IP, port | Headers, URLs, cookies |
| Routing based on | IP+port | Path, host, header |
| Speed | Faster | Slightly slower |
| SSL termination | No | Yes |
| Use case | General TCP | Web apps, microservices |

### Load Balancing Algorithms

| Algorithm | How it works | Best for |
|-----------|-------------|----------|
| Round Robin | Send to each server in order | Equal-capacity servers |
| Weighted Round Robin | More traffic to higher-weight servers | Unequal capacity |
| Least Connections | Send to server with fewest active connections | Variable request duration |
| IP Hash | Hash source IP to pick server | Session stickiness |
| Random | Pick random server | Simple, equal capacity |
| Resource Based | Pick server based on CPU/RAM | Dynamic workloads |

### Health Checks

Load balancers continuously probe backends:

```
LB → GET /health → Server
Server → 200 OK → LB  (healthy, include in rotation)
Server → 500 Error → LB  (remove from rotation)
Server → timeout → LB  (remove from rotation)
```

### Cloud Load Balancers

| Cloud | L4 LB | L7 LB |
|-------|-------|-------|
| AWS | NLB (Network LB) | ALB (Application LB) |
| Azure | Azure Load Balancer | Application Gateway |
| GCP | TCP/UDP LB | HTTP(S) LB |
| K8s | Service type=LoadBalancer | Ingress Controller |

### Kubernetes Load Balancing

```
External Traffic → LoadBalancer Service (cloud LB)
                 → NodePort
                 → ClusterIP Service
                 → Pod (selected by label)
```

---

## 16. Firewalls & Security Groups

### Stateful vs. Stateless Firewalls

| Type | How it works | Example |
|------|-------------|---------|
| Stateless | Inspects each packet independently against rules | ACLs, NACLs |
| Stateful | Tracks connection state; return traffic auto-allowed | Security Groups, iptables |

### Stateful Firewall (Connection Tracking)

```
Outbound Rule: Allow TCP 443 to 0.0.0.0/0

Client → [SYN] → Firewall → Internet
Client ← [SYN-ACK] ← Firewall ← Internet   ← allowed automatically (connection tracked)
Client → [ACK] → Firewall → Internet
```

### iptables (Linux)

```bash
# View rules
iptables -L -n -v

# Allow SSH
iptables -A INPUT -p tcp --dport 22 -j ACCEPT

# Allow established connections
iptables -A INPUT -m state --state ESTABLISHED,RELATED -j ACCEPT

# Block an IP
iptables -A INPUT -s 192.168.1.100 -j DROP

# Default deny
iptables -P INPUT DROP
```

### Cloud Firewall Concepts

| Cloud | Per-Instance Firewall | Subnet/Network-level |
|-------|-----------------------|---------------------|
| AWS | Security Groups (stateful) | NACLs (stateless) |
| Azure | NSGs (stateful) | Applied to NIC or Subnet |
| GCP | Firewall Rules (stateful) | Applied at VPC level |

> **Interview Tip:** "What's the difference between Security Groups and NACLs in AWS?" — SGs are stateful and attached to instances; NACLs are stateless and attached to subnets. NACLs process rules in order; SGs evaluate all rules together.

---

## 17. VPN & Tunneling

### VPN (Virtual Private Network)

VPN creates an encrypted tunnel over a public network, making remote traffic appear as if it's on the private network.

### Types of VPN

| Type | Use Case | Example |
|------|---------|---------|
| Site-to-Site VPN | Connect two office networks | Office A ↔ Office B |
| Remote Access VPN | Individual users connecting remotely | WFH employee |
| Client VPN | Managed client-based VPN | AWS Client VPN |

### VPN Protocols

| Protocol | Port | Notes |
|----------|------|-------|
| OpenVPN | 1194 UDP / 443 TCP | Open source, highly configurable |
| WireGuard | 51820 UDP | Modern, fast, simple |
| IPsec/IKEv2 | 500, 4500 UDP | Widely supported, enterprise |
| SSTP | 443 TCP | Windows-native, uses HTTPS port |
| L2TP/IPsec | 1701 UDP | Older, common |

### IPsec VPN Phases

```
Phase 1 (IKE SA): Authenticate peers, agree on encryption
Phase 2 (IPsec SA): Negotiate tunnel parameters, begin data transfer
```

### Tunneling Protocols

| Protocol | Use Case |
|----------|---------|
| GRE | Generic encapsulation, no encryption |
| VXLAN | L2 over L3, used in cloud/SDN |
| IPIP | IP-in-IP tunneling |
| WireGuard | Modern encrypted tunnel |

### Cloud VPN

```
On-Premises Network ←→ [VPN Gateway] ←→ Internet ←→ [Cloud VPN Gateway] ←→ Cloud VNet/VPC
```

---

## 18. Cloud Networking Concepts

### VPC / VNet Architecture

```
VPC (Virtual Private Cloud)
├── Region
│   ├── Availability Zone A
│   │   ├── Public Subnet (10.0.1.0/24)  → Internet Gateway → Internet
│   │   └── Private Subnet (10.0.2.0/24) → NAT Gateway → Internet
│   └── Availability Zone B
│       ├── Public Subnet (10.0.3.0/24)
│       └── Private Subnet (10.0.4.0/24)
```

### VPC Peering

Connects two VPCs so they can communicate privately (no internet).

```
VPC A (10.0.0.0/16) ←→ [Peering Connection] ←→ VPC B (10.1.0.0/16)
```

- ❌ Non-transitive: VPC A ↔ B and B ↔ C does NOT allow A ↔ C
- ✅ Low latency, no bandwidth bottleneck

### Transit Gateway / Hub-and-Spoke

Enables transitive routing between many VPCs through a central hub.

```
VPC A ──┐
VPC B ──┤── Transit Gateway ── On-Premises (via VPN or Direct Connect)
VPC C ──┘
```

### Ingress vs. Egress

| Direction | Meaning | Example |
|-----------|---------|---------|
| Ingress | Traffic coming IN to a resource | User → Web Server |
| Egress | Traffic going OUT from a resource | Server → Database |

### Cloud DNS

| Cloud | Service | Feature |
|-------|---------|---------|
| AWS | Route 53 | GeoDNS, health routing, private zones |
| Azure | Azure DNS | Private DNS, Alias records |
| GCP | Cloud DNS | Global anycast |

### Service Mesh

A service mesh (like Istio, Linkerd) handles service-to-service communication within a cluster:
- Mutual TLS (mTLS) between services
- Traffic management (retries, timeouts, circuit breaking)
- Observability (distributed tracing)

---

## 19. Useful CLI Commands

### Network Interface Information

```bash
ip addr                         # Show all interfaces and IPs
ip addr show eth0               # Specific interface
ip link show                    # Interface status (up/down)
ifconfig                        # Legacy alternative
```

### Routing

```bash
ip route                        # Show routing table
ip route get 8.8.8.8            # Which route would be used
ip route add 10.0.0.0/8 via 192.168.1.1   # Add route
ip route del 10.0.0.0/8                   # Delete route
```

### Connectivity Testing

```bash
ping 8.8.8.8                    # Basic connectivity
ping -c 4 -i 0.5 google.com     # 4 pings, 0.5s interval
traceroute google.com           # Trace path (Linux/Mac)
tracert google.com              # Windows
mtr google.com                  # Real-time traceroute
curl -v https://google.com      # HTTP connectivity + headers
wget --spider https://google.com
```

### DNS

```bash
dig google.com                  # DNS lookup
dig google.com A                # IPv4 record
dig google.com MX               # Mail records
dig +trace google.com           # Full resolution chain
nslookup google.com             # Windows-friendly
cat /etc/resolv.conf            # Configured DNS servers
```

### ARP

```bash
ip neigh                        # ARP cache
arp -n                          # Legacy ARP table
ip neigh flush all              # Clear ARP cache
```

### Port & Connection Inspection

```bash
ss -tuln                        # All listening ports
ss -tnp                         # Active connections + process
netstat -tuln                   # Legacy alternative
lsof -i :80                     # What's using port 80
nc -zv host 443                 # Test if port is open
telnet host 443                 # Quick port test
```

### Packet Capture

```bash
tcpdump -i eth0                         # Capture on interface
tcpdump -i eth0 port 80                 # Filter by port
tcpdump -i eth0 host 8.8.8.8            # Filter by host
tcpdump -i eth0 -w capture.pcap         # Save to file
tcpdump -r capture.pcap                 # Read saved file
```

### Firewall (iptables / nftables)

```bash
iptables -L -n -v               # List all rules
iptables -L INPUT -n            # Input chain only
iptables-save                   # Export rules
nft list ruleset                # nftables equivalent
```

---

## 20. Interview Cheat Sheet

### Core Concepts Quick Reference

| Topic | Key Answer |
|-------|-----------|
| Network types | PAN < LAN < MAN < WAN |
| Most common topology | Star |
| Switch vs. Router | Switch = L2 (MAC), Router = L3 (IP) |
| TCP vs. UDP | TCP = reliable, UDP = fast |
| OSI Layer for IP | Layer 3 – Network |
| OSI Layer for TCP | Layer 4 – Transport |
| OSI Layer for HTTP | Layer 7 – Application |
| OSI Layer for Ethernet | Layer 2 – Data Link |
| Private IP ranges | 10/8, 172.16/12, 192.168/16 |
| Hosts in /24 | 254 |
| Hosts in /27 | 30 |
| Default route | 0.0.0.0/0 |
| SNAT vs. DNAT | SNAT = outbound, DNAT = inbound |
| DNS record types | A, AAAA, CNAME, MX, NS, TXT, PTR |
| ARP maps | IP → MAC |
| DHCP gives | IP, mask, gateway, DNS |

### Common Interview Questions & Answers

**Q: What happens when you type `google.com` in a browser?**

1. OS checks local `hosts` file
2. OS queries configured DNS resolver
3. DNS resolver recursively resolves `google.com` → IP
4. OS initiates TCP three-way handshake to IP:443
5. TLS handshake (certificate validation, key exchange)
6. Browser sends HTTP GET request
7. Server responds with HTML
8. Browser parses HTML, fetches CSS/JS, renders page

**Q: What is the difference between HTTP and HTTPS?**

HTTP is unencrypted (port 80). HTTPS adds TLS encryption (port 443) — data is encrypted in transit, and the server's identity is verified via a certificate.

**Q: What is a VLAN?**

A Virtual LAN logically segments a physical switch into multiple isolated broadcast domains. Traffic between VLANs requires a router (inter-VLAN routing).

**Q: What is the difference between a public and private IP?**

Private IPs (10/8, 172.16/12, 192.168/16) are used within local networks and are not routable on the internet. Public IPs are globally routable and assigned by ISPs.

**Q: Why would a server show as reachable by ping but not by SSH?**

- SSH port 22 may be blocked by firewall
- SSH service may not be running
- SSH may be listening on a different port
- The route to port 22 differs from ICMP path (unlikely)

**Q: What is BGP?**

Border Gateway Protocol — the routing protocol that connects autonomous systems (ISPs, cloud providers) on the internet. It's a path-vector protocol that makes routing decisions based on policies and AS path length.

### DevOps Interview Focus Areas

```
☑ TCP three-way handshake
☑ OSI layer placement of key protocols
☑ Private IP ranges and CIDR math
☑ DNS resolution process
☑ NAT (SNAT vs DNAT)
☑ Load balancing (L4 vs L7)
☑ Stateful vs stateless firewalls
☑ VPC/Subnet design
☑ What happens when you browse to a URL
☑ Kubernetes networking basics (ClusterIP, NodePort, LoadBalancer)
```

---

