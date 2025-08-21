# Estructura de la Base de Datos - PEPAdb

## Introducción

Este documento describe la estructura de la base de datos PostgreSQL de PEPAdb.

## Esquema General

- **Nombre de la Base de Datos**: `pepadb`
- **Esquema Principal**: `pepadb`
- **Extensión Clave**: PostGIS (para datos espaciales)

## Tablas Principales

### 1. `full_joint`

Combina información de sitios arqueológicos y estructuras con datos espaciales. Es la tabla central para las localizaciones.

- `id`: SERIAL PRIMARY KEY
- `id_site`: Identificador del sitio
- `id_structure`: Identificador de la estructura
- `Site`: Nombre del sitio
- `Structure`: Nombre de la estructura
- `Admin0`, `admin1`, `admin2`, `admin3`: Divisiones administrativas (país, región, etc.)
- `x_coord`, `y_coord`: Coordenadas geográficas
- `SPD`: Período temporal (Summed Probability Distribution)
- `Type`, `Subtype`: Tipo y subtipo de estructura
- `geom_point`: Geometría espacial (PostGIS Point)

### 2. `context`

Almacena información sobre contextos arqueológicos específicos (ej. tumbas, individuos).

- `id_context`: PRIMARY KEY
- `id_site`: Referencia a `full_joint`
- `id_structure`: Referencia a `full_joint`
- `Contexto`: Descripción del contexto
- `NMI_context`: Número mínimo de individuos
- `Sexo`, `Edad`: Información del individuo (si aplica)

### 3. `recsha`

Registros detallados de artefactos individuales.

- `id`: SERIAL PRIMARY KEY
- `id_inv`: Número de inventario del artefacto
- `id_site`: Referencia a `full_joint`
- `id_context`: Referencia a `context`
- `type`: Tipo de artefacto (ej. "Bead")
- `raw.material`: Material del artefacto (ej. "Shell")
- `height.max`, `width.max`, `weight`: Medidas del artefacto

### 4. `radiocarbon`

Datos de datación por carbono 14.

- `id_radiocarbon`: PRIMARY KEY
- `id_site`: Referencia a `full_joint`
- `C14-BP`: Edad radiocarbónica en años Before Present
- `C14-SD`: Desviación estándar
- `mat`: Material datado

### 5. `xrf`

Resultados de análisis de fluorescencia de rayos X (composición elemental).

- `Name`: PRIMARY KEY
- `Inv. Pieza`: Referencia al artefacto en `recsha`
- `Site`: Sitio arqueológico
- `Mg`, `Al`, `Si`, `Fe`, etc.: Concentraciones elementales
- `Materia Prima`: Identificación de la materia prima

## Vistas Optimizadas

### `contingency_table`

Vista optimizada para el Geoviewer que agrega el número de artefactos por material para cada estructura.

## Usuarios y Permisos

La base de datos está configurada con tres roles:

1.  **`pepadb`**: Usuario principal con permisos de administrador.
2.  **`reader`**: Usuario de solo lectura, usado por la API pública para consultas.
3.  **`editor`**: Usuario con permisos para modificar datos (reservado para futuras aplicaciones de gestión).

## Contacto y Soporte

### Para Consultas sobre la Estructura

- **Email**: codriozola@us.es
- **Asunto**: "Consulta Estructura DB PEPAdb"

### Para Problemas Técnicos

- **Email**: rmarin@sftec.es
- **Asunto**: "Problema Técnico DB PEPAdb"

---

**Nota**: Esta es una descripción simplificada. Para detalles completos, consultar los scripts SQL de inicialización en `postgres/init/`.
