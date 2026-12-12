# `sample-springboot-app` — Complete Technical & DevOps Explanation

This document explains **every file, dependency, configuration, and Docker/DevOps choice** in `sample-springboot-app` — including **why each piece is required**.

---

## 1. High-Level Architecture

```mermaid
flowchart LR
    B["Browser<br/>http://localhost:8080/login"] --> T
    H["Hoppscotch Desktop<br/>http://localhost:8080/api/*"] --> T
    subgraph RD["Rancher Desktop (Docker Engine)"]
        T["Container: springboot-app<br/>Apache Tomcat 10.1 + ROOT.war<br/>(Spring Boot 3.4, Java 21)"]
        DB[("Container: springboot-pg<br/>PostgreSQL 16 (Port 5432)")]
        T -->|JDBC / JPA| DB
    end
    D["DBeaver Community<br/>localhost:5432/appdb"] -->|SQL Inspection| DB
```

---

## 2. Project File Structure

```text
sample-springboot-app/
├── pom.xml                                  # Maven build, dependencies & WAR packaging
├── Dockerfile                               # Multi-stage build: Maven -> Tomcat 10.1
├── docker-compose.yml                       # Runs PostgreSQL + Spring Boot app together
├── .dockerignore                            # Excludes unnecessary files from Docker build
├── README.md                                # Quick start & test instructions
├── PROJECT_EXPLANATION.md                   # This detailed explanation document
└── src/main/
    ├── java/com/devops/demo/
    │   ├── DemoApplication.java             # Entry point + WAR ServletInitializer
    │   ├── controller/
    │   │   ├── LoginController.java         # Web UI login page & static auth
    │   │   └── UserController.java          # REST API (/api/health, /api/users)
    │   ├── model/
    │   │   └── User.java                    # JPA Entity mapped to "users" table
    │   └── repository/
    │       └── UserRepository.java          # Spring Data JPA CRUD interface
    └── resources/
        ├── application.properties           # DB connection, JPA & Actuator settings
        └── templates/
            ├── login.html                   # Sign-in page (Thymeleaf)
            └── success.html                 # Login successful page (Thymeleaf)
```

---

## 3. File-by-File Explanation (What It Does & Why It Is Required)

### 3.1 `pom.xml` (Maven Project Configuration)
- **`<packaging>war</packaging>`**
  - **Why required:** By default, Spring Boot builds a `.jar` file. Changing this to `war` tells Maven to produce a **Web Application Archive (`demo-1.0.0.war`)** that can be deployed into an external servlet container like **Apache Tomcat**.
- **`<java.version>21</java.version>` & Spring Boot `3.4.1`**
  - **Why required:** Uses Java 21 LTS and Jakarta EE 10 (`jakarta.*` packages), which is required by **Tomcat 10.1+**.
- **Dependencies & Why Each Is Included:**
  | Dependency | Why It Is Required |
  |---|---|
  | `spring-boot-starter-web` | Provides Spring MVC (`@Controller`, `@RestController`), HTTP routing, and JSON serialization (Jackson). |
  | `spring-boot-starter-thymeleaf` | Renders server-side HTML templates (`login.html`, `success.html`) with dynamic data like error messages and `${username}`. |
  | `spring-boot-starter-tomcat` (`<scope>provided</scope>`) | Marks embedded Tomcat as `provided` so it does not conflict with the external **Apache Tomcat 10.1** server inside the Docker container, while still allowing local `java -jar` or IDE runs. |
  | `spring-boot-starter-data-jpa` | Provides Hibernate/JPA so Java objects (`User`) map automatically to database tables without writing raw JDBC boilerplate. |
  | `postgresql` (`<scope>runtime</scope>`) | The PostgreSQL JDBC driver required at runtime for Spring Boot to talk to the `springboot-pg` database container. |
  | `spring-boot-starter-actuator` | Exposes production-ready health/info endpoints (`/actuator/health`) used in DevOps monitoring and CI/CD smoke tests. |

---

### 3.2 `DemoApplication.java` (Application Entry Point)
- **`@SpringBootApplication`:** Enables auto-configuration, component scanning, and Spring Boot setup.
- **`extends SpringBootServletInitializer` + `configure(SpringApplicationBuilder)`:**
  - **Why required:** When a `.war` file is deployed into an external **Apache Tomcat** server, Tomcat does **not** call `public static void main(...)`. Instead, Tomcat looks for a `SpringBootServletInitializer` subclass to boot the Spring application context. Keeping `main(...)` also lets you run the app directly from an IDE if needed.

---

### 3.3 `LoginController.java` & `templates/` (`login.html`, `success.html`)
- **`@Controller` (not `@RestController`):**
  - **Why required:** `@RestController` returns raw JSON/text, whereas `@Controller` returns **HTML view names** (`"login"`, `"success"`) that Thymeleaf resolves from `src/main/resources/templates/`.
