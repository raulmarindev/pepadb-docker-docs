# Configuración de Docker - PEPAdb

## Introducción

Esta guía describe la configuración de Docker para PEPAdb, incluyendo el archivo docker-compose.yml y los Dockerfiles de cada servicio.

## Estructura de Docker Compose

### Servicios Definidos

El archivo `docker-compose.yml` define 4 servicios principales:

1. **postgres**: Base de datos PostgreSQL con PostGIS
2. **adminer**: Interfaz web para administración de base de datos
3. **geoserver**: Servidor GeoServer para datos espaciales
4. **nginx**: Servidor web y proxy inverso

## Configuración del Servicio PostgreSQL

### Imagen Base

```yaml
image: postgis/postgis:17-3.5
```

### Variables de Entorno

```yaml
environment:
  - POSTGRES_USER=${POSTGRES_USER}
  - POSTGRES_PASSWORD=${POSTGRES_PASSWORD}
  - POSTGRES_DB=${POSTGRES_DB}
  - POSTGRES_READER_PASSWORD=${POSTGRES_READER_PASSWORD}
  - POSTGRES_EDITOR_PASSWORD=${POSTGRES_EDITOR_PASSWORD}
```

### Puertos

```yaml
ports:
  - '${POSTGRES_PORT}:5432'
```

### Volúmenes

```yaml
volumes:
  - postgres_data:/var/lib/postgresql/data
  - ./postgres/init:/docker-entrypoint-initdb.d
  - ./postgres/data:/docker-entrypoint-initdb.d/data
```

### Health Check

```yaml
healthcheck:
  test: ['CMD-SHELL', 'pg_isready -U ${POSTGRES_USER} -d ${POSTGRES_DB}']
  interval: 10s
  timeout: 5s
  retries: 5
```

## Configuración del Servicio Adminer

### Imagen Base

```yaml
image: adminer:5.3.0
```

### Variables de Entorno

```yaml
environment:
  - ADMINER_DEFAULT_SERVER=postgres
  - ADMINER_DESIGN=nette
  - ADMINER_PLUGINS=tables-filter tinymce
```

### Dependencias

```yaml
depends_on:
  postgres:
    condition: service_healthy
```

### Health Check

```yaml
healthcheck:
  test:
    [
      'CMD',
      'wget',
      '--no-verbose',
      '--tries=1',
      '--spider',
      'http://localhost:8080',
    ]
  interval: 30s
  timeout: 10s
  retries: 3
  start_period: 30s
```

## Configuración del Servicio GeoServer

### Construcción Personalizada

```yaml
build: ./geoserver
```

### Variables de Entorno

```yaml
environment:
  - GEOSERVER_ADMIN_USER=${GEOSERVER_ADMIN_USER}
  - GEOSERVER_ADMIN_PASSWORD=${GEOSERVER_ADMIN_PASSWORD}
  - INITIAL_MEMORY=${INITIAL_MEMORY}
  - MAXIMUM_MEMORY=${MAXIMUM_MEMORY}
  - GEOSERVER_DATA_DIR=/opt/geoserver_data
  - POSTGRES_USER=${POSTGRES_USER}
  - POSTGRES_PASSWORD=${POSTGRES_PASSWORD}
  - POSTGRES_DB=${POSTGRES_DB}
```

### Puertos

```yaml
ports:
  - '${GEOSERVER_PORT}:8080'
```

### Volúmenes

```yaml
volumes:
  - geoserver_data:/opt/geoserver_data
```

### Dependencias

```yaml
depends_on:
  postgres:
    condition: service_healthy
```

### Health Check

```yaml
healthcheck:
  test: ['CMD', 'curl', '-f', 'http://localhost:8080/geoserver/web/']
  interval: 30s
  timeout: 10s
  retries: 3
  start_period: 60s
```

## Configuración del Servicio Nginx

### Construcción Personalizada

```yaml
build: ./nginx
```

### Variables de Entorno

```yaml
environment:
  - POSTGRES_READER_PASSWORD=${POSTGRES_READER_PASSWORD}
  - POSTGRES_DB=${POSTGRES_DB}
```

### Puertos

```yaml
ports:
  - '80:80'
  - '443:443'
```

### Volúmenes

```yaml
volumes:
  - ./nginx/certs:/etc/nginx/certs
```

### Dependencias

```yaml
depends_on:
  geoserver:
    condition: service_healthy
  adminer:
    condition: service_healthy
  postgres:
    condition: service_healthy
```

### Health Check

```yaml
healthcheck:
  test: ['CMD', 'curl', '-f', 'http://localhost/health']
  interval: 30s
  timeout: 10s
  retries: 3
```

