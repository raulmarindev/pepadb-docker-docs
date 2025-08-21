# Guía de Descarga de Datos - PEPAdb

## Introducción

Esta guía te explica cómo descargar los diferentes tipos de datos disponibles en PEPAdb. Los datos están organizados en diferentes categorías y formatos para facilitar su uso en investigación y análisis.

## Tipos de Datos Disponibles

### 1. Datos Raw (Sin Procesar)

- **Contenido**: Datos originales tal como fueron recopilados
- **Uso**: Para investigadores que necesitan los datos originales
- **Formato**: CSV, JSON, RDF

### 2. Datos Procesados

- **Contenido**: Datos limpios y estandarizados
- **Uso**: Para análisis estadísticos y visualizaciones
- **Formato**: CSV, JSON, RDF

### 3. Metadatos

- **Contenido**: Información sobre los datos (descripción, licencias, etc.)
- **Uso**: Para entender la estructura y origen de los datos
- **Formato**: RDF, JSON

### 4. Datos Geográficos

- **Contenido**: Información espacial de los sitios arqueológicos
- **Uso**: Para análisis geográficos y cartográficos
- **Formato**: GeoJSON, Shapefile

## Acceso a los Datos

### Desde la Página Principal

1. **Ir a la Sección DATA**: Hacer clic en "DATA" en la barra de navegación
2. **Seleccionar Tipo**: Elegir entre "Raw Data", "Processed Data" o "Metadata"
3. **Descargar**: Hacer clic en el enlace de descarga

### URLs Directas

- **Datos Raw**: https://pepadb.us.es/downloads/data/rawdata.zip
- **Datos Procesados**: https://pepadb.us.es/downloads/data/processeddata.zip
- **Metadatos**: https://pepadb.us.es/downloads/metadata/

## Descripción Detallada de los Datos

### Datos Raw (rawdata.zip)

#### Contenido del Archivo

- **full_joint.csv**: Sitios arqueológicos y estructuras con coordenadas
- **context.csv**: Contextos arqueológicos (tumbas, individuos)
- **recsha.csv**: Registros detallados de artefactos
- **radiocarbon.csv**: Datos de datación por carbono 14
- **xrf.csv**: Análisis de fluorescencia de rayos X

#### Estructura de los Datos

```
full_joint.csv:
- id_site: Identificador del sitio
- Site: Nombre del sitio
- Structure: Nombre de la estructura
- Admin0: País
- admin1: Región administrativa 1
- admin2: Región administrativa 2
- x_coord: Longitud
- y_coord: Latitud
- SPD: Período temporal
- Type: Tipo de estructura
```

### Datos Procesados (processeddata.zip)

#### Contenido del Archivo

- **contingency_table.csv**: Tabla de contingencia por material y sitio
- **frequency_table.csv**: Tabla de frecuencias de materiales
- **summary_statistics.csv**: Estadísticas resumidas
- **cleaned_records.csv**: Registros limpios y estandarizados

#### Ventajas de los Datos Procesados

- **Datos Limpios**: Errores corregidos y valores estandarizados
- **Formato Consistente**: Todos los archivos siguen el mismo formato
- **Listos para Análisis**: Preparados para análisis estadístico

### Metadatos

#### Archivos de Metadatos

- **dataset_description.rdf**: Descripción general del conjunto de datos
- **field_definitions.rdf**: Definiciones de campos y variables
- **licensing_info.rdf**: Información sobre licencias de uso
- **data_quality.rdf**: Información sobre la calidad de los datos

#### Información Incluida

- **Descripción**: Qué contienen los datos
- **Origen**: De dónde provienen los datos
- **Metodología**: Cómo fueron recopilados
- **Licencias**: Términos de uso y distribución

## Formatos de Archivo

### CSV (Comma-Separated Values)

- **Uso**: Análisis en Excel, R, Python, SPSS
- **Ventajas**: Fácil de leer y procesar
- **Codificación**: UTF-8 para caracteres especiales

### JSON (JavaScript Object Notation)

- **Uso**: Aplicaciones web, APIs, análisis programático
- **Ventajas**: Estructura jerárquica, fácil de procesar
- **Formato**: Datos estructurados en pares clave-valor

### RDF (Resource Description Framework)

- **Uso**: Web semántica, integración de datos
- **Ventajas**: Estándar para metadatos, interoperabilidad
- **Formato**: Datos en formato de tripletes

### GeoJSON

- **Uso**: Sistemas de información geográfica, mapas web
- **Ventajas**: Formato estándar para datos geográficos
- **Contenido**: Geometrías y atributos espaciales

