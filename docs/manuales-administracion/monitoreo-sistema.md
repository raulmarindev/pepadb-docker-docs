# Monitoreo del Sistema - PEPAdb

## Introducción

Esta guía describe el monitoreo básico del sistema PEPAdb. El sistema utiliza health checks de Docker y herramientas básicas de monitoreo del sistema operativo.

## Health Checks de Docker

### Health Checks Configurados

El archivo `docker-compose.yml` incluye health checks para todos los servicios:

#### PostgreSQL

```yaml
healthcheck:
  test: ['CMD-SHELL', 'pg_isready -U ${POSTGRES_USER} -d ${POSTGRES_DB}']
  interval: 10s
  timeout: 5s
  retries: 5
```

#### Adminer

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

#### GeoServer

```yaml
healthcheck:
  test: ['CMD', 'curl', '-f', 'http://localhost:8080/geoserver/web/']
  interval: 30s
  timeout: 10s
  retries: 3
  start_period: 60s
```

#### Nginx

```yaml
healthcheck:
  test: ['CMD', 'curl', '-f', 'http://localhost/health']
  interval: 30s
  timeout: 10s
  retries: 3
```

### Verificar Estado de Health Checks

```bash
# Verificar estado de todos los servicios
docker compose ps

# Verificar logs de health checks
docker compose logs | grep -i health

# Verificar estado específico de un servicio
docker inspect pepadb_postgres | grep -A 10 "Health"
```

## Monitoreo Básico del Sistema

### Verificar Estado de Contenedores

```bash
# Verificar que todos los contenedores están ejecutándose
docker compose ps

# Verificar logs de errores
docker compose logs | grep -i error

# Verificar uso de recursos
docker stats --no-stream
```

### Verificar Funcionalidades Web

```bash
# Verificar página principal
curl -I https://localhost/

# Verificar Geoviewer
curl -I https://localhost/geoviewer

# Verificar base de datos
curl -I https://localhost/database

# Verificar GeoServer
curl -I https://localhost/geoserver/web/
```

### Verificar Base de Datos

```bash
# Verificar conexión a PostgreSQL
docker exec pepadb_postgres pg_isready -U pepadb

# Verificar consulta básica
docker exec pepadb_postgres psql -U pepadb -d pepadb -c "SELECT COUNT(*) FROM pepadb.full_joint;"
```

## Script de Monitoreo Básico

### Script de Verificación Diaria

```bash
#!/bin/bash

echo "=== PEPAdb System Monitor - $(date) ==="
echo ""

# Verificar contenedores
echo "=== Docker Status ==="
docker compose ps
echo ""

# Verificar recursos
echo "=== System Resources ==="
echo "CPU Usage: $(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d'%' -f1)%"
echo "Memory Usage: $(free -h | grep Mem | awk '{print $3"/"$2}')"
echo "Disk Usage: $(df -h / | tail -1 | awk '{print $5}')"
echo ""

# Verificar servicios web
echo "=== Web Services ==="
if curl -s -o /dev/null -w "%{http_code}" https://localhost/ | grep -q "200"; then
    echo "✅ Home page: OK"
else
    echo "❌ Home page: ERROR"
fi

if curl -s -o /dev/null -w "%{http_code}" https://localhost/geoviewer | grep -q "200"; then
    echo "✅ Geoviewer: OK"
else
    echo "❌ Geoviewer: ERROR"
fi

if curl -s -o /dev/null -w "%{http_code}" https://localhost/database | grep -q "200"; then
    echo "✅ Database: OK"
else
    echo "❌ Database: ERROR"
fi

echo ""
echo "=== Recent Errors ==="
docker compose logs --tail=20 | grep -i error
```

### Configurar Monitoreo Automático

```bash
# Crear script de monitoreo
sudo nano /usr/local/bin/pepadb-monitor.sh

# Hacer ejecutable
sudo chmod +x /usr/local/bin/pepadb-monitor.sh

# Configurar ejecución diaria
sudo crontab -e
# Añadir: 0 8 * * * /usr/local/bin/pepadb-monitor.sh >> /var/log/pepadb-monitor.log 2>&1
```

