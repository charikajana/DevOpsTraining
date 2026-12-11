# End-to-End Open-Source DevOps Workflow (Repository to Production)

This guide shows the **complete DevOps pipeline** from writing code on a student laptop to deploying and monitoring in **Test & Production** on **Oracle Cloud Always Free** — using **100% Free & Open-Source tools**.

---

## 1. End-to-End DevOps Diagram

```mermaid
flowchart LR
    subgraph LOCAL["1. LOCAL LAPTOP"]
        direction TB
        L1["<b>1. Write Code & AI</b><br/>VSCodium + Antigravity<br/>Git + OpenSSH"]
        L2["<b>2. Test Container</b><br/>Rancher Desktop<br/>DBeaver + Hoppscotch"]
        L1 --> L2
    end

    subgraph GITHUB["2. GITHUB (CI + BUILD)"]
        direction TB
        G1["<b>3. Push & PR</b><br/>dev = Test<br/>main = Prod"]
        G2["<b>4. Job 1: Test & Scan</b><br/>pytest + Ruff + Trivy"]
        G3["<b>5. Job 2: Build & Push</b><br/>Build Docker Image<br/>Push to GHCR (ghcr.io)"]
        G1 --> G2 --> G3
    end

    subgraph CLOUD["3. ORACLE CLOUD (DEPLOY)"]
        direction TB
        C1["<b>6. Provision VM</b><br/>OpenTofu (tofu apply)<br/>Ubuntu + Docker"]
        C2["<b>7. Job 3: TEST Deploy</b><br/>docker pull (Port 8000)<br/>Verify /health"]
        C3{"<b>8. Prod Gate</b><br/>Manual Approval<br/>in GitHub"}
        C4["<b>9. Job 4: PROD Deploy</b><br/>Same GHCR Image<br/>Port 80/443"]
        C1 --> C2 --> C3 -->|Approved| C4
    end

    subgraph OPS["4. MONITOR & ARTIFACTS"]
        direction TB
        O1["<b>10. Live Logs & Alerts</b><br/>Dozzle + Uptime Kuma"]
        O2["<b>11. Rollback Store</b><br/>GHCR (Prev Image Tag)<br/>R00x.sql + pg_dump"]
        O1 --> O2
    end

    L2 -->|git push| G1
    G3 -->|Image Ready in GHCR| C1
    C3 -.->|Failed: Fix Bug| L1
    C4 --> O1
    O2 -.->|Pull Prev Tag| C4

    classDef local fill:#EFF6FF,stroke:#2563EB,stroke-width:2px,color:#0F172A;
    classDef github fill:#F5F3FF,stroke:#7C3AED,stroke-width:2px,color:#0F172A;
    classDef cloud fill:#F0FDFA,stroke:#0D9488,stroke-width:2px,color:#0F172A;
    classDef ops fill:#ECFDF5,stroke:#059669,stroke-width:2px,color:#0F172A;
    classDef warn fill:#FFF1F2,stroke:#E11D48,stroke-width:2px,color:#0F172A;

    class L1,L2 local;
    class G1,G2,G3 github;
    class C1,C2,C3,C4 cloud;
    class O1 ops;
    class O2 warn;
```

*(Standalone diagram file: [devops_end_to_end_workflow.mmd](./devops_end_to_end_workflow.mmd))*

---

## 2. Stage-by-Stage Tools & Clear Explanation

