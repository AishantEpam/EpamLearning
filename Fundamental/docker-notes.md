# 🐳 Docker — Complete Study Notes

---

## L1 — Docker Essentials

### Docker Architecture Overview

Docker follows a **client-server architecture**:

- **Docker Client** (`docker` CLI) — sends commands to the daemon via REST API
- **Docker Daemon** (`dockerd`) — builds, runs, and manages containers
- **Docker Registry** — stores and distributes images (e.g., Docker Hub)

```
Client  ──REST API──►  Daemon  ──────►  Registry
                         │
                    ┌────┴────┐
                 Images   Containers
```

---

### Docker Workflow

1. Write a `Dockerfile`
2. Build an image: `docker build -t myapp .`
3. Push to registry: `docker push myapp`
4. Pull on target host: `docker pull myapp`
5. Run a container: `docker run myapp`

---

### Docker Components

#### Docker Infrastructure
| Component | Description |
|-----------|-------------|
| `dockerd` | The daemon process managing containers |
| `containerd` | Container runtime (manages lifecycle) |
| `runc` | Low-level OCI runtime |
| Docker CLI | Command-line interface for users |
| Docker API | REST API for programmatic access |

#### Containers
- Lightweight, isolated processes running on the host kernel
- Share the host OS kernel (unlike VMs)
- Defined by images; runtime state is ephemeral by default

---

### Virtual Machines vs Containers

| Feature | Virtual Machines | Containers |
|--------|------------------|------------|
| OS | Full guest OS per VM | Shares host kernel |
| Boot time | Minutes | Seconds/milliseconds |
| Size | GBs | MBs |
| Isolation | Strong (hypervisor) | Process-level (namespaces) |
| Performance | Overhead from hypervisor | Near-native |
| Use case | Full OS environments | Microservices, apps |

---

### Isolation Technologies: Functional Requirements

#### Namespaces
Provide **isolation** of system resources. Each container gets its own view of:

| Namespace | Isolates |
|-----------|----------|
| `pid` | Process IDs |
| `net` | Network interfaces, routing |
| `mnt` | Filesystem mount points |
| `uts` | Hostname, domain name |
| `ipc` | Inter-process communication |
| `user` | User and group IDs |

#### cgroups (Control Groups)
Provide **resource limiting and accounting**:
- CPU shares and quotas
- Memory limits
- Block I/O throttling
- Network bandwidth (via `tc`)

#### chroot
Changes the apparent root directory (`/`) for a process — the precursor to container filesystem isolation.

---

### Docker Image

- A **read-only template** used to create containers
- Made of **layered filesystems** (Union FS)
- Each instruction in a Dockerfile creates a new layer
- Layers are **cached** and **shared** across images for efficiency

---

### Docker Storage (Graph) Drivers

| Driver | Description |
|--------|-------------|
| **VFS** | Simple, no copy-on-write; each layer is a full copy. Slow, used for testing |
| **AUFS** | Another Union FS; early default on Ubuntu. Not in mainline kernel |
| **overlay2** | Current default. Uses OverlayFS; efficient, fast, widely supported |
| **DeviceMapper** | Block-level thin provisioning. Used in RHEL/CentOS (loop-lvm or direct-lvm) |
| **BTRFS** | B-tree filesystem with native snapshotting and subvolumes |

> ✅ **Recommended**: `overlay2` for most modern Linux systems

---

## L2 — Working with Docker: Hub, Registry & Images

### Docker Hub and Registry

- **Docker Hub** — public registry at `hub.docker.com`
- **Private Registry** — self-hosted via `registry:2` image
- Images are referenced as: `[registry/][namespace/]name[:tag]`

```bash
# Login
docker login

# Push to Hub
docker push username/myimage:tag

# Run a private registry
docker run -d -p 5000:5000 registry:2
```

---

### Docker Services

Used in **Swarm mode** to deploy replicated containers:
```bash
docker service create --replicas 3 -p 80:80 nginx
docker service scale web=5
docker service ls
```

---

### Configuring the Docker Daemon

Config file: `/etc/docker/daemon.json`