- **`GET /` and `GET /login`:** Displays `login.html` when you open `http://localhost:8080/login` in a browser.
- **`POST /login`:**
  - Reads `username` and `password` from the HTML form (`@RequestParam`).
  - Validates against static credentials (`admin` / `password123`).
  - On match: passes `username` to `Model` and renders `success.html` (`LOGIN SUCCESSFUL`).
  - On mismatch: passes `error` message to `Model` and re-renders `login.html`.

---

### 3.4 `User.java`, `UserRepository.java`, and `UserController.java` (REST API + DB Layer)
- **`User.java` (`@Entity`, `@Table(name = "users")`):**
  - **Why required:** Defines the database table structure (`id`, `name`, `email`, `role`, `created_at`) in Java. Hibernate automatically creates/updates the `users` table in PostgreSQL on startup.
- **`UserRepository.java` (`extends JpaRepository<User, Long>`):**
  - **Why required:** Gives you `findAll()`, `save()`, `count()`, `existsById()`, and `deleteById()` automatically at runtime without writing SQL queries manually.
- **`UserController.java` (`@RestController`, `@RequestMapping("/api")`):**
  - **Why required:** Exposes JSON REST endpoints for **Hoppscotch** API testing and CI/CD health checks:
    - `GET /api/health` → returns service status and current DB user count
    - `GET /api/users` → lists all users from PostgreSQL
    - `POST /api/users` → inserts a new user into PostgreSQL (`201 Created`)
    - `DELETE /api/users/{id}` → deletes a user by ID (`204 No Content`)

---

### 3.5 `application.properties` (Externalized Configuration)
```properties
spring.datasource.url=jdbc:postgresql://${DB_HOST:localhost}:${DB_PORT:5432}/${DB_NAME:appdb}
spring.datasource.username=${DB_USER:app}
spring.datasource.password=${DB_PASSWORD:secret}
spring.jpa.hibernate.ddl-auto=update
```
- **Why `${VAR:default}` syntax is required:**
  - When running directly on your laptop, `DB_HOST` is not set, so Spring Boot defaults to `localhost`.
  - Inside Docker Compose, `DB_HOST=db` is injected via environment variables so the `app` container connects to the `db` container over Docker's internal network.
  - This follows the **12-Factor App** DevOps principle: **one build artifact (`.war`), different environment configs (Local, Test, Prod)**.
- **`spring.jpa.hibernate.ddl-auto=update`:** Automatically creates/updates the `users` table in PostgreSQL when the app starts (great for local dev; in production, tools like Flyway/Liquibase are preferred).

---

### 3.6 `Dockerfile` (Multi-Stage Container Build)
- **Stage 1 (`FROM maven:3.9-eclipse-temurin-21 AS build`):**
  - **Why required:** Compiles the Java code and packages `demo-1.0.0.war` inside a clean Maven + Java 21 container. You do **not** even need Maven installed on your Windows laptop.
  - `COPY pom.xml .` + `RUN mvn dependency:go-offline -B` before `COPY src ./src` caches Maven dependencies in a Docker layer so subsequent code changes rebuild much faster.
- **Stage 2 (`FROM tomcat:10.1-jdk21-temurin`):**
  - **Why required:** Runs the `.war` inside a real **Apache Tomcat 10.1** server (Java 21) without shipping Maven or source code in the final image.
  - `RUN rm -rf /usr/local/tomcat/webapps/*` removes Tomcat's default example apps.
  - `COPY --from=build /app/target/*.war /usr/local/tomcat/webapps/ROOT.war` deploys your WAR as **`ROOT.war`** so the app is served directly at `http://localhost:8080/` instead of `http://localhost:8080/demo-1.0.0/`.

---

### 3.7 `docker-compose.yml` (Multi-Container Orchestration)
- **Why required:** Instead of running two long `docker run` commands and manually linking networks, `docker-compose.yml` starts both PostgreSQL (`springboot-pg`) and Tomcat (`springboot-app`) together with one command.
- **`healthcheck` (`pg_isready -U app -d appdb`) + `depends_on: condition: service_healthy`:**
  - **Why required:** PostgreSQL takes a few seconds to initialize. Without this healthcheck, Tomcat/Spring Boot would start too early, fail to connect to PostgreSQL, and crash.
- **`ports: "5432:5432"` and `"8080:8080"`:** Exposes PostgreSQL to **DBeaver** on `localhost:5432` and Tomcat to **Browser/Hoppscotch** on `localhost:8080`.

---

### 3.8 `.dockerignore`
- **Why required:** Prevents local `target/`, `.git/`, and IDE folders (`.vscode/`, `.idea/`) from being copied into the Docker build context, keeping builds fast and avoiding stale local artifacts.

---

## 4. Quick Command Reference

| Action | PowerShell Command |
|---|---|
| Build WAR & start both containers | `docker compose up --build -d` |
| Check container status | `docker ps` |
| Watch Spring Boot / Tomcat logs | `docker logs -f springboot-app` |
| Stop & remove containers | `docker compose down` |
| Stop & wipe DB data too | `docker compose down -v` |
