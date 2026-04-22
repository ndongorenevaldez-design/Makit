# GlassFish Backend Setup for Makit

This plan covers creating a complete Java EE backend that will run on GlassFish Server, connecting to an Oracle database, and exposing REST APIs that the Flutter frontend will consume in place of the current mock services.

The backend will be an **enterprise-grade Java EE Web Application (WAR)** packaged and deployed on GlassFish 7.x. It will follow a clean **3-tier architecture**: REST Layer → Service Layer → JPA Repository Layer → Oracle DB.

---

## User Review Required

> [!IMPORTANT]
> This plan creates a **new Java EE Maven project** (`makit-backend/`) sitting **alongside** the Flutter project in the same `makit/` workspace root. The Flutter app will **continue using Mock services** during development, and a simple config flag in `AppConfig` will switch it to the real GlassFish-backed HTTP services.

> [!WARNING]
> **Prerequisites** – Before we start, please confirm you have (or are willing to install):
> 1. **GlassFish 7.x** (Jakarta EE 10) — download from `https://glassfish.org`
> 2. **JDK 17+** — required by GlassFish 7
> 3. **Maven 3.9+** — for building the WAR file
> 4. **Oracle Database** (or Oracle XE 21c) — we will configure the JDBC DataSource on GlassFish
> If you don't have these yet, let me know and I will guide you through installation.

> [!CAUTION]
> **Oracle JDBC Driver** — Oracle's JDBC driver (`ojdbc11.jar`) must be manually placed in GlassFish's `lib/` folder and is not available from Maven Central without an Oracle account. We will handle this in the setup guide.

---

## Proposed Changes

### 1. New Java EE Backend Project (`makit-backend/`)