```json
{
  "log-driver": "json-file",
  "storage-driver": "overlay2",
  "insecure-registries": ["myregistry:5000"],
  "data-root": "/var/lib/docker"
}
```

Reload: `sudo systemctl reload docker`

---

### Docker Commands for Working with Images

| Command | Description |
|---------|-------------|
| `docker images` | List local images |
| `docker pull <image>` | Download image from registry |
| `docker build -t name .` | Build image from Dockerfile |
| `docker commit <ctr> <img>` | Create image from container |
| `docker rmi <image>` | Remove an image |
| `docker import <file>` | Import from a tarball as image |
| `docker load -i file.tar` | Load image from tar archive |
| `docker save -o file.tar img` | Save image to tar archive |

---

### Image Layers

```
Image = Layer N (your app)
      + Layer N-1 (dependencies)
      + Layer N-2 (base OS)
      + ...
      + Base Layer (scratch/distro)
```

- Each `RUN`, `COPY`, `ADD` creates a new layer
- Layers are **immutable** and **content-addressed** (SHA256)
- `docker history <image>` shows all layers

---

### Working with Dockerfile — Introduction

A `Dockerfile` is a text file with instructions to build an image. Build with:

```bash
docker build -t myapp:1.0 .
```

---

## L3 — Dockerfile Instructions & Running Containers

### Dockerfile Instructions

| Instruction | Description |
|-------------|-------------|
| `FROM` | Base image (must be first instruction) |
| `RUN` | Execute command during build |
| `CMD` | Default command when container starts (can be overridden) |
| `EXPOSE` | Document which port the app listens on |
| `ENV` | Set environment variables |
| `ADD` | Copy files (also supports URLs and auto-extracts tarballs) |
| `COPY` | Copy files/dirs from build context (preferred over ADD) |
| `ENTRYPOINT` | Main executable (not easily overridden) |
| `VOLUME` | Declare a mount point |
| `USER` | Set the user for subsequent instructions |
| `WORKDIR` | Set working directory |
| `ARG` | Build-time variable (not persisted in image) |
| `ONBUILD` | Trigger instruction for child images |
| `STOPSIGNAL` | Signal sent to stop the container |
| `LABEL` | Add metadata as key-value pairs |

---

### ENTRYPOINT vs CMD

| | `ENTRYPOINT` | `CMD` |
|--|--------------|-------|
| Overridable? | Only with `--entrypoint` flag | Yes, by appending args to `docker run` |
| Purpose | Fixed executable | Default arguments |
| Together | CMD becomes default args to ENTRYPOINT | — |

```dockerfile
# Example: ENTRYPOINT as exec, CMD as default args
ENTRYPOINT ["python", "app.py"]
CMD ["--port", "8080"]
# docker run myapp --port 9090  →  overrides CMD only
```

**Shell vs Exec form:**
```dockerfile
# Shell form (runs via /bin/sh -c) — signals don't reach app
RUN apt-get install -y curl

# Exec form (preferred for ENTRYPOINT/CMD) — direct process
ENTRYPOINT ["nginx", "-g", "daemon off;"]
```

---

### .dockerignore

Prevents files from being sent to build context:
```
node_modules
.git
*.log
.env
dist/
```

---

### Tagging

```bash
docker build -t myapp:1.0 .
docker tag myapp:1.0 myregistry.io/myapp:1.0
docker tag myapp:1.0 myapp:latest
```

---

### Base Images

| Base | Description |
|------|-------------|
| `scratch` | Empty image; for static binaries |
| `alpine` | ~5MB minimal Linux |
| `debian`/`ubuntu` | Full OS base |
| `distroless` | No shell/package manager; security-focused |

---

### Multistage Builds

Reduces final image size by separating build and runtime environments:

```dockerfile
# Stage 1: Build
FROM golang:1.21 AS builder
WORKDIR /app
COPY . .
RUN go build -o server .

# Stage 2: Runtime
FROM alpine:3.19
COPY --from=builder /app/server /server
ENTRYPOINT ["/server"]
```

