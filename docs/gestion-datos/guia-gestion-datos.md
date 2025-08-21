# Guía de Gestión de Datos - PEPAdb

## Introducción

Esta guía explica los conceptos básicos sobre cómo se gestionan los datos arqueológicos en PEPAdb.

## Estructura de los Datos

Los datos de PEPAdb se organizan en varias tablas dentro de una base de datos PostgreSQL. Las tablas principales son:

- **`full_joint`**: Contiene información de los sitios y estructuras arqueológicas, incluyendo sus coordenadas.
- **`context`**: Almacena detalles sobre contextos arqueológicos específicos (ej. tumbas).
- **`recsha`**: Contiene registros detallados de artefactos individuales.
- **`radiocarbon`**: Almacena datos de datación por C14.
- **`xrf`**: Contiene datos de análisis de composición elemental (Rayos X).

Para una descripción detallada de cada tabla y sus campos, consulta el documento `estructura-base-datos.md`.

## Actualización de Datos

La base de datos se construye a partir de archivos CSV que se encuentran en el directorio `postgres/data/`. El proceso de actualización de datos se realiza modificando estos archivos CSV y reconstruyendo la base de datos.

### Proceso de Actualización

1.  **Preparar los Datos**: Modifica los archivos CSV en `postgres/data/` con los datos nuevos o corregidos. Asegúrate de que el formato (columnas, separadores) sea consistente.

2.  **Crear un Backup (Recomendado)**: Antes de cualquier cambio, haz un backup manual del volumen de la base de datos.

    ```bash
    docker run --rm -v pepadb_postgres_data:/data -v $(pwd):/backup \
        alpine tar -czf /backup/pepadb-postgres-$(date +%Y%m%d).tar.gz -C /data .
    ```

3.  **Detener y Eliminar Servicios Antiguos**: Para asegurar una reconstrucción limpia, es mejor parar y eliminar los contenedores y el volumen de la base de datos. **¡ADVERTENCIA: Este paso borrará los datos actuales!**

    ```bash
    # Parar y eliminar los contenedores
    docker compose down

    # Eliminar el volumen de la base de datos
    docker volume rm pepadb_postgres_data
    ```

4.  **Reconstruir y Levantar los Servicios**: Este comando reconstruirá la base de datos desde cero usando los archivos CSV actualizados.

    ```bash
    # Reconstruir las imágenes y levantar los servicios
    docker compose up -d --build
    ```

5.  **Verificar los Datos**: Conéctate a la base de datos o usa la interfaz web para asegurarte de que los nuevos datos se han cargado correctamente.
    ```bash
    docker exec pepadb_postgres psql -U pepadb -d pepadb -c "SELECT COUNT(*) FROM pepadb.recsha;"
    ```

## Calidad y Mantenimiento de Datos

- **Calidad**: Es responsabilidad del equipo de investigación asegurar que los datos en los archivos CSV sean correctos, completos y consistentes.
- **Mantenimiento**: El mantenimiento de la base de datos (backups, optimización) es gestionado a nivel de servidor y plataforma (Hetzner).

## Contacto y Soporte

### Para Gestión de Datos

- **Email**: codriozola@us.es
- **Asunto**: "Gestión de Datos PEPAdb"

### Para Problemas Técnicos

- **Email**: rmarin@sftec.es
- **Asunto**: "Problema Técnico Datos PEPAdb"

---

**Nota**: El proceso de actualización de datos es destructivo y reconstruye la base de datos desde cero. Procede con precaución y siempre haz un backup antes.
