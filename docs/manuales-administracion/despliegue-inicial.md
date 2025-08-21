# Guía de Despliegue Inicial - PEPAdb

## Introducción

Esta guía explica cómo desplegar PEPAdb desde cero en un servidor. El sistema utiliza Docker Compose para gestionar todos los servicios.

## Prerrequisitos

### Requisitos del Sistema

- **Sistema Operativo**: Ubuntu 20.04+ o similar
- **Docker Engine**: Versión 24.0.0+
- **Docker Compose**: Versión 2.20.0+
- **RAM**: Mínimo 4GB
- **Espacio en Disco**: Mínimo 10GB libre
- **Puertos Disponibles**: 80, 443, 5433, 8080

### Verificar Prerrequisitos

```bash
# Verificar Docker
docker --version
docker compose version

# Verificar recursos del sistema
free -h
df -h
```

## Preparación del Entorno

### 1. Clonar el Repositorio

```bash
git clone https://github.com/your-org/pepadb-docker.git
cd pepadb-docker
```

### 2. Configurar Variables de Entorno

```bash
# Copiar archivo de ejemplo
cp .env.example .env

# Editar variables de entorno
nano .env
```

#### Variables Obligatorias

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

### 3. Preparar Certificados SSL

```bash
# Crear directorio para certificados
mkdir -p nginx/certs

# Copiar certificados existentes o generar nuevos
# Para desarrollo, puedes usar certificados autofirmados
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout nginx/certs/privkey.pem \
  -out nginx/certs/fullchain.pem
```

## Despliegue del Sistema

### 1. Construir y Levantar Contenedores

```bash
# Construir todas las imágenes
docker compose build

# Levantar servicios en segundo plano
docker compose up -d
```

### 2. Verificar Estado de los Servicios

```bash
# Verificar estado de todos los contenedores
docker compose ps

# Verificar logs de inicialización
docker compose logs -f
```

### 3. Esperar Inicialización Completa

Los servicios se inicializan en este orden:

1. **PostgreSQL** (esperar health check)
2. **Adminer** (depende de PostgreSQL)
3. **GeoServer** (depende de PostgreSQL)
4. **Nginx** (depende de todos los demás)

```bash
# Monitorear logs hasta que todo esté listo
docker compose logs -f nginx
```

## Verificación del Despliegue

### 1. Verificar Servicios Web

```bash
# Verificar página principal
curl -k https://localhost/

# Verificar Geoviewer
curl -k https://localhost/geoviewer

# Verificar base de datos
curl -k https://localhost/database

# Verificar GeoServer
curl -k https://localhost/geoserver/web/
```

### 2. Verificar Base de Datos

```bash
# Conectar a PostgreSQL
docker exec -it pepadb_postgres psql -U pepadb -d pepadb

# Verificar tablas
\dt pepadb.*

# Salir
\q
```

### 3. Verificar GeoServer

```bash
# Verificar workspace
curl -u admin:tu_contraseña_geoserver \
  https://localhost/geoserver/rest/workspaces/pepadb

# Verificar capa
curl -u admin:tu_contraseña_geoserver \
  https://localhost/geoserver/rest/workspaces/pepadb/layers/structures_rawmaterial
```

## Configuración Post-Despliegue

### 1. Configurar Firewall

```bash
# Permitir puertos necesarios
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw allow 5433/tcp
sudo ufw allow 8080/tcp

# Habilitar firewall
sudo ufw enable
```

### 2. Verificar Certificados SSL

```bash
# Verificar certificados
openssl x509 -in nginx/certs/fullchain.pem -text -noout

# Verificar configuración SSL
curl -I https://localhost/
```

## Acceso a las Aplicaciones

### URLs del Sistema

- **Página Principal**: https://localhost/
- **Geoviewer**: https://localhost/geoviewer
- **Base de Datos**: https://localhost/database
- **GeoServer**: https://localhost/geoserver
- **Adminer**: https://localhost/adminer

### Credenciales por Defecto

- **GeoServer Admin**: admin / [contraseña del .env]
- **PostgreSQL**: pepadb / [contraseña del .env]
- **Adminer**: Usar credenciales de PostgreSQL

## Solución de Problemas

### Problemas Comunes

#### 1. Contenedores No Inician

```bash
# Verificar logs
docker compose logs [nombre_servicio]

# Verificar recursos
docker stats

# Reiniciar servicios
docker compose restart
```

#### 2. Problemas de Base de Datos

```bash
# Verificar conexión PostgreSQL
docker exec pepadb_postgres pg_isready -U pepadb

# Verificar logs PostgreSQL
docker compose logs postgres
```

#### 3. Problemas de GeoServer

```bash
# Verificar logs GeoServer
docker compose logs geoserver
```

#### 4. Problemas de Nginx

```bash
# Verificar configuración
docker exec pepadb_nginx nginx -t

# Verificar logs Nginx
docker compose logs nginx
```

### Comandos Útiles

```bash
# Ver estado de todos los servicios
docker compose ps

# Ver logs en tiempo real
docker compose logs -f

# Reiniciar un servicio específico
docker compose restart [servicio]

# Parar todos los servicios
docker compose down
```

## Verificación Final

### 1. Verificar Funcionalidades

- ✅ Página principal carga correctamente
- ✅ Geoviewer muestra el mapa
- ✅ Base de datos responde a consultas
- ✅ GeoServer sirve capas WMS/WFS
- ✅ Descargas de datos funcionan

### 2. Documentar Configuración

```bash
# Guardar configuración actual
cp .env .env.backup
docker compose config > docker-compose.resolved.yml
```

## Contacto y Soporte

### Para Problemas de Despliegue

- **Email**: rmarin@sftec.es
- **Asunto**: "Problema Despliegue PEPAdb"

### Para Consultas Técnicas

- **Email**: codriozola@us.es
- **Asunto**: "Consulta Técnica Despliegue PEPAdb"

---

**Nota**: Esta guía está diseñada para el despliegue inicial. Para mantenimiento y actualizaciones, consultar la documentación específica de mantenimiento.