Build with arguments:
```dockerfile
ARG VERSION=1.0
ARG ENV=production
RUN echo "Building version $VERSION for $ENV"
```
```bash
docker build --build-arg VERSION=2.0 --build-arg ENV=staging .
```

---

### Running Containers — Key Flags

| Flag | Description |
|------|-------------|
| `-d` | Detached (background) mode |
| `-p 8080:80` | Map host port 8080 → container port 80 |
| `-P` | Auto-map all EXPOSE'd ports |
| `--restart` | Restart policy: `no`, `always`, `on-failure`, `unless-stopped` |
| `-i` | Interactive (keep STDIN open) |
| `-t` | Allocate pseudo-TTY |
| `--rm` | Remove container after it exits |
| `-v` | Bind mount a volume |
| `-e KEY=VAL` | Set environment variable |
| `--label` | Add metadata label |
| `--log-driver` | Specify logging driver |
| `-u user` | Run as specified user |
| `-w /path` | Set working directory |
| `--entrypoint` | Override ENTRYPOINT |

```bash
docker run -d -p 8080:80 --name web --restart always nginx
docker run -it --rm ubuntu bash
```

---

## L4 — Data Management in Docker

### Bind Mounts

Mount a **host directory** into the container:
```bash
docker run -v /host/path:/container/path nginx
docker run --mount type=bind,source=/host/path,target=/container/path nginx
```
- Host path must exist
- Changes reflected immediately in both directions
- Good for development

---

### Volumes

Managed by Docker; stored in `/var/lib/docker/volumes/`:
```bash
docker volume create mydata
docker run -v mydata:/app/data nginx
docker run --mount type=volume,source=mydata,target=/app/data nginx
```
- Portable, backed up, shared between containers
- **Preferred for production**

Common commands:
```bash
docker volume ls
docker volume inspect mydata
docker volume rm mydata
docker volume prune
```

---

### tmpfs Mounts

Stored in **host memory only** — not persisted to disk:
```bash
docker run --tmpfs /tmp nginx
docker run --mount type=tmpfs,target=/tmp nginx
```
- Useful for sensitive data (secrets, tokens)
- Data lost when container stops

---

### `-v` vs `--mount` Behavior

| Feature | `-v` / `--volume` | `--mount` |
|---------|-------------------|-----------|
| Syntax | Compact | Explicit key-value |
| Creates missing dirs? | Yes (bind mounts) | No — errors if missing |
| Readability | Short | Verbose but clear |
| Preferred | Quick dev use | Production / scripts |

---

## L5 — Networking & Docker Compose

### Log Drivers

| Driver | Description |
|--------|-------------|
| `json-file` | Default; logs stored as JSON on disk |
| `syslog` | Sends to syslog |
| `journald` | systemd journal |
| `fluentd` | Forward to Fluentd |
| `awslogs` | Amazon CloudWatch |
| `splunk` | Splunk HEC |
| `none` | Disables logging |

```bash
docker run --log-driver=syslog --log-opt syslog-address=udp://1.2.3.4:514 nginx
```

---

### Docker Networks

```bash
docker network ls
docker network inspect bridge
docker network create mynet
docker network connect mynet container1
```

---

### Network Drivers

| Driver | Description |
|--------|-------------|
| `bridge` | Default; isolated virtual network on single host |
| `host` | Container shares host network stack (no isolation) |
| `none` | No networking |
| `overlay` | Multi-host networking (Swarm) |
| `macvlan` | Assigns MAC address; appears as physical device |
| `ipvlan` | Similar to macvlan; shares MAC |

---

### User-defined Bridge Network

Better than default bridge — containers can **resolve each other by name**:

```bash
docker network create --driver bridge mybridge
docker run -d --name db --network mybridge postgres
docker run -d --name app --network mybridge myapp
# 'app' can reach 'db' at hostname 'db'
```

---

### Docker Compose

Defines and runs **multi-container applications** via YAML.

#### Docker Compose Commands

