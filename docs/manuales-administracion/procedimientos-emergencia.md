# Procedimientos de Emergencia - PEPAdb

## Introducción

Esta guía describe procedimientos básicos para diagnosticar y actuar en caso de emergencias como fallos del sistema o pérdida de datos.

## Tipos de Emergencias Comunes

1.  **Sistema No Responde**: Ningún servicio es accesible.
2.  **Pérdida/Corrupción de Datos**: La base de datos no funciona o los datos son incorrectos.
3.  **Problemas de Seguridad**: Sospecha de acceso no autorizado.
4.  **Rendimiento Crítico**: El sistema está extremadamente lento o inutilizable.

## Procedimientos de Emergencia

### 1. Sistema No Responde

#### Diagnóstico

```bash
# 1. Verificar el estado de los contenedores
docker compose ps

# 2. Revisar los logs para ver si hay errores obvios
docker compose logs

# 3. Comprobar los recursos del sistema (CPU, RAM, disco)
htop
df -h
```

#### Acción Inmediata

```bash
# Intentar reiniciar todos los servicios
docker compose restart

# Si el reinicio no funciona, hacer un reinicio completo
docker compose down
docker compose up -d
```

### 2. Pérdida o Corrupción de Datos

La forma más segura de recuperarse es a través de los **backups automáticos de Hetzner**, que restauran el servidor completo a un estado anterior desde el panel de control de Hetzner.

Si tienes un backup manual reciente, puedes usarlo:

```bash
# 1. Parar el servicio de base de datos
docker compose stop postgres

# 2. Restaurar el volumen de PostgreSQL desde tu backup
docker run --rm -v pepadb_postgres_data:/data -v $(pwd):/backup \
    alpine tar -xzf /backup/pepadb-postgres-YYYYMMDD.tar.gz -C /data

# 3. Reiniciar el servicio de base de datos
docker compose start postgres

# 4. Verificar la integridad de los datos
docker exec pepadb_postgres psql -U pepadb -d pepadb -c "SELECT COUNT(*) FROM pepadb.full_joint;"
```

### 3. Problemas de Seguridad (Sospecha)

#### Acción Inmediata

```bash
# 1. Cambiar inmediatamente todas las contraseñas en el archivo .env
nano .env

# 2. Reiniciar todos los servicios para aplicar las nuevas credenciales
docker compose up -d --force-recreate

# 3. Revisar los logs en busca de actividad sospechosa
docker compose logs nginx | grep "error\|unauthorized"
```

### 4. Problemas de Rendimiento Crítico

#### Diagnóstico

```bash
# Verificar el uso de recursos de los contenedores en tiempo real
docker stats

# Revisar los logs en busca de errores de "timeout" o "slow"
docker compose logs | grep -i "timeout\|slow"
```

#### Acciones Correctivas

```bash
# Limpiar recursos no utilizados de Docker (imágenes, contenedores parados)
docker system prune -f

# Reiniciar el servicio que consume más recursos
docker compose restart [nombre_del_servicio]
```

## Comunicación de Emergencia

En cualquier caso de emergencia, notifica al soporte técnico lo antes posible.

1.  **Contactar Soporte Técnico**: rmarin@sftec.es
2.  **Asunto**: "EMERGENCIA PEPAdb - [Tipo de problema]"
3.  **Incluir**:
    - Descripción del problema.
    - Logs relevantes si es posible (`docker compose logs > logs.txt`).
    - Acciones que ya has tomado.

## Contacto de Emergencia

- **Soporte Técnico**: rmarin@sftec.es
- **Responsable Técnico**: Carlos P. Odriozola Lloret (codriozola@us.es)

---

**Nota**: En caso de emergencia, prioriza la restauración desde los backups de Hetzner y contacta inmediatamente al soporte técnico.
