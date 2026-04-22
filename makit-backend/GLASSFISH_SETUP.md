# GlassFish 7 Setup Guide for Makit Backend

This guide walks you through installing GlassFish 7, configuring the Oracle JDBC DataSource,
and deploying the `makit-backend.war`.

---

## Prerequisites

| Tool | Minimum Version | Download |
|------|-----------------|----------|
| GlassFish | 7.0.x (Jakarta EE 10) | https://glassfish.org/download |
| JDK | 17+ | https://adoptium.net |
| Maven | 3.9+ | https://maven.apache.org |
| Oracle Database | XE 21c or higher | https://www.oracle.com/database/technologies/xe-downloads.html |

> **Windows tip:** Add `glassfish7/bin` and `jdk-17/bin` to your system PATH so
> `asadmin`, `java`, and `mvn` commands work from any terminal.

---

## Step 1 – Start GlassFish

```powershell
# Navigate to your GlassFish installation
cd C:\glassfish7\bin

# Start the default domain
.\asadmin start-domain domain1

# Verify: open the Admin Console in your browser
# http://localhost:4848
```

---

## Step 2 – Copy the Oracle JDBC Driver

GlassFish needs the Oracle JDBC driver JAR in its shared lib folder.

```powershell
# Option A: copy from Maven local repository (if you ran mvn clean package already)
copy "%USERPROFILE%\.m2\repository\com\oracle\database\jdbc\ojdbc11\23.3.0.23.09\ojdbc11-23.3.0.23.09.jar" ^
     "C:\glassfish7\glassfish\lib\ojdbc11.jar"

# Option B: download directly from Oracle and copy
# https://www.oracle.com/database/technologies/appdev/jdbc-downloads.html
```

> **Important:** After copying the JAR, restart GlassFish:
> ```powershell
> .\asadmin restart-domain domain1
> ```

---

## Step 3 – Create the Oracle JDBC Connection Pool

Replace the highlighted values with your Oracle DB connection details.

```powershell
cd C:\glassfish7\bin

.\asadmin create-jdbc-connection-pool ^
  --datasourceclassname oracle.jdbc.pool.OracleDataSource ^
  --restype javax.sql.DataSource ^
  --property "URL=jdbc:oracle:thin:@localhost:1521/XEPDB1:serverName=localhost:portNumber=1521:databaseName=XEPDB1:user=makit_user:password=YourPassword" ^
  MakitPool
```

> 📝 **Replace these values:**
> - `localhost` → your Oracle DB host
> - `1521` → your Oracle port (default: 1521)
> - `XEPDB1` → your service name or SID
> - `makit_user` → your Oracle schema username
> - `YourPassword` → your Oracle schema password

### Alternative (cleaner property format):

```powershell
.\asadmin create-jdbc-connection-pool ^
  --datasourceclassname oracle.jdbc.pool.OracleDataSource ^
  --restype javax.sql.DataSource ^
  --property URL="jdbc\:oracle\:thin\:@localhost\:1521/XEPDB1":user=makit_user:password=YourPassword ^
  MakitPool
```

### Test the connection pool:

```powershell
.\asadmin ping-connection-pool MakitPool
# Expected output: Command ping-connection-pool executed successfully.
```

---

## Step 4 – Create the JNDI DataSource

This creates the JNDI name `jdbc/makitDS` that `persistence.xml` references.

```powershell
.\asadmin create-jdbc-resource ^
  --connectionpoolid MakitPool ^
  jdbc/makitDS

# Verify
.\asadmin list-jdbc-resources
# Should include: jdbc/makitDS
```

---

## Step 5 – Build the WAR

In the `makit-backend/` directory:

```powershell
cd C:\Users\ndong\Desktop\makit\makit-backend

mvn clean package -DskipTests
```

This produces `target/makit-backend.war`.

---

## Step 6 – Deploy the WAR to GlassFish