| Command | Description |
|---------|-------------|
| `docker compose up` | Create and start services |
| `docker compose up -d` | Detached mode |
| `docker compose down` | Stop and remove containers |
| `docker compose down -v` | Also remove volumes |
| `docker compose ps` | List running services |
| `docker compose logs -f` | Follow logs |
| `docker compose build` | Build/rebuild images |
| `docker compose exec svc cmd` | Run command in running service |
| `docker compose pull` | Pull latest images |
| `docker compose restart` | Restart services |

---

#### Docker Compose File

```yaml
# compose.yaml (v2+ syntax)
services:
  web:
    build: .
    image: myapp:latest
    ports:
      - "8080:80"
    environment:
      - DATABASE_URL=postgres://db:5432/mydb
    depends_on:
      - db
    networks:
      - appnet
    volumes:
      - ./logs:/app/logs
    restart: unless-stopped

  db:
    image: postgres:16
    environment:
      POSTGRES_PASSWORD: secret
    volumes:
      - pgdata:/var/lib/postgresql/data
    networks:
      - appnet

volumes:
  pgdata:

networks:
  appnet:
    driver: bridge
```

---

#### Managing Containers with Docker Compose

```bash
# Scale a service
docker compose up --scale web=3

# Override compose file
docker compose -f compose.yaml -f compose.prod.yaml up

# Run one-off command
docker compose run --rm web python manage.py migrate
```

---

## L6 — Linux Kernel Internals, Security & Cloud-Native

### Linux Kernel Namespaces and Control Groups

Already covered in L1. Additional notes:

**cgroups v2** (unified hierarchy) — modern Linux systems use this by default:
```bash
# Check cgroup version
stat -fc %T /sys/fs/cgroup/
# 'cgroup2fs' = v2, 'tmpfs' = v1
```

**chroot** — used by `docker exec` and early container runtimes:
```bash
chroot /new/root /bin/bash
```

---

### CPU Limits

```bash
# Limit to 50% of one CPU
docker run --cpus="0.5" myapp

# Assign to specific CPUs
docker run --cpuset-cpus="0,1" myapp

# CPU shares (relative weight, default 1024)
docker run --cpu-shares=512 myapp
```

In Compose:
```yaml
services:
  web:
    deploy:
      resources:
        limits:
          cpus: '0.5'
          memory: 512M
```

---

### Docker in Docker (DinD)

**Why?** Run Docker commands inside a CI/CD container (e.g., Jenkins, GitLab Runner).

**How?**

```bash
# Method 1: DinD (true nested Docker)
docker run --privileged docker:dind

# Method 2: Mount host socket (preferred, safer)
docker run -v /var/run/docker.sock:/var/run/docker.sock docker:cli
```

| Method | Isolation | Risk | Use case |
|--------|-----------|------|----------|
| `--privileged` DinD | Full | High (privileged) | True isolation needed |
| Socket mount | Shared host | Medium | Most CI scenarios |

---

### Accessing Docker via Remote API

Docker exposes a REST API:

| Port | Protocol | Description |
|------|----------|-------------|
| `2375` | HTTP (unencrypted) | Development only — **never expose publicly** |
| `2376` | HTTPS (TLS) | Production secure access |

Configure in `/etc/docker/daemon.json`:
```json
{
  "hosts": ["unix:///var/run/docker.sock", "tcp://0.0.0.0:2376"],
  "tls": true,
  "tlscert": "/etc/docker/server-cert.pem",
  "tlskey": "/etc/docker/server-key.pem",
  "tlscacert": "/etc/docker/ca.pem"
}
```

```bash
# Remote access with TLS
docker --tlsverify -H tcp://remote-host:2376 ps
```

---

### Monitoring Containers

#### cAdvisor
Google's container resource usage and performance analysis tool:
```bash
docker run -d \
  --name=cadvisor \
  -p 8080:8080 \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -v /sys:/sys:ro \
  -v /var/lib/docker/:/var/lib/docker:ro \
  gcr.io/cadvisor/cadvisor:latest
```

#### Prometheus
Metrics collection and alerting:
- Scrapes `/metrics` endpoints
- Works with cAdvisor and Node Exporter
- Paired with **Grafana** for visualization

