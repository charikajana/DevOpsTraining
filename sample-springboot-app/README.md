# Sample Spring Boot App (Local DevOps Test)

This project lets you test **Rancher Desktop + DBeaver + Hoppscotch** together with a Spring Boot 3.4 (Java 21) REST API + PostgreSQL database.

## 1. Start the Stack (Rancher Desktop)

*(If you still have the earlier `local-pg` test container running on port 5432, stop it first with `docker rm -f local-pg`.)*

```powershell
cd c:\Chari_Local\DevOpsTraining\sample-springboot-app
docker compose up --build -d
```

Check that both containers are running:
```powershell
docker ps
docker logs -f springboot-app
```

## 2. Test API in Hoppscotch Desktop

1. **Health Check (`GET`):**
   - URL: `http://localhost:8080/api/health`
   - Expected: `200 OK` -> `{"status":"ok","service":"sample-springboot-app","userCount":0}`

2. **Create a User (`POST`):**
   - URL: `http://localhost:8080/api/users`
   - Body (`application/json`):
     ```json
     {
       "name": "Asha Kumar",
       "email": "asha@example.com",
       "role": "DEVOPS_TRAINEE"
     }
     ```
   - Expected: `201 Created`

3. **List Users (`GET`):**
   - URL: `http://localhost:8080/api/users`
   - Expected: `200 OK` with the created user JSON array.

## 3. Verify Data in DBeaver

1. Connect DBeaver to **PostgreSQL** (`localhost:5432`, DB: `appdb`, User: `app`, Password: `secret`).
2. Run:
   ```sql
   SELECT * FROM users ORDER BY id DESC;
   ```
3. Confirm the user created from Hoppscotch appears in the `users` table!

## 4. Stop & Clean Up
```powershell
docker compose down
```
