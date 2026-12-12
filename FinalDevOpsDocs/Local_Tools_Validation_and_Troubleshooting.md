# Local Tools Validation & Troubleshooting Guide (Stage 2)

Use this checklist to install, validate, and troubleshoot **Rancher Desktop**, **DBeaver Community**, and **Hoppscotch** on Windows for local Spring Boot & container testing.

---

## 1. Quick Winget Install Reference (Verified Package IDs)

Run these in PowerShell if any tool is not yet installed:

```powershell
winget install --id SUSE.RancherDesktop
winget install --id DBeaver.DBeaver.Community
winget install --id hoppscotch.Hoppscotch
```

---

## 2. Rancher Desktop — Validation & Troubleshooting

### Pre-Check in UI
1. Open **Rancher Desktop**.
2. Go to **Preferences → Container Engine** and ensure **`dockerd (moby)`** is selected (not `containerd`).
3. Wait until the status indicator shows **Running**.

### Validation Commands
```powershell
docker version
docker compose version
docker run --rm hello-world
```

**Expected Result:**
- `docker version` prints both **Client** (`windows/amd64`) and **Server** (`linux/amd64`) sections.
- `docker run --rm hello-world` prints `Hello from Docker!`.

### Troubleshooting (Issues Observed & Fixes)

| Error Message | Cause | Fix |
|---|---|---|
| `failed to connect to the docker API at npipe:////./pipe/dockerDesktopLinuxEngine` | Docker CLI context is still set to `desktop-linux` from an old Docker Desktop config. | Run `docker context ls`, then switch to `default`:<br>`docker context use default` |
| `context "rancher-desktop": context not found` | Rancher Desktop is using the `default` context (`npipe:////./pipe/docker_engine`). | Run `docker context use default` instead of `rancher-desktop`. |
| `open //./pipe/docker_engine: The system cannot find the file specified` | Rancher Desktop is not running, still starting up, or set to `containerd`. | Start Rancher Desktop, wait for **Running**, and select **`dockerd (moby)`** under Preferences → Container Engine. |
| WSL 2 startup error | WSL 2 kernel/distro needs an update. | Open PowerShell as Administrator, run `wsl --update`, and restart Rancher Desktop. |

---

## 3. Local PostgreSQL Container — Validation & Troubleshooting

### Start PostgreSQL Container
```powershell
docker run -d --name local-pg `
  -e POSTGRES_USER=app `
  -e POSTGRES_PASSWORD=secret `
  -e POSTGRES_DB=appdb `
  -p 5432:5432 `
  postgres:16-alpine
```

### Validation Commands
```powershell
docker ps
docker logs local-pg --tail 20
```

**Expected Result:**
- `docker ps` shows `local-pg` with status `Up` and port `0.0.0.0:5432->5432/tcp`.
- Logs end with `database system is ready to accept connections`.

### Troubleshooting
- **Port `5432` already allocated:** A local Windows PostgreSQL service is already using port `5432`. Either stop that Windows service (`services.msc`) or map a different host port (e.g., `-p 5433:5432`).
- **Container name `/local-pg` already in use:** Run `docker rm -f local-pg` or start the existing one with `docker start local-pg`.

---

## 4. DBeaver Community — Validation & Troubleshooting

### Validation Steps
1. Open **DBeaver** → click **New Database Connection (`+`)** (top-left).
2. Select **PostgreSQL** → **Next**.
3. Enter connection details:
   - **Host:** `localhost`
   - **Port:** `5432`
   - **Database:** `appdb`
   - **Username:** `app`
   - **Password:** `secret`
4. Click **Test Connection...** (click **Download** if prompted for the JDBC driver).
5. Click **Finish**, open a **New SQL Editor** (`Ctrl + ]`), and run (`Ctrl + Enter`):
   ```sql
   SELECT 1 AS ok, version();
   ```

**Expected Result:**
- **Test Connection** shows a green checkmark (`Connected`).
- SQL query returns `ok = 1` and the PostgreSQL version string.

### Troubleshooting

| Error Message | Cause | Fix |
|---|---|---|
| `Connection to localhost:5432 refused` | `local-pg` container is stopped or Rancher Desktop is not running. | Run `docker ps` to verify `local-pg` is `Up`. Start it with `docker start local-pg` if stopped. |
| Driver download fails | Offline or corporate proxy blocking Maven Central. | Check internet connection or configure proxy in **Window → Preferences → Connections → Drivers**. |
| `password authentication failed for user "app"` | Credentials don't match container env vars. | Check `POSTGRES_USER` / `POSTGRES_PASSWORD` used in `docker run` (and ensure no local Windows Postgres is intercepting port `5432`). |

---

## 5. Hoppscotch — Validation & Troubleshooting

### Validation Steps
1. Open **Hoppscotch Desktop** (recommended over the web app for `localhost` testing).
2. Open a new tab (`+`), set method to **`GET`**, URL to `https://httpbin.org/get`, and click **Send**.
3. Once your Spring Boot app is running locally, test:
   - **`GET`** `http://localhost:8080/actuator/health` (or your `/api/...` endpoint)
   - **`POST`** with **Body** → Content Type: `application/json`

**Expected Result:**
- Green **`200 OK`** (or `201 Created`) status badge with formatted JSON response.

### Troubleshooting

| Issue | Cause | Fix |
|---|---|---|
| `Could not send request` / Network Error on `localhost:8080` | Spring Boot app is not running or using a different port. | Confirm Spring Boot started cleanly (`netstat -ano | findstr 8080`). |
| CORS error when testing `localhost` | Using the browser version (`hoppscotch.io`) without the browser extension. | Use **Hoppscotch Desktop App** instead. |
| `415 Unsupported Media Type` from Spring Boot | Request body Content-Type is not set to JSON. | In the **Body** tab, set Content Type to **`application/json`**. |

---

## 6. Final End-to-End Sign-Off Checklist

- [ ] `docker version` shows both **Client** and **Server** (`Context: default`)
- [ ] `docker run --rm hello-world` prints `Hello from Docker!`
- [ ] `local-pg` container is `Up` on port `5432`
- [ ] **DBeaver** connects to `localhost:5432/appdb` and `SELECT 1 AS ok;` succeeds
- [ ] **Hoppscotch Desktop** returns `200 OK` on `https://httpbin.org/get` and your Spring Boot `localhost:8080` endpoint
- [ ] Data sent via **Hoppscotch `POST`** is visible in **DBeaver**
