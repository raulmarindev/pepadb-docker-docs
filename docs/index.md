# Documentación de Entrega - PEPAdb

## Información del Proyecto

**Proyecto**: PEPAdb (Prehistoric Europe's Personal Adornment database)  
**Cliente**: Universidad de Sevilla - Equipo QUANTAS  
**Responsable Técnico**: Carlos P. Odriozola Lloret (codriozola@us.es)  
**Soporte Técnico**: Raúl (rmarin@sftec.es)

## Descripción General

PEPAdb es una plataforma web para la gestión y visualización de datos arqueológicos sobre adornos personales prehistóricos en Europa. El sistema se despliega con Docker e incluye:

- Una **base de datos PostgreSQL** con los datos arqueológicos.
- Un **visualizador de mapas (Geoviewer)** para explorar datos espaciales.
- Una **interfaz de consulta** para buscar y filtrar los datos.
- Una **página web principal** con información del proyecto.

## Estructura de la Documentación

### 📖 Manuales de Usuario

- **[Guía de Navegación Web](manuales-usuario/guia-navegacion-web.md)**: Cómo usar la plataforma web.
- **[Manual del Geoviewer](manuales-usuario/manual-geoviewer.md)**: Uso del visualizador de mapas.
- **[Manual de la Base de Datos](manuales-usuario/manual-base-datos.md)**: Consulta de datos arqueológicos.
- **[Guía de Descarga de Datos](manuales-usuario/guia-descarga-datos.md)**: Cómo descargar los datos.

### 🔧 Manuales de Administración y Técnicos

- **[Mantenimiento Rutinario](manuales-tecnicos/mantenimiento-rutinario.md)**: Tareas de verificación y mantenimiento.
- **[Despliegue Inicial](manuales-administracion/despliegue-inicial.md)**: Guía para desplegar la aplicación.
- **[Configuración del Servidor](manuales-administracion/configuracion-servidor.md)**: Requisitos y configuración del servidor.
- **[Configuración de Docker](manuales-administracion/configuracion-docker.md)**: Detalles del `docker-compose.yml`.
- **[Configuración SSL](manuales-administracion/configuracion-ssl.md)**: Gestión de certificados SSL.
- **[Backup y Recuperación](manuales-administracion/backup-recuperacion.md)**: Gestión de copias de seguridad.
- **[Actualizaciones](manuales-administracion/actualizaciones.md)**: Cómo actualizar el sistema.
- **[Procedimientos de Emergencia](manuales-administracion/procedimientos-emergencia.md)**: Qué hacer en caso de problemas críticos.

### 📊 Gestión de Datos

- **[Guía de Gestión de Datos](gestion-datos/guia-gestion-datos.md)**: Cómo actualizar los datos fuente (CSVs).
- **[Estructura de la Base de Datos](gestion-datos/estructura-base-datos.md)**: Explicación de las tablas y relaciones.

### 📞 Contacto y Soporte

- **[Información de Contacto](contacto-soporte.md)**: A quién y cómo contactar.

## Acceso al Sistema

- **Página Principal**: `https://pepadb.us.es/`
- **Geoviewer**: `https://pepadb.us.es/geoviewer`
- **Base de Datos**: `https://pepadb.us.es/database`
- **GeoServer**: `https://pepadb.us.es/geoserver` (Credenciales en `.env`)

## Información Técnica

- **Servidor**: Hetzner Cloud
- **Tecnologías**: Docker, PostgreSQL/PostGIS, GeoServer, Nginx
- **Backups**: Automáticos y diarios, gestionados por Hetzner.
- **Soporte**: Survey & Foresee Technologies S.L.L. (rmarin@sftec.es)

---

**Última actualización**: Octubre 2024  
**Versión**: 1.0