## Monitoreo de Logs

### Verificar Logs de Errores

```bash
# Verificar logs de todos los servicios
docker compose logs | grep -i error

# Verificar logs de un servicio específico
docker compose logs nginx | grep -i error

# Verificar logs recientes
docker compose logs --tail=100 | grep -i error
```

### Verificar Logs del Sistema

```bash
# Verificar logs del sistema operativo
sudo journalctl -u docker | tail -20

# Verificar logs de autenticación
sudo journalctl -u ssh | grep -i "failed\|invalid" | tail -10
```

## Monitoreo de Rendimiento

### Verificar Uso de Recursos

```bash
# Verificar uso de CPU y memoria
docker stats --no-stream

# Verificar espacio en disco
df -h

# Verificar uso de memoria del sistema
free -h
```

### Verificar Rendimiento de la Base de Datos

```bash
# Verificar tiempo de respuesta de consultas
time docker exec pepadb_postgres psql -U pepadb -d pepadb -c "SELECT COUNT(*) FROM pepadb.full_joint;"

# Verificar conexiones activas
docker exec pepadb_postgres psql -U pepadb -d pepadb -c "SELECT count(*) FROM pg_stat_activity;"
```

## Alertas Básicas

### Configurar Alertas por Email

```bash
#!/bin/bash

# Script de alerta básica
if ! docker compose ps | grep -q "Up"; then
    echo "ALERTA: PEPAdb services down at $(date)" | mail -s "PEPAdb Alert" admin@example.com
fi

if ! curl -s -o /dev/null -w "%{http_code}" https://localhost/ | grep -q "200"; then
    echo "ALERTA: PEPAdb web services down at $(date)" | mail -s "PEPAdb Alert" admin@example.com
fi
```

### Configurar Alertas en Crontab

```bash
# Añadir al crontab para verificación cada hora
sudo crontab -e
# Añadir: 0 * * * * /usr/local/bin/pepadb-alert.sh
```

## Verificación Periódica

### Verificación Diaria

```bash
# Ejecutar verificación completa
/usr/local/bin/pepadb-monitor.sh

# Verificar logs de errores
docker compose logs | grep -i error | tail -10

# Verificar uso de recursos
docker stats --no-stream
```

### Verificación Semanal

```bash
# Verificar integridad de base de datos
docker exec pepadb_postgres psql -U pepadb -d pepadb -c "
SELECT
    COUNT(*) as total_records,
    COUNT(DISTINCT id_site) as unique_sites
FROM pepadb.full_joint;"

# Verificar espacio en disco
df -h

# Limpiar logs antiguos
sudo journalctl --vacuum-time=7d
```

## Solución de Problemas de Monitoreo

### Problemas Comunes

#### Health Checks Fallando

```bash
# Verificar logs del servicio problemático
docker compose logs [servicio]

# Verificar recursos del sistema
docker stats

# Reiniciar servicio problemático
docker compose restart [servicio]
```

#### Servicios Web No Responden

```bash
# Verificar que Nginx está funcionando
docker compose logs nginx

# Verificar configuración de Nginx
docker exec pepadb_nginx nginx -t

# Verificar puertos abiertos
netstat -tulpn | grep -E ":(80|443)"
```

#### Base de Datos No Responde

```bash
# Verificar conexión a PostgreSQL
docker exec pepadb_postgres pg_isready -U pepadb

# Verificar logs de PostgreSQL
docker compose logs postgres

# Verificar espacio en disco
df -h
```

## Contacto y Soporte

### Para Problemas de Monitoreo

- **Email**: rmarin@sftec.es
- **Asunto**: "Problema Monitoreo PEPAdb"

### Para Alertas Críticas

- **Email**: rmarin@sftec.es
- **Asunto**: "ALERTA CRÍTICA PEPAdb"

---

**Nota**: Este sistema de monitoreo es básico y utiliza las herramientas disponibles en el sistema. Para monitoreo más avanzado, considerar herramientas adicionales.
