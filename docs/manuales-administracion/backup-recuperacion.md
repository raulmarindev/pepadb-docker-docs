# Backup y Recuperación - PEPAdb

## Introducción

Esta guía describe los procedimientos de backup y recuperación para PEPAdb. Los backups automáticos son manejados por Hetzner Cloud, que es el método principal y recomendado. También se incluyen procedimientos de backup manual para casos específicos.

## Backups Automáticos de Hetzner (Método Principal)

### Configuración de Hetzner

- **Backups Automáticos**: Hetzner Cloud proporciona backups automáticos diarios de todo el servidor.
- **Retención**: Los backups se mantienen durante 7 días.
- **Cobertura**: Incluye todo el sistema, incluyendo la configuración y los volúmenes de Docker.
- **Gestión**: Se gestionan completamente desde el panel de control de Hetzner Cloud.

### Recuperación desde Backup de Hetzner

La recuperación de un backup de Hetzner se realiza directamente desde su panel de control y restaurará el servidor completo a un estado anterior.

## Backups Manuales (Opcional)

Puedes realizar backups manuales si necesitas un control más granular o backups adicionales.

### 1. Backup de Configuración

Esto guarda los archivos de configuración más importantes.

```bash
# Crear backup de la configuración
tar -czf pepadb-config-$(date +%Y%m%d).tar.gz \
    docker-compose.yml \
    .env \
    nginx/certs/
```

### 2. Backup de Volúmenes Docker

Esto guarda los datos persistentes de PostgreSQL y GeoServer.

```bash
# Backup del volumen de PostgreSQL
docker run --rm -v pepadb_postgres_data:/data -v $(pwd):/backup \
    alpine tar -czf /backup/pepadb-postgres-$(date +%Y%m%d).tar.gz -C /data .

# Backup del volumen de GeoServer
docker run --rm -v pepadb_geoserver_data:/data -v $(pwd):/backup \
    alpine tar -czf /backup/pepadb-geoserver-$(date +%Y%m%d).tar.gz -C /data .
```

## Recuperación desde Backup Manual

### 1. Restaurar Configuración

```bash
# Extraer archivos de configuración
tar -xzf pepadb-config-YYYYMMDD.tar.gz
```

### 2. Restaurar Volúmenes Docker

```bash
# Parar los servicios
docker compose down

# Restaurar volumen de PostgreSQL
docker run --rm -v pepadb_postgres_data:/data -v $(pwd):/backup \
    alpine tar -xzf /backup/pepadb-postgres-YYYYMMDD.tar.gz -C /data

# Restaurar volumen de GeoServer
docker run --rm -v pepadb_geoserver_data:/data -v $(pwd):/backup \
    alpine tar -xzf /backup/pepadb-geoserver-YYYYMMDD.tar.gz -C /data

# Reiniciar los servicios
docker compose up -d
```

### 3. Verificación Post-Recuperación

```bash
# Verificar que los servicios están funcionando
docker compose ps

# Verificar la base de datos
docker exec pepadb_postgres psql -U pepadb -d pepadb -c "SELECT COUNT(*) FROM pepadb.full_joint;"

# Verificar GeoServer (puede tardar en iniciar)
curl -u admin:geoserver https://localhost/geoserver/web/
```

## Contacto y Soporte

### Para Problemas de Backup o Recuperación

- **Email**: rmarin@sftec.es
- **Asunto**: "Problema Backup/Recuperación PEPAdb"

### Para Recuperación de Emergencia

- **Email**: rmarin@sftec.es
- **Asunto**: "Emergencia Recuperación PEPAdb"

---

**Nota**: Los backups automáticos de Hetzner son la principal protección del sistema. Los backups manuales son complementarios.