```powershell
cd C:\glassfish7\bin

.\asadmin deploy --contextroot /api ^
  "C:\Users\ndong\Desktop\makit\makit-backend\target\makit-backend.war"

# Expected output:
# Application deployed with name makit-backend.
# Command deploy executed successfully.
```

### Verify deployment:

```powershell
.\asadmin list-applications
# Should show: makit-backend  <web>
```

---

## Step 7 – Verify the API is Running

Test with PowerShell's `Invoke-RestMethod` or `curl`:

```powershell
# 1. Health check — should return 401 (filter is working, not 404)
Invoke-RestMethod -Uri "http://localhost:8080/api/auth/me" -Method GET

# 2. Register a farmer
$body = @{
    fullName = "Test Farmer"
    email    = "farmer@makit.com"
    password = "password123"
    role     = "FARMER"
    phone    = "+237612345678"
} | ConvertTo-Json

$response = Invoke-RestMethod -Uri "http://localhost:8080/api/auth/register" `
    -Method POST -ContentType "application/json" -Body $body

$token = $response.token
Write-Host "JWT Token: $token"

# 3. Login
$loginBody = @{ email = "farmer@makit.com"; password = "password123" } | ConvertTo-Json
$loginResponse = Invoke-RestMethod -Uri "http://localhost:8080/api/auth/login" `
    -Method POST -ContentType "application/json" -Body $loginBody

$token = $loginResponse.token

# 4. Get profile (secured endpoint)
$headers = @{ Authorization = "Bearer $token" }
Invoke-RestMethod -Uri "http://localhost:8080/api/auth/me" `
    -Method GET -Headers $headers

# 5. List products (public)
Invoke-RestMethod -Uri "http://localhost:8080/api/products" -Method GET
```

---

## Step 8 – Re-deploying After Code Changes

```powershell
# From makit-backend/ directory
mvn clean package -DskipTests

# Then redeploy
cd C:\glassfish7\bin
.\asadmin redeploy --name makit-backend ^
  "C:\Users\ndong\Desktop\makit\makit-backend\target\makit-backend.war"
```

---

## Useful `asadmin` Commands

| Command | Description |
|---------|-------------|
| `.\asadmin start-domain domain1` | Start GlassFish |
| `.\asadmin stop-domain domain1` | Stop GlassFish |
| `.\asadmin restart-domain domain1` | Restart GlassFish |
| `.\asadmin list-applications` | List deployed apps |
| `.\asadmin undeploy makit-backend` | Remove deployment |
| `.\asadmin list-jdbc-resources` | Show JNDI resources |
| `.\asadmin ping-connection-pool MakitPool` | Test DB connection |

---

## GlassFish URLs

| URL | Purpose |
|-----|---------|
| `http://localhost:8080/api/` | REST API base |
| `http://localhost:4848` | Admin Console GUI |
| `http://localhost:8080/api/auth/login` | Login endpoint |
| `http://localhost:8080/api/products` | Products endpoint |
| `http://localhost:8080/api/investments` | Investments endpoint |

---

## Troubleshooting

### `ClassNotFoundException: oracle.jdbc.pool.OracleDataSource`
→ The `ojdbc11.jar` was not copied to `glassfish7/glassfish/lib/`. Repeat Step 2 and restart.

### `Connection refused` when pinging pool
→ Oracle DB is not running, or the host/port/service name is wrong. Check your JDBC URL.

### `404 Not Found` on all `/api/*` endpoints
→ The WAR didn't deploy. Check `glassfish7/glassfish/domains/domain1/logs/server.log`.

### EclipseLink `DDL generation` errors
→ Oracle user may lack `CREATE TABLE` privileges. Grant them:
```sql
GRANT CREATE TABLE, CREATE SEQUENCE, CREATE VIEW TO makit_user;
```

### JWT `SignatureException`
→ The token was signed with a different secret. Ensure the Flutter app stores and sends
   the exact token returned by the login endpoint.