```yaml
# prometheus.yml snippet
scrape_configs:
  - job_name: 'cadvisor'
    static_configs:
      - targets: ['cadvisor:8080']
```

---

### Commands for Monitoring

```bash
# Resource usage (live)
docker stats
docker stats --no-stream

# Inspect container details
docker inspect <container>

# View processes inside container
docker top <container>

# Container events stream
docker events

# Logs
docker logs -f --tail 100 <container>
```

---

### Commands for Cleaning Up

```bash
# Remove stopped containers
docker container prune

# Remove unused images
docker image prune
docker image prune -a        # all unused (not just dangling)

# Remove unused volumes
docker volume prune

# Remove unused networks
docker network prune

# Remove everything unused (nuclear option)
docker system prune -a --volumes

# Check disk usage
docker system df
```

---

### Container Vulnerabilities — Scanning Tools

| Tool | Description |
|------|-------------|
| **Anchore Engine** | Policy-based image analysis and compliance |
| **CoreOS/Clair** | Static vulnerability analysis for containers (basis of Quay.io scanning) |
| **Vuls.io** | Agentless vulnerability scanner for Linux/containers |
| **OpenSCAP** | Security Content Automation Protocol; auditing and remediation |

```bash
# Trivy (modern, popular alternative)
trivy image nginx:latest

# Docker Scout (built-in)
docker scout cves myimage:tag
```

---

## Containerized Application Design Principles

1. **One process per container** — single responsibility
2. **Immutable infrastructure** — rebuild, don't patch
3. **Externalize configuration** — use env vars (12-factor)
4. **Ephemeral containers** — state goes in volumes/external stores
5. **Minimize image size** — fewer packages = smaller attack surface
6. **Run as non-root** — use `USER` in Dockerfile
7. **Use health checks** — `HEALTHCHECK` instruction
8. **Log to stdout/stderr** — let the platform handle log routing
9. **Handle signals gracefully** — catch SIGTERM, drain connections

---

## Cloud-Native Infrastructure

**Cloud-Native** means designing systems to take full advantage of cloud computing:

- **Scalability** — horizontal scaling via orchestration (Kubernetes)
- **Resilience** — self-healing, redundancy, chaos engineering
- **Observability** — metrics, logs, traces (Prometheus, Jaeger, ELK)
- **Automation** — CI/CD pipelines, GitOps
- **Declarative** — desired state managed by control loops

---

## Cloud-Native Application

Characteristics:
- Packaged as **containers**
- Managed by **orchestrators** (Kubernetes, Nomad)
- Communicate via **APIs** (REST, gRPC)
- Uses **managed services** (databases, queues, storage)
- Deployed with **CI/CD** automation
- Designed for **failure** — graceful degradation

---

## Microservices

Breaking applications into **small, independent services**:

| Aspect | Description |
|--------|-------------|
| Deployment | Each service deploys independently |
| Communication | REST, gRPC, message queues (Kafka, RabbitMQ) |
| Data | Each service owns its database |
| Scaling | Scale per service, not whole app |
| Teams | Each service owned by a small team |

**Challenges:** distributed tracing, service discovery, network latency, eventual consistency

---

## The 12-Factor Application

A methodology for building modern, scalable, maintainable SaaS apps:

| Factor | Principle |
|--------|-----------|
| **1. Codebase** | One codebase, many deploys (Git) |
| **2. Dependencies** | Explicitly declare and isolate dependencies |
| **3. Config** | Store config in environment variables |
| **4. Backing services** | Treat as attached resources (DB, cache, queue) |
| **5. Build, Release, Run** | Strictly separate build and run stages |
| **6. Processes** | Execute as stateless, share-nothing processes |
| **7. Port binding** | Export services via port binding |
| **8. Concurrency** | Scale out via process model |
| **9. Disposability** | Fast startup, graceful shutdown |
| **10. Dev/Prod parity** | Keep dev, staging, prod as similar as possible |
| **11. Logs** | Treat logs as event streams (stdout) |
| **12. Admin processes** | Run admin tasks as one-off processes |

---

*Last updated: 2026 · Docker Engine v26+*
