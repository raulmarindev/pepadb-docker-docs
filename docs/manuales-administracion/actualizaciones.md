# Procedimientos de Actualización - PEPAdb

## Introducción

Esta guía describe el procedimiento estándar para actualizar PEPAdb.

## Procedimiento General de Actualización

### 1. Preparación

Antes de actualizar, es recomendable hacer un backup de la configuración.

```bash
# Crear backup de la configuración
cp .env .env.backup

# Verificar el estado actual de los servicios
docker compose ps
```

### 2. Actualización de Código

Obtén los últimos cambios del repositorio de Git.

```bash
# Obtener los últimos cambios
git pull origin main
```

### 3. Reconstruir y Reiniciar Contenedores

Reconstruye las imágenes de Docker para aplicar los cambios y reinicia los servicios.

```bash
# Reconstruir las imágenes con los cambios
docker compose build

# Reiniciar los servicios en segundo plano
docker compose up -d
```

### 4. Verificación Post-Actualización

Asegúrate de que todos los servicios funcionan correctamente después de la actualización.

```bash
# Verificar el estado de los servicios
docker compose ps

# Revisar los logs para detectar errores
docker compose logs -f

# Verificar que las aplicaciones web responden
curl -k https://localhost/
curl -k https://localhost/geoviewer
curl -k https://localhost/database
```

## Actualizaciones Específicas

### Actualización de Base de Datos con Cambios de Esquema

Si una actualización incluye cambios en la estructura de la base de datos, se requerirán pasos adicionales.

```bash
# 1. Crear backup de la base de datos
docker exec pepadb_postgres pg_dump -U pepadb pepadb > backup_before_update.sql

# 2. Aplicar los cambios (normalmente reconstruyendo y reiniciando)
docker compose up -d --build postgres

# 3. Ejecutar scripts de migración si los proporciona la actualización
docker exec -i pepadb_postgres psql -U pepadb -d pepadb < migration_script.sql

# 4. Verificar la integridad de los datos
docker exec pepadb_postgres psql -U pepadb -d pepadb -c "SELECT COUNT(*) FROM pepadb.full_joint;"
```

### Actualización de Certificados SSL

```bash
# 1. Copiar los nuevos certificados al directorio 'nginx/certs'
cp nuevo_certificado.pem nginx/certs/fullchain.pem
cp nueva_clave.key nginx/certs/privkey.pem

# 2. Reiniciar Nginx para que cargue los nuevos certificados
docker compose restart nginx

# 3. Verificar la fecha de expiración del nuevo certificado
openssl x509 -in nginx/certs/fullchain.pem -noout -dates
```

## Rollback (Reversión de Cambios)

Si una actualización causa problemas, puedes revertir a un estado anterior.

### Reversión de Código

```bash
# 1. Revertir al commit anterior
git checkout <commit_hash_anterior>

# 2. Reconstruir y reiniciar los servicios
docker compose up -d --build
```

### Reversión de Base de Datos

```bash
# Restaurar desde el backup creado antes de la actualización
docker exec -i pepadb_postgres psql -U pepadb -d pepadb < backup_before_update.sql
```

## Contacto y Soporte

### Para Problemas de Actualización

- **Email**: rmarin@sftec.es
- **Asunto**: "Problema Actualización PEPAdb"

### Para Emergencias

- **Email**: rmarin@sftec.es
- **Asunto**: "Emergencia Actualización PEPAdb"

---

**Nota**: Siempre crear backups antes de realizar actualizaciones importantes. En caso de problemas, usar los procedimientos de rollback.
