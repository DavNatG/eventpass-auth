# EventPass — MS Autenticación

Gestión de usuarios y roles (`COMPRADOR`, `STAFF`, `ADMIN`). Lo consulta el MS Órdenes para validar al comprador.

Parte de la plataforma **EventPass** (EP3). La arquitectura completa, el cluster
Docker Swarm y la puesta en marcha están en el repositorio **`eventpass-infra`**.

## Endpoints

| Método | Ruta | Descripción | Éxito |
|---|---|---|---|
| GET | `/` | Índice de endpoints | 200 |
| GET | `/api/usuarios` | Lista usuarios | 200 |
| GET | `/api/usuarios/{id}` | Detalle (sin contraseña) | 200 / 404 |
| POST | `/api/usuarios` | Crea usuario | 201 / 400 / 409 (email duplicado) |
| PUT | `/api/usuarios/{id}` | Actualiza usuario | 200 |
| DELETE | `/api/usuarios/{id}` | Elimina usuario | 204 |
| GET | `/actuator/health` | Estado (healthcheck de Docker) | 200 |

Todas las respuestas incluyen la cabecera `X-Servido-Por` con el id del contenedor que
respondió (útil para ver el balanceo entre réplicas de Swarm). Los errores usan el
formato común `ApiError`: `{status, message, path, fieldErrors, timestamp}`.

## Ejecutar

**Con Maven (H2 en memoria, sin Docker):**

```bash
mvn spring-boot:run          # http://localhost:8081
mvn verify                   # pruebas (JUnit 5 + MockMvc)
```

**Con Docker:**

```bash
docker build -t eventpass-auth .
docker run --rm -p 8081:8080 eventpass-auth          # H2 en memoria
curl http://localhost:8081/actuator/health
```

Para levantar los 4 microservicios juntos con PostgreSQL usa
`eventpass-infra/swarm/docker-compose.yml`.

### Variables de entorno

| Variable | Por defecto | Uso |
|---|---|---|
| `SERVER_PORT` | `8081` (`8080` en la imagen) | Puerto HTTP |
| `SPRING_DATASOURCE_URL` | H2 en memoria | En Docker/Swarm: `jdbc:postgresql://postgres:5432/auth_db` |
| `SPRING_DATASOURCE_USERNAME` | `sa` | Usuario de la BD |
| `/run/secrets/spring.datasource.password` | — | Contraseña de la BD como **Docker secret** (nunca en el repo) |

## Dockerfile

Build **multi-etapa** optimizado:

1. **build** — `maven:3.9-eclipse-temurin-21-alpine`. Copia primero solo el `pom.xml` y descarga
   dependencias: esa capa se reutiliza mientras no cambien. Usa caché de BuildKit para `~/.m2`.
2. **layers** — extrae el `.jar` en capas (`dependencies`, `spring-boot-loader`, `application`), así un
   cambio de código solo reconstruye la última capa (pocos KB) y no las librerías (~60 MB).
3. **runtime** — solo `eclipse-temurin:21-jre-alpine` (sin JDK ni Maven):
   - usuario **sin privilegios** `eventpass` (no corre como root)
   - `HEALTHCHECK` contra `/actuator/health/liveness` (Docker y Swarm detectan réplicas caídas)
   - JVM adaptada al contenedor: `-XX:MaxRAMPercentage=75`, `ExitOnOutOfMemoryError`
   - apagado ordenado (`server.shutdown=graceful`) para *rolling updates* sin cortar peticiones
   - etiquetas OCI con versión, commit y repositorio de origen

`.dockerignore` deja fuera `target/`, `.git/` y archivos del IDE.

## CI/CD (`.github/workflows/ci-cd.yml`)

| Etapa | Ramas | Qué hace |
|---|---|---|
| **build-test** | todas + PR | `mvn verify`, publica el reporte de pruebas |
| **imagen** | `develop`, `main` | build con Buildx (caché GHA) y push a Docker Hub: `sha-<commit>` + `latest`/`develop` |
| **deploy** | `main` | `docker service update` en el manager de Swarm (rolling update con rollback automático) y prueba de humo a través del API Gateway |

Cada imagen queda etiquetada con el SHA del commit: se puede saber exactamente qué
código corre en producción y volver atrás con `docker service rollback eventpass_auth`.

**Secretos:** `DOCKERHUB_USERNAME`, `DOCKERHUB_TOKEN` y, en el ambiente `aws-academy`,
`SSH_PRIVATE_KEY`, `SWARM_MANAGER_HOST`, `API_URL`, `API_KEY` (ver `eventpass-infra`).
