<p align="center">
  <img src="https://capsule-render.vercel.app/api?type=waving&color=0:FF9900,45:2563EB,100:6D28D9&height=190&section=header&text=AWS%20ALB%20Path%20Routing&fontSize=40&fontColor=ffffff&animation=fadeIn" alt="AWS ALB Path Routing Banner" />
</p>

<p align="center">
  <img src="https://img.shields.io/badge/AWS-Application%20Load%20Balancer-FF9900?style=for-the-badge&logo=amazon-aws&logoColor=white" alt="AWS ALB" />
  <img src="https://img.shields.io/badge/EC2-3%20Ubuntu%20Servers-2563EB?style=for-the-badge" alt="3 EC2 Servers" />
  <img src="https://img.shields.io/badge/Apache2-Path%20Based%20Routing-6D28D9?style=for-the-badge&logo=apache&logoColor=white" alt="Apache2" />
  <img src="https://img.shields.io/badge/Project-03-16A34A?style=for-the-badge" alt="Project 03" />
</p>

# Project 03 (AWS): ALB Path-Based Routing with 3 EC2 Servers

## Project Story

In this project, students build a real **ALB path-based routing setup**.

One public ALB DNS will route users to different EC2 servers based on the URL path:

| URL path | Goes to | Page shown |
|---|---|---|
| `/home` | EC2-1 | Home page |
| `/recharge` | EC2-2 | Recharge page |
| `/register` | EC2-3 | Register page |

Final output:

```text
http://<ALB-DNS>/home      -> Home server
http://<ALB-DNS>/recharge  -> Recharge server
http://<ALB-DNS>/register  -> Register server
```

---

## Project Snapshot

| Area | Details |
|---|---|
| Cloud | AWS |
| Service | Application Load Balancer |
| Compute | 3 Ubuntu EC2 instances |
| Web Server | Apache2 on each EC2 |
| Routing Type | Path-based routing |
| Final Output | One ALB DNS routes `/home`, `/recharge`, and `/register` |

---

## Agenda (What we will build)
1. Create **3 Ubuntu EC2 instances**:
   - Home server
   - Recharge server
   - Register server
2. Deploy a different page on each EC2 using separate scripts:
   - `deploy-home-server.sh`
   - `deploy-recharge-server.sh`
   - `deploy-register-server.sh`
3. Create an **Application Load Balancer (ALB)**.
4. Create **3 Target Groups** and attach one EC2 to each group.
5. Configure ALB path rules:
   - `/home` → Home target group
   - `/recharge` → Recharge target group
   - `/register` → Register target group
6. Access using the ALB DNS name:
   - `http://<ALB-DNS>/home`
   - `http://<ALB-DNS>/recharge`
   - `http://<ALB-DNS>/register`

---

## End of Project (What you achieve)
- You understand how ALB forwards traffic based on URL path.
- You can run multiple EC2 servers behind one public ALB.
- You can route users to different applications using one DNS endpoint.

---

## Architecture

### High-Level ALB Routing Architecture

```mermaid
%%{init: {"theme": "base", "themeVariables": {"primaryColor": "#efe7ff", "primaryBorderColor": "#6d28d9", "lineColor": "#2563eb", "fontFamily": "Inter, Arial", "tertiaryColor": "#fef3c7"}}}%%
flowchart LR
  classDef user fill:#ffffff,stroke:#111827,stroke-width:1.5px,color:#111827;
  classDef alb fill:#efe7ff,stroke:#6d28d9,stroke-width:2px,color:#111827;
  classDef tg fill:#fef3c7,stroke:#f59e0b,stroke-width:2px,color:#111827;
  classDef ec2 fill:#e0f2fe,stroke:#0284c7,stroke-width:2px,color:#111827;
  classDef app fill:#dcfce7,stroke:#16a34a,stroke-width:2px,color:#111827;

  User["User / Browser"]
  ALB["Application Load Balancer"]

  User -->|/home| ALB
  User -->|/recharge| ALB
  User -->|/register| ALB

  ALB -->|Path rule /home| TGHome["Target Group home-tg"]
  ALB -->|Path rule /recharge| TGRecharge["Target Group recharge-tg"]
  ALB -->|Path rule /register| TGRegister["Target Group register-tg"]

  TGHome --> EC2Home["EC2-1 Home Server"]
  TGRecharge --> EC2Recharge["EC2-2 Recharge Server"]
  TGRegister --> EC2Register["EC2-3 Register Server"]

  EC2Home --> HomePage["Home Page"]
  EC2Recharge --> RechargePage["Recharge Page"]
  EC2Register --> RegisterPage["Register Page"]

  class User user
  class ALB alb
  class TGHome,TGRecharge,TGRegister tg
  class EC2Home,EC2Recharge,EC2Register ec2
  class HomePage,RechargePage,RegisterPage app
```

### Request Flow

