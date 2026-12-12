# Stage 9: Monitoring, Alerts & Rollback Guide

This folder sets up **Dozzle** (live container logs), **Uptime Kuma** (uptime alerts), and **PostgreSQL `pg_dump` backups** from the end-to-end DevOps workflow.

---

## 1. Start Dozzle & Uptime Kuma on Your App VM

1. Open ports **`3001`** (Uptime Kuma) and **`9999`** (Dozzle) in your OCI VCN Security List and Ubuntu `iptables`:
   ```bash
   sudo iptables -I INPUT 1 -p tcp -m multiport --dports 3001,9999 -j ACCEPT
   sudo netfilter-persistent save
   ```
2. Copy `monitoring/docker-compose.yml` to your App VM and start it:
   ```bash
   mkdir -p ~/monitoring && cd ~/monitoring
   # (copy docker-compose.yml here)
   docker compose up -d
   ```

---

## 2. Live Container Logs — Dozzle (`http://<APP_VM_IP>:9999`)
* Open `http://<APP_VM_IP>:9999` in your browser.
* Click any running container (`springboot-test` / `springboot-prod`) to stream live Apache Tomcat & Spring Boot logs in real time without SSH.

---

## 3. Uptime Monitoring — Uptime Kuma (`http://<APP_VM_IP>:3001`)
1. Open `http://<APP_VM_IP>:3001` and create your admin account.
2. Add three monitors (**+ Add New Monitor**):
   - **Test API:** Type `HTTP(s)`, URL `http://localhost:8000/api/health`, Heartbeat `60s`
   - **Prod API:** Type `HTTP(s)`, URL `http://localhost:8080/api/health`, Heartbeat `60s`
   - **DB Server:** Type `TCP Port`, Host `129.225.99.108`, Port `5432`, Heartbeat `60s`
3. Optional: Configure **Notifications** (Email, Slack, Discord, or Telegram) to receive alerts within 60 seconds if any service goes down.

---

## 4. Rollback Procedures

### A. Rollback Application (GHCR Previous Image Tag — No Rebuild Needed)
1. Go to **GitHub → Actions → Deploy Spring Boot WAR Container → Run workflow**.
2. Choose `target_env` (`test` or `prod`).
3. Set `image_tag` to the previous known-good commit SHA (or SemVer tag like `v1.0.0`).
4. Click **Run workflow** — the VM pulls the previous image from `ghcr.io` and restarts in seconds.

### B. Backup & Rollback Database (`pg_dump` / `psql`)
On your **DB VM (`129.225.99.108`)**:
```bash
# Take a pre-deploy backup
PGPASSWORD='<db_password>' ./backup_db.sh

# Restore from a backup if needed
gunzip -c ~/db-backups/appdb_YYYYMMDD_HHMMSS.sql.gz | PGPASSWORD='<db_password>' psql -U app -h localhost -d appdb
```