## Proceso de Descarga

### Paso a Paso

1. **Seleccionar Tipo**: Elegir el tipo de datos que necesitas
2. **Hacer Clic en Descarga**: El archivo comenzará a descargarse
3. **Esperar Descarga**: Dependiendo del tamaño, puede tardar unos minutos
4. **Verificar Archivo**: Comprobar que el archivo se descargó correctamente
5. **Descomprimir**: Extraer el contenido del archivo ZIP

### Verificación de Descarga

- **Tamaño del Archivo**: Verificar que el tamaño sea correcto
- **Integridad**: Comprobar que el archivo no esté corrupto
- **Contenido**: Abrir el archivo para verificar que contiene los datos esperados

## Uso de los Datos

### Para Investigadores

#### Análisis Estadístico

1. **Importar en R**: Usar `read.csv()` para archivos CSV
2. **Importar en Python**: Usar `pandas.read_csv()` para archivos CSV
3. **Importar en SPSS**: Abrir directamente archivos CSV
4. **Importar en Excel**: Abrir archivos CSV directamente

#### Análisis Geográfico

1. **QGIS**: Importar archivos GeoJSON o CSV con coordenadas
2. **ArcGIS**: Usar archivos Shapefile o CSV con coordenadas
3. **R (spatial)**: Usar paquetes como `sf` o `sp`

### Para Estudiantes

#### Trabajos Académicos

1. **Análisis Exploratorio**: Usar datos procesados para análisis básicos
2. **Visualizaciones**: Crear gráficos y mapas con los datos
3. **Reportes**: Incluir los datos en trabajos y presentaciones

### Para Desarrolladores

#### Integración en Aplicaciones

1. **APIs**: Usar datos JSON para alimentar aplicaciones web
2. **Bases de Datos**: Importar datos CSV en bases de datos
3. **Visualizaciones**: Usar GeoJSON para mapas interactivos

## Licencias y Uso

### Licencia Creative Commons

- **Tipo**: CC BY-NC-SA 4.0
- **Atribución**: Debes citar la fuente de los datos
- **No Comercial**: No puedes usar los datos para fines comerciales
- **Compartir Igual**: Si modificas los datos, debes usar la misma licencia

### Cómo Citar

```
PEPAdb (Prehistoric Europe's Personal Adornment database).
Carlos P. Odriozola Lloret et al.
Universidad de Sevilla.
https://pepadb.us.es/
```

### Restricciones de Uso

- **Investigación**: Uso libre para investigación académica
- **Educación**: Uso libre para fines educativos
- **Comercial**: Requiere autorización específica
- **Redistribución**: Debes mantener la licencia original

## Solución de Problemas

### La Descarga No Funciona

1. **Verificar Conexión**: Comprobar conexión a internet
2. **Cambiar Navegador**: Probar con Chrome o Firefox
3. **Deshabilitar Bloqueadores**: Desactivar bloqueadores de anuncios
4. **Usar Enlace Directo**: Copiar y pegar la URL en el navegador

### El Archivo Está Corrupto

1. **Descargar de Nuevo**: Intentar la descarga otra vez
2. **Verificar Tamaño**: Comprobar que el archivo tiene el tamaño correcto
3. **Cambiar Navegador**: Probar con un navegador diferente
4. **Contactar Soporte**: Si el problema persiste

### Problemas con el Formato

1. **Verificar Codificación**: Asegurar que el archivo está en UTF-8
2. **Usar Software Apropiado**: Usar programas que soporten el formato
3. **Convertir Formato**: Usar herramientas de conversión si es necesario

### El Archivo Es Muy Grande

1. **Verificar Espacio**: Comprobar espacio disponible en disco
2. **Descarga Incremental**: Descargar archivos individuales si es posible
3. **Usar Gestor de Descargas**: Usar un gestor de descargas para archivos grandes

## Contacto y Soporte

### Para Problemas de Descarga

- **Email**: rmarin@sftec.es
- **Asunto**: "Problema descarga datos PEPAdb"

### Para Dudas sobre Datos

- **Email**: codriozola@us.es
- **Asunto**: "Consulta datos PEPAdb"

### Para Solicitar Datos Específicos

- **Email**: codriozola@us.es
- **Asunto**: "Solicitud datos específicos PEPAdb"
- **Incluir**: Descripción detallada de los datos necesarios

---

**Nota**: Esta guía está diseñada para usuarios con conocimientos técnicos mínimos. Si necesitas ayuda adicional, no dudes en contactar con el soporte técnico.