```mermaid
sequenceDiagram
  autonumber
  participant U as User Browser
  participant A as ALB DNS
  participant H as Home EC2
  participant R as Recharge EC2
  participant G as Register EC2

  U->>A: GET /home
  A->>H: Forward to home-tg
  H-->>U: Home page response

  U->>A: GET /recharge
  A->>R: Forward to recharge-tg
  R-->>U: Recharge page response

  U->>A: GET /register
  A->>G: Forward to register-tg
  G-->>U: Register page response
```

### What Each EC2 Runs

| EC2 instance | Script | Apache path created | Health check |
|---|---|---|---|
| `home-server` | `deploy-home-server.sh` | `/home` | `/home` |
| `recharge-server` | `deploy-recharge-server.sh` | `/recharge` | `/recharge` |
| `register-server` | `deploy-register-server.sh` | `/register` | `/register` |

---

## SECTION 1: Launch 3 EC2 Instances

Create 3 Ubuntu EC2 instances:

| Instance name | Purpose | Script to run |
|---|---|---|
| `home-server` | Handles `/home` | `deploy-home-server.sh` |
| `recharge-server` | Handles `/recharge` | `deploy-recharge-server.sh` |
| `register-server` | Handles `/register` | `deploy-register-server.sh` |

Recommended Security Group for EC2:
- Inbound `SSH 22` from **My IP**
- Inbound `HTTP 80` from **ALB Security Group**  
  For beginner testing, you can temporarily allow `HTTP 80` from `Anywhere`, but ALB SG is better.

---

## SECTION 2: Deploy Code on Each EC2

Connect to each EC2 and clone the same repo.

Important:
- On `home-server`, run only `deploy-home-server.sh`
- On `recharge-server`, run only `deploy-recharge-server.sh`
- On `register-server`, run only `deploy-register-server.sh`

Yes, each EC2 runs its own individual `.sh` file because each server should show a different page.

### On EC2-1: Home server
```bash
mkdir -p albapp
cd albapp

git clone https://github.com/devopsmate7/ALB-end-end-project-.git .
chmod +x ./deploy-home-server.sh
./deploy-home-server.sh
```

### On EC2-2: Recharge server
```bash
mkdir -p albapp
cd albapp

git clone https://github.com/devopsmate7/ALB-end-end-project-.git .
chmod +x ./deploy-recharge-server.sh
./deploy-recharge-server.sh
```

### On EC2-3: Register server
```bash
mkdir -p albapp
cd albapp

git clone https://github.com/devopsmate7/ALB-end-end-project-.git .
chmod +x ./deploy-register-server.sh
./deploy-register-server.sh
```

Each script installs Apache2 and creates the required path page:
- Home server serves `/home`
- Recharge server serves `/recharge`
- Register server serves `/register`

---

## SECTION 3: Create Target Groups

Go to EC2 Console → **Target Groups** → Create 3 target groups:

| Target group | Protocol | Port | Health check path | Register target |
|---|---|---:|---|---|
| `home-tg` | HTTP | 80 | `/home` | `home-server` |
| `recharge-tg` | HTTP | 80 | `/recharge` | `recharge-server` |
| `register-tg` | HTTP | 80 | `/register` | `register-server` |

### Register EC2 targets
After creating each target group:
1. Open the target group
2. Click **Targets**
3. Click **Register targets**
4. Select the correct EC2 instance
5. Keep port `80`
6. Click **Include as pending below**
7. Click **Register pending targets**

Mapping:
- `home-tg` → register only `home-server`
- `recharge-tg` → register only `recharge-server`
- `register-tg` → register only `register-server`

Wait until each target group shows **Healthy**.

---

## SECTION 4: Create Application Load Balancer

1. EC2 Console → **Load Balancers**
2. Create **Application Load Balancer**
3. Scheme: **Internet-facing**
4. Listener: `HTTP : 80`
5. Select at least **2 public subnets**
6. Security Group for ALB:
   - Inbound `HTTP 80` from `Anywhere`
7. Default action:
   - Forward to `home-tg` or return a fixed response

At this stage, ALB exists, but path routing is not complete until we attach target groups using listener rules.

---

## SECTION 5: Add ALB Listener Rules

Open your ALB → **Listeners and rules** → HTTP:80 → Add rules:

| Path condition | Forward to |
|---|---|
| `/home` | `home-tg` |
| `/recharge` | `recharge-tg` |
| `/register` | `register-tg` |

Default action can forward to `home-tg` or return a simple fixed response.

This is the step where the target groups are attached to the ALB routing flow:
- ALB receives `/home` and forwards to `home-tg`
- ALB receives `/recharge` and forwards to `recharge-tg`
- ALB receives `/register` and forwards to `register-tg`

---

## SECTION 6: Test in Browser

Copy your ALB DNS name and test:

```text
http://<ALB-DNS>/home
http://<ALB-DNS>/recharge
http://<ALB-DNS>/register
```

Expected output:
- `/home` shows Home server page
- `/recharge` shows Recharge server page
- `/register` shows Register server page

Final output: one ALB DNS routes users to 3 different EC2 servers based on URL path.

---

## Cleanup (avoid charges)
Delete in this order:
1. ALB
2. Target Groups
3. EC2 instances