## Volúmenes Docker

### Definición de Volúmenes

```yaml
volumes:
  postgres_data:
    name: pepadb_postgres_data
  geoserver_data:
    name: pepadb_geoserver_data
```

### Propósito de los Volúmenes

- **postgres_data**: Almacena datos persistentes de PostgreSQL
- **geoserver_data**: Almacena configuración y datos de GeoServer

## Red Docker

### Definición de Red

```yaml
networks:
  pepadb_net:
    name: pepadb_network
```

### Configuración de Red

Todos los servicios están conectados a la red `pepadb_net`, permitiendo comunicación interna entre contenedores.

## Variables de Entorno

### Archivo .env

Crear un archivo `.env` con las siguientes variables:

```bash
# PostgreSQL
POSTGRES_USER=pepadb
POSTGRES_PASSWORD=tu_contraseña_segura
POSTGRES_DB=pepadb
POSTGRES_PORT=5433
POSTGRES_READER_PASSWORD=contraseña_lector
POSTGRES_EDITOR_PASSWORD=contraseña_editor

# GeoServer
GEOSERVER_ADMIN_USER=admin
GEOSERVER_ADMIN_PASSWORD=tu_contraseña_geoserver
GEOSERVER_PORT=8080
INITIAL_MEMORY=2G
MAXIMUM_MEMORY=4G
```

## Comandos de Gestión

### Construir Imágenes

```bash
# Construir todas las imágenes
docker compose build

# Construir imagen específica
docker compose build [servicio]
```

### Gestionar Servicios

```bash
# Levantar servicios
docker compose up -d

# Parar servicios
docker compose down

# Reiniciar servicios
docker compose restart

# Ver logs
docker compose logs -f [servicio]
```

### Verificar Estado

```bash
# Ver estado de servicios
docker compose ps

# Ver logs de todos los servicios
docker compose logs

# Ver logs de un servicio específico
docker compose logs [servicio]
```

## Configuración de Recursos

### Límites de Memoria

Para GeoServer, configurar en `.env`:

```bash
INITIAL_MEMORY=2G
MAXIMUM_MEMORY=4G
```

## Configuración de Logs

### Ver Logs

```bash
# Ver logs de todos los servicios
docker compose logs

# Ver logs en tiempo real
docker compose logs -f

# Ver logs de un servicio específico
docker compose logs [servicio]

# Ver logs con timestamps
docker compose logs -t [servicio]
```

## Configuración de Seguridad

### Variables de Entorno Sensibles

- Usar contraseñas seguras en `.env`
- No commitear `.env` al repositorio
- Usar diferentes contraseñas para cada usuario

### Permisos de Archivos

```bash
# Configurar permisos de certificados
chmod 600 nginx/certs/privkey.pem
chmod 644 nginx/certs/fullchain.pem

# Configurar permisos de configuración
chmod 644 .env
```

## Monitoreo de Contenedores

### Health Checks

Todos los servicios tienen health checks configurados:

- **PostgreSQL**: Verifica conexión a la base de datos
- **Adminer**: Verifica que el servicio web responde
- **GeoServer**: Verifica que la interfaz web está disponible
- **Nginx**: Verifica que el health endpoint responde

### Verificar Health Checks

```bash
# Ver estado de health checks
docker compose ps

# Ver logs de health checks
docker compose logs | grep -i health
```

## Solución de Problemas

### Problemas Comunes

#### 1. Contenedores No Inician

```bash
# Verificar logs
docker compose logs [servicio]

# Verificar recursos
docker stats

# Verificar configuración
docker compose config
```

#### 2. Problemas de Red

```bash
# Verificar red Docker
docker network ls
docker network inspect pepadb_network

# Verificar conectividad entre contenedores
docker exec pepadb_nginx ping postgres
```

#### 3. Problemas de Volúmenes

```bash
# Verificar volúmenes
docker volume ls
docker volume inspect pepadb_postgres_data
```

### Comandos de Diagnóstico

```bash
# Ver información del sistema
docker system df
docker system info

# Ver estadísticas de contenedores
docker stats

# Ver procesos en contenedores
docker top [contenedor]
```

## Contacto y Soporte

### Para Problemas de Docker

- **Email**: rmarin@sftec.es
- **Asunto**: "Problema Docker PEPAdb"

### Para Consultas Técnicas

- **Email**: codriozola@us.es
- **Asunto**: "Consulta Técnica Docker PEPAdb"

---

**Nota**: Esta configuración está optimizada para el entorno de producción de PEPAdb.
