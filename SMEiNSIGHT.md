# SMEiNSIGHT
*Lessons from my Subject Matter Expert*

---

## 1. Scaling — Horizontal vs Vertical

### Vertical Scaling (Scale Up)
Adding more power to an **existing** machine — more CPU, RAM, or storage.

- **Example:** Upgrading a server from 8GB RAM to 64GB RAM
- **Used when:** Your app can't be distributed easily (monolithic apps, legacy databases)
- **Limit:** There's a hardware ceiling — you can only go so big

### Horizontal Scaling (Scale Out)
Adding **more machines** to share the load rather than making one machine bigger.

- **Example:** Going from 1 web server to 10 web servers behind a load balancer
- **Used when:** Traffic is unpredictable, cloud-native apps, microservices
- **Limit:** Requires your app to support distributed architecture

### Key Differences

| | Vertical | Horizontal |
|---|---|---|
| Approach | Bigger machine | More machines |
| Cost | Expensive hardware | Cheaper commodity servers |
| Downtime | Usually needs restart | No downtime (add nodes live) |
| Limit | Hardware ceiling | Near-unlimited |
| Complexity | Simple | Requires load balancing, sync |

> **Rule of thumb:** Vertical scaling is quick and simple but hits a wall. Horizontal scaling is the standard for modern, high-availability systems.

---

## 2. Data Replication

**Replication** is copying data across multiple servers so no single server holds the only copy — improving **fault tolerance** and **availability**.

### How it works
- A **primary** server handles writes
- Changes are continuously synced to one or more **replica** servers
- Replicas can serve reads, reducing load on the primary

### What if a server goes down during replication?

**If a replica goes down:**
- Replication pauses for that node
- The primary keeps a log of changes (binary log / WAL)
- When the replica comes back up, it **catches up** from where it left off
- No data loss — it just re-syncs the missed window

**If the primary goes down:**
- A replica is **promoted** to become the new primary (failover)
- This can be automatic (with tools like Patroni, MHA) or manual
- There's a small risk of data loss if writes hadn't been synced yet — this is called **replication lag**
- To minimize this: use **synchronous replication** (primary waits for replica to confirm before acknowledging the write)

> **Sync vs Async replication:** Synchronous = zero data loss, slower. Asynchronous = faster, small risk of data loss on failure.

---

## 3. Load Balancer

### What is it?
A load balancer sits **in front of your servers** and distributes incoming traffic across them so no single server is overwhelmed.

```
Client → Load Balancer → Server 1
                       → Server 2
                       → Server 3
```

### Where is it used?
- Web applications with multiple backend servers
- APIs handling high request volumes
- Databases with multiple read replicas
- Microservices routing traffic between services

### How does it work?
The load balancer uses an algorithm to decide which server gets the next request:

| Algorithm | How it works |
|---|---|
| **Round Robin** | Requests go to each server in turn |
| **Least Connections** | Sends to the server with fewest active connections |
| **IP Hash** | Same client always hits the same server |
| **Weighted** | Servers with more capacity get more traffic |

It also runs **health checks** — if a server stops responding, the load balancer stops sending traffic to it automatically.

---

## 4. What if the Load Balancer Goes Down?

This is the classic **single point of failure** problem. If your one load balancer dies, everything behind it becomes unreachable.

### Solutions

**Active-Passive (Failover):**
- Two load balancers — one active, one on standby
- If the active one fails, the passive one takes over using a **floating/virtual IP**
- Tools: Keepalived, HAProxy + VRRP

**Active-Active:**
- Both load balancers handle traffic simultaneously
- DNS round-robin or an upstream router splits traffic between them
- If one fails, the other absorbs all traffic

**Cloud-managed LBs:**
- AWS ALB/ELB, GCP Load Balancer, Azure LB are managed services
- The cloud provider handles HA and redundancy for you — no single node to fail

> **Bottom line:** A load balancer solves server failures, but you need **redundant load balancers** to avoid trading one single point of failure for another.

---

*Notes from SME sessions — keep updating as you learn more.*
