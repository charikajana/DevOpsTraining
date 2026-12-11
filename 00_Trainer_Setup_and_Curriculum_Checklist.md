# Trainer Master Setup & Curriculum Checklist

Use this living checklist to **set up and verify every stage yourself** before teaching students. As we complete each stage together, we will check off `[x]` and generate/polish the matching **`STEP 1, STEP 2...` PPTs and Docs** in parallel.

---

- [x] **End-to-End DevOps Map & Diagram:** [DevOps_End_to_End_Tools_and_Stages.md](./DevOps_End_to_End_Tools_and_Stages.md) + [devops_end_to_end_workflow.mmd](./devops_end_to_end_workflow.mmd)

## Stage 1: Local Workstation & GitHub Setup
### Required Software on Trainer / Student Machine (100% Free & Open Source)
- [ ] **1.1 Git** (`https://git-scm.com/downloads`)
  - Configure identity: `git config --global user.name "Your Name"` & `git config --global user.email "you@example.com"`
  - Verify: `git --version`
- [ ] **1.2 Code Editor & AI**
  - **VSCodium** (`https://vscodium.com`, 100% OSS) or **VS Code** (`https://code.visualstudio.com`)
    - Extension for `.md` files: **Markdown Preview Mermaid Support** (Publisher: *Matt Bierner*, ID: `bierner.markdown-mermaid`)
    - Official Extension for `.mmd` files: **Mermaid Chart** (Publisher: *MermaidChart*, ID: `mermaidchart.vscode-mermaid-chart`)
  - **Google Antigravity (AGY)** (AI IDE / Desktop App for Master & Sub-Agents)
- [ ] **1.3 OpenSSH Client** (Built into Windows 10/11, Mac, Linux — required to connect to AWS/GCP/OCI VMs)
  - Verify: `ssh -V`
- [ ] **1.4 Container Runtime (Local DB & Containers)**
  - **Rancher Desktop** (`https://rancherdesktop.io`, **100% Open Source Apache 2.0**, free for all + includes `docker` & `k3s` Kubernetes) vs. **Docker Desktop** (free for students/personal, paid for large companies). *Recommended: Rancher Desktop on laptop; Docker Engine on Ubuntu Cloud VM.*
  - Verify: `docker --version` and `docker compose version`
- [ ] **1.5 Language Runtimes (For Building & Testing Locally)**
  - **Java 21 LTS (Eclipse Temurin OpenJDK)** (`https://adoptium.net`) + Maven -> verify `java -version`
  - **Node.js 20+ LTS** (`https://nodejs.org`) -> verify `node -v` and `npm -v`
  - **Python 3.11+** (`https://www.python.org`) -> verify `python --version`
- [ ] **1.6 Free Database & API Tools**
  - **DBeaver Community Edition** (`https://dbeaver.io`) — visual PostgreSQL viewer
  - **Hoppscotch** (`https://hoppscotch.io`) — open-source web API tester (no install needed)
- [ ] **1.7 GitHub.com Account & First Repo Test**
  - Create/sign in at `https://github.com`, create a test repo, `git clone`, `git commit`, and `git push`
- [ ] **1.8 Verify Antigravity Master Agent + Sub-Agents** (`AGENTS.md`, `.agents/skills/`)
  - *PPTs / Docs Ready:*
    - [x] [Stage_01_Local_Workstation_and_GitHub_Setup.pptx](./Stage_01_Local_Workstation_and_GitHub_Setup.pptx) (`STEP 1, STEP 2...` format)
    - [x] [03_Phase3_Master_SubAgents.pptx](../03_Phase3_Master_SubAgents.pptx)
    - [x] [AGENTS.md](../AGENTS.md)

---

## Stage 2: Free Tier Cloud VM Setup (Pick 1 Primary + Teach All 3)
- [x] **2.1** Create Free Tier Account & \$1 Billing Alert (**AWS** / **GCP** / **Oracle Cloud**)
- [x] **2.2** Launch Ubuntu 24.04 LTS VM (Verified live via OpenTofu on **Oracle Cloud Always Free** `129.225.68.252`)
- [x] **2.3** Open Firewall Ports (`22` SSH, `80` HTTP, `443` HTTPS, `8000` App)
- [x] **2.4** Connect via SSH (`ssh -i ~/.ssh/id_ed25519 ubuntu@129.225.68.252`) and verify disk/RAM
- [ ] **2.5** Practice Terminate/Delete & verify \$0.00 billing
  - *PPTs Ready (`STEP 1, STEP 2...` format):*
    - [x] [Cloud_01_AWS_EC2_FreeTier_Create_Connect_Destroy.pptx](./Cloud_01_AWS_EC2_FreeTier_Create_Connect_Destroy.pptx)
    - [x] [Cloud_02_GCP_ComputeEngine_FreeTier_Create_Connect_Destroy.pptx](./Cloud_02_GCP_ComputeEngine_FreeTier_Create_Connect_Destroy.pptx)
    - [x] [Cloud_03_OracleCloud_OCI_AlwaysFree_Create_Connect_Destroy.pptx](./Cloud_03_OracleCloud_OCI_AlwaysFree_Create_Connect_Destroy.pptx) (Manual Console VM)
    - [x] [Cloud_04_OracleCloud_OpenTofu_AutoVM_and_Docker.pptx](./Cloud_04_OracleCloud_OpenTofu_AutoVM_and_Docker.pptx) (Automated OpenTofu + Global `~/.oci/config` + Docker)

