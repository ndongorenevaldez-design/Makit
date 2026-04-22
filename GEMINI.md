\# MAKIT PROJECT — AGENT CONTEXT



\## Stack

\- Frontend: Flutter (Dart) — mobile app

\- Backend: Jakarta EE 10 (Java) — REST API

\- Server: GlassFish 7 running on localhost:8080

\- Database: Oracle 26ai Free — localhost:1521



\## Project Identity

\- Project name: makit

\- Base package: com.makit

\- WAR file name: makit

\- Base API URL: http://localhost:8080/makit/api



\## Oracle Database

\- Host: localhost

\- Port: 1521

\- Service: FREEPDB1

\- Username: makit

\- Password: Makit1234

\- JNDI Name: jdbc/MakitDS

\- Persistence Unit: MakitPU



\## GlassFish Server

\- HTTP Port: 8080

\- Admin Port: 4848

\- Domain: domain1

\- JDBC Pool: MakitPool

\- JDBC Resource: jdbc/MakitDS



\## Java EE Backend Structure

src/main/java/com/makit/

├── AppConfig.java         → @ApplicationPath("/api")

├── CorsFilter.java        → CORS headers for Flutter

├── entities/              → JPA @Entity classes (Oracle tables)

├── services/              → @Stateless EJB business logic

└── resources/             → @Path JAX-RS REST endpoints



src/main/resources/META-INF/

└── persistence.xml        → JTA datasource: jdbc/MakitDS



\## persistence.xml (ALWAYS USE THIS EXACT CONTENT)

<?xml version="1.0" encoding="UTF-8"?>

<persistence version="3.0"

&#x20;   xmlns="https://jakarta.ee/xml/ns/persistence">

&#x20;   <persistence-unit name="MakitPU" transaction-type="JTA">

&#x20;       <jta-data-source>jdbc/MakitDS</jta-data-source>

&#x20;       <properties>

&#x20;           <property name="jakarta.persistence.schema-generation.database.action"

&#x20;                     value="create"/>

&#x20;       </properties>

&#x20;   </persistence-unit>

</persistence>



\## AppConfig.java (ALWAYS USE THIS EXACT CONTENT)

package com.makit;

import jakarta.ws.rs.ApplicationPath;

import jakarta.ws.rs.core.Application;

@ApplicationPath("/api")

public class AppConfig extends Application {}



\## CorsFilter.java (ALWAYS USE THIS EXACT CONTENT)

package com.makit;

import jakarta.ws.rs.container.\*;

import jakarta.ws.rs.ext.Provider;

import java.io.IOException;

@Provider

public class CorsFilter implements ContainerResponseFilter {

&#x20;   @Override

&#x20;   public void filter(ContainerRequestContext req,

&#x20;                      ContainerResponseContext res) throws IOException {

&#x20;       res.getHeaders().add("Access-Control-Allow-Origin", "\*");

&#x20;       res.getHeaders().add("Access-Control-Allow-Headers",

&#x20;                            "Content-Type, Authorization");

&#x20;       res.getHeaders().add("Access-Control-Allow-Methods",

&#x20;                            "GET, POST, PUT, DELETE, OPTIONS");

&#x20;   }

}



\## pom.xml Dependencies (ALWAYS USE THESE EXACT VERSIONS)

\- jakarta.platform:jakarta.jakartaee-api:10.0.0 (scope: provided)

\- com.oracle.database.jdbc:ojdbc11:23.5.0.24.07 (scope: provided)

\- Compiler: Java 17, packaging: war



\## Flutter App Structure

flutter\_app/

├── lib/

│   ├── main.dart

│   ├── services/

│   │   └── api\_service.dart  → base URL: http://10.0.2.2:8080/makit/api

│   ├── models/               → Dart classes matching Java entities

│   └── screens/              → UI screens



\## Flutter API Service Pattern

\- Android emulator → baseUrl = 'http://10.0.2.2:8080/makit/api'

\- Real device on WiFi → baseUrl = 'http://192.168.1.113:8080/makit/api'

\- Use http: ^1.2.0 package

\- Always handle errors with try/catch

\- Always decode JSON with jsonDecode(response.body)



\## Rules for Agent

1\. NEVER change the JNDI name jdbc/MakitDS

2\. NEVER change the persistence unit name MakitPU

3\. ALWAYS use package com.makit (or com.makit.subpackage)

4\. ALWAYS use Jakarta EE 10 imports (jakarta.\*) NOT javax.\*

5\. ALWAYS use @Stateless for service classes

6\. ALWAYS use @PersistenceContext(unitName="MakitPU") for EntityManager

7\. ALWAYS use @Inject to inject services into resources

8\. WAR final name must always be: makit

9\. REST endpoints always under /api path

10\. Every entity needs @Entity, @Table, @Id, @GeneratedValue