| Stage | What Happens Here | Exact Tools Used | Clear Explanation & Expected Output |
|---|---|---|---|
| **Stage 1: Local Code & AI** | Write code, `Dockerfile`, and manage Master/Sub-Agents | **VSCodium / VS Code**, **Google Antigravity (AGY)**, **Git**, **OpenSSH** | Developers edit code on `feature/*` branches. Extensions (`bierner.markdown-mermaid`, `mermaidchart.vscode-mermaid-chart`) render `.md` & `.mmd` diagrams. |
| **Stage 2: Local Container Test** | Package app & test locally before pushing | **Rancher Desktop (`dockerd`)**, **Docker Compose**, **DBeaver**, **Hoppscotch** | Run `docker build` / `docker compose up` on laptop. Verify DB in **DBeaver** and API `/health` in **Hoppscotch** (`{"status":"ok"}`). |
| **Stage 3: GitHub Repository** | Version control, branching & PR reviews | **GitHub.com** (`feature/*` → `dev` → `main`) | `dev` branch represents **Test**; `main` branch represents **Production** (protected by Pull Request review). |
| **Stage 4: Automated CI** | Run tests, linters & security scans automatically | **GitHub Actions**, **pytest / JUnit**, **Ruff / ESLint**, **Trivy** | Every `git push` or PR triggers `.github/workflows/ci-cd.yml` on GitHub's free runners. Broken code is blocked automatically. |
| **Stage 5: Cloud Infrastructure** | Create Cloud Network, Firewall & Ubuntu VM | **OpenTofu (`tofu`)**, **Oracle Cloud Always Free** *(or AWS/GCP)* | `tofu apply` builds the 6 OCI resources (`VCN`, `IGW`, `Route Table`, `Security List`, `Subnet`, `Ubuntu 24.04 VM`) using global `~/.oci/config`. |
| **Stage 6: Deploy to TEST** | Auto-deploy `dev` branch to Test environment | **GitHub Actions (SSH)**, **Docker Engine**, **Docker Compose** | When `dev` passes CI, GitHub Actions SSHes into the Cloud VM and starts the Test container on **Port `8000`** (`http://<VM_IP>:8000/health`). |
| **Stage 7: Smoke Test & Gate** | Verify Test & approve Production release | **Hoppscotch / `curl`**, **GitHub Environments (`production`)** | QA/Trainer tests the live Test URL, merges PR `dev -> main`, and clicks **Approve and deploy** in GitHub Actions. |
| **Stage 8: Deploy to PROD** | Deploy approved `main` branch to Production | **GitHub Actions (SSH)**, **Docker Engine**, **Traefik / Nginx** | Production container starts on **Port `80` / `443`** (`http://<VM_IP>/health`). *(On 2+ GB RAM VMs, **Coolify** manages this via Web UI).* |
| **Stage 9: Monitor & Cleanup** | Watch logs, uptime alerts & rollback/cleanup | **Dozzle**, **Uptime Kuma**, **`GHCR`**, **`pg_dump`**, **`tofu destroy`** | **Dozzle** shows live logs; **Uptime Kuma** alerts within 60s; rollback App via **`ghcr.io` previous tag** or DB via **`R00x.sql` / `pg_dump`**; `tofu destroy` cleans up lab VMs. |

---

## 3. Where Rollback Artifacts Are Stored (Build vs. DB DDL & DML)

| Rollback Type | Where It Is Stored (100% Free / OSS) | How Rollback Works |
|---|---|---|
| **App Build / Docker Image** | **GitHub Container Registry (`ghcr.io`)** *(or GitHub Releases / Harbor)* | Every CI build pushes a versioned image (`ghcr.io/<user>/app:v1.0.1`, `:v1.0.2`). To rollback, simply run the previous tag (`docker run ... :v1.0.1`) — **no rebuild needed!** |
| **DB Schema (DDL)** | **GitHub Repo** (`docs/db/migrations/V00x__*.sql` & `rollback/R00x__*.sql`) | Run the matching `R00x` rollback script inside `BEGIN; ... COMMIT;` (or use **Flyway / Liquibase**). |
| **DB Data (DML)** | **Pre-Deploy `pg_dump` Backup** (stored in **MinIO** OSS S3 or VM `/backups/`) | Before deploying a DB change to Prod, run `pg_dump` automatically. If DML breaks data, restore the snapshot (`pg_restore` / `psql < backup.sql`). |