This is a **brand new Maven WAR project** created at `c:\Users\ndong\Desktop\makit\makit-backend\`.

#### [NEW] `makit-backend/pom.xml`
Maven descriptor: Jakarta EE 10 dependencies, JAX-RS, CDI, JPA (EclipseLink), JWT (jose4j), Oracle JDBC scope=provided (from GlassFish). Build produces `makit-backend.war`.

#### [NEW] `src/main/webapp/WEB-INF/web.xml`
Minimal web descriptor enabling Jakarta EE Servlet 6.0.

#### [NEW] `src/main/webapp/WEB-INF/glassfish-web.xml`
GlassFish-specific descriptor: maps the JNDI DataSource name `jdbc/makitDS` to the app, sets context root to `/api`.

#### [NEW] `src/main/resources/META-INF/persistence.xml`
JPA persistence unit `makitPU` using `jdbc/makitDS` (JNDI), EclipseLink provider, Oracle dialect, `create-or-extend` DDL generation strategy.

---

### 2. Domain Models (`model/`)

All entities are plain JPA `@Entity` classes mapped to Oracle tables.

#### [NEW] `model/User.java`
Fields: `id` (UUID / Oracle sequence), `email`, `passwordHash`, `role` (FARMER / CUSTOMER / ADMIN), `name`, `phone`, `createdAt`.

#### [NEW] `model/Product.java`
Fields: `id`, `ownerId` (FK → User), `name`, `description`, `price`, `stock`, `imageUrl`, `createdAt`.

#### [NEW] `model/Investment.java`
Fields: `id`, `farmerId` (FK → User), `title`, `description`, `requiredCapital`, `fundedCapital`, `expectedRoi`, `durationMonths`, `status`, `createdAt`.

#### [NEW] `model/KycRecord.java`
Fields: `id`, `userId` (FK → User), `documentType`, `documentNumber`, `status` (PENDING / APPROVED / REJECTED), `submittedAt`.

---

### 3. JPA Repositories (`repository/`)

Stateless EJBs that encapsulate all DB queries via `EntityManager`.

#### [NEW] `repository/UserRepository.java`
Methods: `findByEmail()`, `findById()`, `save()`, `update()`.

#### [NEW] `repository/ProductRepository.java`
Methods: `findAll()`, `findByOwnerId()`, `save()`, `update()`, `delete()`.

#### [NEW] `repository/InvestmentRepository.java`
Methods: `findAll()`, `findByFarmerId()`, `save()`, `addFunding()`.

---

### 4. Service Layer (`service/`)

CDI beans containing business logic.

#### [NEW] `service/AuthService.java`
- `login(email, password)` → verifies `BCrypt` hash, issues a **JWT** (HMAC-SHA256, 24h expiry)
- `register(userData)` → hashes password, persists `User`, returns JWT
- `validateToken(token)` → verifies & decodes JWT, returns claims

#### [NEW] `service/ProductService.java`
Delegates to `ProductRepository`, applies business rules (stock validation, owner checks).

#### [NEW] `service/InvestmentService.java`
Delegates to `InvestmentRepository`, validates funding amounts, updates `fundedCapital`.

---

### 5. REST Endpoints (`rest/`)

JAX-RS resources under the `/api` context root. All secured endpoints validate the `Authorization: Bearer <token>` header via a JAX-RS `@Provider` filter.

#### [NEW] `rest/ApplicationConfig.java`
`@ApplicationPath("/")` — activates JAX-RS without `web.xml` servlet mapping.

#### [NEW] `rest/AuthResource.java`
| Method | Path | Description |
|--------|------|-------------|
| POST | `/api/auth/login` | Login, returns `{token, user}` |
| POST | `/api/auth/register` | Register new user |
| GET | `/api/auth/me` | Get current user profile (secured) |
| POST | `/api/auth/logout` | Invalidate token (client-side) |

#### [NEW] `rest/ProductResource.java`
| Method | Path | Description |
|--------|------|-------------|
| GET | `/api/products` | List all products |
| GET | `/api/products?farmerId=X` | List by farmer |
| POST | `/api/products` | Create product (farmer only) |
| PUT | `/api/products/{id}` | Update product |
| DELETE | `/api/products/{id}` | Delete product |

#### [NEW] `rest/InvestmentResource.java`
| Method | Path | Description |
|--------|------|-------------|
| GET | `/api/investments` | List all projects |
| GET | `/api/investments?farmerId=X` | List by farmer |
| POST | `/api/investments` | Create investment project |
| POST | `/api/investments/{id}/fund` | Fund a project |

#### [NEW] `rest/JwtAuthFilter.java`
`@Provider @Priority(Priorities.AUTHENTICATION)` — intercepts all `@Secured` annotated endpoints, validates JWT, injects user principal into `SecurityContext`.

#### [NEW] `rest/CorsFilter.java`
`@Provider` — adds CORS headers for Flutter web (dev: `*`, prod: specific origins).

---

### 6. GlassFish Configuration Guide (`makit-backend/GLASSFISH_SETUP.md`)

A step-by-step markdown guide covering:
1. Starting GlassFish: `asadmin start-domain`
2. Creating the Oracle JDBC Connection Pool via `asadmin`
3. Creating the JNDI DataSource `jdbc/makitDS`
4. Deploying the WAR: `asadmin deploy target/makit-backend.war`
5. Testing endpoints with `curl`

---

### 7. Flutter — HTTP Service Implementations (`lib/core/services/http/`)

New HTTP implementations of the existing repository interfaces, ready to swap in when GlassFish is running.

#### [NEW] `lib/core/services/http/http_auth_service.dart`
Implements `AuthRepository`. Calls `POST /api/auth/login`, stores JWT in `flutter_secure_storage`.

#### [NEW] `lib/core/services/http/http_product_service.dart`
Implements `ProductRepository`. Calls `/api/products` with JWT Bearer header.

#### [NEW] `lib/core/services/http/http_investment_service.dart`
Implements `InvestmentRepository`. Calls `/api/investments` with JWT Bearer header.

#### [NEW] `lib/core/config/app_config.dart`
Central config file with `useMockServices = true` flag and `baseUrl = 'http://10.0.2.2:8080/api'` (Android emulator → localhost).

#### [MODIFY] `lib/main.dart`
Read `AppConfig.useMockServices` to wire up either Mock or HTTP implementations at startup.

---

## Open Questions

> [!IMPORTANT]
> **Q1: GlassFish version** — Are you using GlassFish 7.x (Jakarta EE 10) or an older version like GlassFish 5.x (Java EE 8)? This affects the package imports (`jakarta.*` vs `javax.*`).

> [!IMPORTANT]
> **Q2: Oracle DB connection** — What is your Oracle DB hostname, port, SID/Service Name, and schema username? We need this for the `persistence.xml` and `asadmin` JDBC setup commands.

> [!IMPORTANT]
> **Q3: JWT Secret** — Should we use a hardcoded secret key for dev (we'll prompt to externalize it for prod) or do you already have a key management strategy?

> [!NOTE]
> **Q4: Flutter base URL** — Are you testing on Android emulator (`10.0.2.2:8080`), physical device (LAN IP), or web? This affects the `baseUrl` in `AppConfig`.

---

## Verification Plan

### Backend
1. Run `mvn clean package` — confirms the WAR builds without errors
2. Deploy with `asadmin deploy` and hit `GET http://localhost:8080/api/auth/me` → expect `401 Unauthorized` (filter is working)
3. `POST /api/auth/login` with test creds → expect `200 OK` with JWT
4. `GET /api/products` with Bearer token → expect product list from Oracle

### Flutter
1. Set `AppConfig.useMockServices = false`, run `flutter run`
2. Login with test credentials → confirm JWT is stored
3. Navigate to Products screen → confirm list loads from GlassFish
