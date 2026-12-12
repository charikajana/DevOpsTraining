# Stage 9: 2-VM Monitoring, Alerts & Rollback Guide

This setup distributes your stack across **2 Oracle Cloud VMs** so monitoring remains independent of the application server:

| VM | Services Running | Public URLs |
|---|---|---|
| **VM 1 — App & Gateway** (`129.225.83.114`) | **Nginx** (Port `80`) + **WebApp-1** + **WebApp-2** + **Dozzle** (`/logs/`) | `http://129.225.83.114/login`<br>`http://129.225.83.114/logs/` |
| **VM 2 — DB & Monitoring** (`129.225.99.108`) | **PostgreSQL 16** (Port `5432`) + **Uptime Kuma** (Port `3001`) + `pg_dump` | `http://129.225.99.108:3001` |

---

## 1. Live Container Logs on VM 1 — Dozzle
* Deployed automatically by `.github/workflows/deploy-app.yml` behind Nginx.
* Open **`http://129.225.83.114/logs/`** in your browser to stream live logs for `nginx`, `webapp-1`, and `webapp-2`.

---

## 2. External Uptime Monitoring on VM 2 — Uptime Kuma
Because Uptime Kuma runs on **VM 2**, it stays online and alerts you even if **VM 1** crashes.

1. Open port `3001` in VM 2's OCI Security List and `iptables`, then install Docker + start Uptime Kuma on VM 2 (`129.225.99.108`):
   ```bash
   sudo iptables -I INPUT 1 -p tcp --dport 3001 -j ACCEPT
   sudo netfilter-persistent save
   mkdir -p ~/monitoring && cd ~/monitoring
   # copy monitoring/docker-compose.yml here, then:
   docker compose up -d
   ```
2. Open **`http://129.225.99.108:3001`**, create your admin account, and add monitors:
   - **WebApp via Nginx:** `HTTP(s)` → `http://129.225.83.114/api/health` (60s)
   - **Login Page:** `HTTP(s)` → `http://129.225.83.114/login` (60s)
   - **PostgreSQL:** `TCP Port` → `localhost` / `129.225.99.108` port `5432` (60s)

---

## 3. Rollback Procedures

### A. Rollback Application (GHCR Previous Image Tag — No Rebuild Needed)
1. Go to **GitHub → Actions → Deploy Spring Boot WAR Container → Run workflow**.
2. Set `image_tag` to the previous known-good commit SHA or SemVer tag.
3. Click **Run workflow** — Nginx load-balances across the rolled-back `webapp-1` & `webapp-2` containers.

### B. Backup & Rollback Database (`pg_dump` / `psql`)
On **VM 2 (`129.225.99.108`)**:
```bash
PGPASSWORD='<db_password>' ./backup_db.sh
# Restore if needed:
gunzip -c ~/db-backups/appdb_YYYYMMDD_HHMMSS.sql.gz | PGPASSWORD='<db_password>' psql -U app -h localhost -d appdb
```
