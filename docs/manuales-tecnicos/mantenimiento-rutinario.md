# Mantenimiento Rutinario - PEPAdb

## Introducción

Este manual describe las tareas de mantenimiento y verificación que se deben realizar para asegurar el correcto funcionamiento del sistema PEPAdb.

## Verificación Semanal

Es recomendable realizar las siguientes comprobaciones una vez por semana.

### 1. Verificar el Estado del Sistema

Abre un navegador web y comprueba que las principales aplicaciones funcionan correctamente:

- **Página Principal**: Carga y se muestra bien en `https://pepadb.us.es/`
- **Geoviewer**: El mapa carga y muestra los puntos arqueológicos en `https://pepadb.us.es/geoviewer`
- **Base de Datos**: La tabla de datos carga y permite búsquedas en `https://pepadb.us.es/database`
- **Descargas**: Los archivos de datos se pueden descargar desde la sección "DATA".

### 2. Verificar el Rendimiento

- **Tiempos de carga**: Las páginas deberían cargar en menos de 10-15 segundos.
- **Si el sistema va lento**:
  1.  Verifica tu propia conexión a internet.
  2.  Prueba en un navegador diferente (Chrome, Firefox).
  3.  Si el problema persiste, contacta a soporte técnico.

## Mantenimiento Técnico (Mensual)

Estas tareas requieren acceso al servidor y deben ser realizadas por un administrador.

### 1. Actualizar el Sistema Operativo

Mantén el servidor actualizado para recibir parches de seguridad.

```bash
# Actualizar la lista de paquetes y aplicar actualizaciones
sudo apt update && sudo apt upgrade -y
```

### 2. Limpiar Recursos de Docker

Elimina imágenes y contenedores no utilizados para liberar espacio en disco.

```bash
# Eliminar imágenes de Docker que no estén en uso
docker image prune -f

# Eliminar contenedores parados
docker container prune -f
```

### 3. Verificar el Estado de los Contenedores

```bash
# Comprobar que todos los servicios están corriendo y saludables ('Up' y 'healthy')
docker compose ps

# Revisar los logs en busca de errores recientes
docker compose logs --tail 100
```

### 4. Verificar Backups de Hetzner

Asegúrate de que los backups automáticos de Hetzner están activados y se están realizando correctamente desde el panel de control de Hetzner Cloud.

## Indicadores de Problemas

Contacta a soporte técnico si observas alguno de los siguientes problemas de forma persistente:

- ❌ La web no carga o muestra errores (ej. Error 500).
- ❌ Las aplicaciones (Geoviewer, Base de Datos) no funcionan.
- ❌ Los datos no se pueden descargar.
- ❌ El rendimiento del sistema es consistentemente muy lento.

## Contacto con Soporte

- **Soporte Técnico**: rmarin@sftec.es
- **Consultas de Datos**: codriozola@us.es

---

**Nota**: Este manual está diseñado para usuarios con conocimientos técnicos básicos. Para problemas complejos, contacta siempre con el soporte técnico.