---

## Stage 3: Docker & Coolify (Open-Source Cloud PaaS on Ubuntu VM)
- [x] **3.1** Install Docker Engine + Docker Compose + 2 GB Swap on Ubuntu VM (`docker 29.1.3` + `compose 2.40.3` verified)
- [ ] **3.2** *(Optional on 2+ GB RAM VM)* Install Coolify (`curl -fsSL https://cdn.coollabs.io/coolify/install.sh | sudo bash`) & open `http://<VM_IP>:8000`
  - *PPT / Doc Ready:*
    - [x] [Stage_03_Docker_and_Coolify_Setup.pptx](./Stage_03_Docker_and_Coolify_Setup.pptx) (`STEP 1`–`STEP 19` + Expected Output)

---

## Stage 4: GitHub → CI/CD → Test & Prod Deployment
- [ ] **4.1** Create sample GitHub repo with `dev` (Test) and `main` (Prod) branches + `Dockerfile` + `/health`
- [ ] **4.2** Connect `github.com` to Coolify (GitHub App)
- [ ] **4.3** Create **TEST** app in Coolify (linked to `dev` branch) & verify `/health` returns `200 OK`
- [ ] **4.4** Create **PROD** app in Coolify (linked to `main` branch) & verify `/health` returns `200 OK`
- [ ] **4.5** Add `.github/workflows/ci-cd.yml` for auto-test on push + auto-deploy to Test + manual approval for Prod
- [ ] **4.6** Practice a **Rollback Drill** in Coolify / GitHub
  - *PPT / Doc Ready:*
    - [x] [Stage_04_GitHub_CICD_Test_Prod_Deploy.pptx](./Stage_04_GitHub_CICD_Test_Prod_Deploy.pptx) (`STEP 1`–`STEP 23` + Expected Output)

---

## Stage 5: Live Logs & Uptime Monitoring (Dozzle + Uptime Kuma)
- [ ] **5.1** Deploy **Dozzle** (1-click in Coolify) & view live Backend/DB logs in browser
- [ ] **5.2** Deploy **Uptime Kuma** (1-click in Coolify) & add `/health` monitors for Test & Prod
- [ ] **5.3** Simulate a container stop -> confirm Uptime Kuma alert -> recover & verify
  - *PPT / Doc To Build in Parallel:*
    - [ ] `DevOps_03_Monitoring_Logs_and_Alerts.pptx` (clean `STEP 1, STEP 2...` format)

---

## Stage 6: Optional Job-Ready Add-Ons (After Stages 1–5 Work!)
- [ ] **6.1** **Ansible** — Automate Ubuntu/Docker/Nginx setup across multiple VMs over SSH
  - [ ] *PPT To Build:* `DevOps_04_Ansible_Automation.pptx` (`STEP 1, STEP 2...`)
- [ ] **6.2** **OpenTofu** (Open-Source Terraform) — Create & destroy Cloud VMs via code
  - [ ] *PPT To Build:* `DevOps_05_OpenTofu_IaC.pptx` (`STEP 1, STEP 2...`)
- [ ] **6.3** **Prometheus + Grafana** (or **K3s** Kubernetes) — Metrics & scaling overview
  - [ ] *PPT To Build:* `DevOps_06_Prometheus_Grafana_and_K3s.pptx` (`STEP 1, STEP 2...`)

---

## Core SDLC & Project Architecture Docs (Already Created for TransTrack Demo)
- [x] [docs/HLD.md](../docs/HLD.md) + [hld_architecture.mmd](../docs/diagrams/hld_architecture.mmd) + [hld_workflow.mmd](../docs/diagrams/hld_workflow.mmd)
- [x] [docs/LLD.md](../docs/LLD.md) + [lld_erd.mmd](../docs/diagrams/lld_erd.mmd) + [lld_sequence.mmd](../docs/diagrams/lld_sequence.mmd) + [lld_state_workflow.mmd](../docs/diagrams/lld_state_workflow.mmd)
- [x] [docs/user-stories/README.md](../docs/user-stories/README.md) (77 Module-wise User Stories across `M01`–`M25`)
- [x] [docs/db/README.md](../docs/db/README.md) (`V001`–`V004` Up Migrations + `R001`–`R004` Rollback Scripts)
