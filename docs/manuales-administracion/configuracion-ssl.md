# Configuración SSL/TLS - PEPAdb

## Introducción

Esta guía describe la configuración SSL/TLS para PEPAdb, incluyendo la generación de certificados y la configuración de Nginx.

## Configuración SSL en Nginx

### Configuración Actual

El archivo `nginx/conf/conf.d/default.conf` incluye la siguiente configuración SSL:

```nginx
server {
    listen 443 ssl http2 default_server;
    listen [::]:443 ssl http2 default_server;
    server_name _;

    # SSL configuration
    ssl_certificate /etc/nginx/certs/fullchain.pem;
    ssl_certificate_key /etc/nginx/certs/privkey.pem;
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers ECDHE-ECDSA-AES128-GCM-SHA256:ECDHE-RSA-AES128-GCM-SHA256:ECDHE-ECDSA-AES256-GCM-SHA384:ECDHE-RSA-AES256-GCM-SHA384:ECDHE-ECDSA-CHACHA20-POLY1305:ECDHE-RSA-CHACHA20-POLY1305:DHE-RSA-AES128-GCM-SHA256:DHE-RSA-AES256-GCM-SHA384;
    ssl_prefer_server_ciphers off;

    # Security headers
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-XSS-Protection "1; mode=block" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header Referrer-Policy "strict-origin-when-cross-origin" always;
    add_header Content-Security-Policy "default-src 'self' https: data: 'unsafe-inline' 'unsafe-eval';" always;
    add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;
}
```

## Gestión de Certificados

### 1. Certificados Autofirmados (Desarrollo)

Para entornos de desarrollo y pruebas, puedes generar un certificado autofirmado:

```bash
# Generar certificado autofirmado
openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout nginx/certs/privkey.pem \
  -out nginx/certs/fullchain.pem \
  -subj "/C=ES/ST=Sevilla/L=Sevilla/O=PEPAdb/OU=Development/CN=localhost"
```

### 2. Certificados de Producción

Para entornos de producción, debes obtener un certificado de una autoridad de certificación (CA) como Let's Encrypt o un proveedor comercial.

```bash
# Copiar los certificados al directorio correcto
sudo cp tu_certificado.pem nginx/certs/fullchain.pem
sudo cp tu_clave_privada.key nginx/certs/privkey.pem

# Configurar permisos seguros
sudo chmod 600 nginx/certs/privkey.pem
sudo chmod 644 nginx/certs/fullchain.pem

# Reiniciar Nginx para aplicar los cambios
docker compose restart nginx
```

## Headers de Seguridad

Los siguientes headers de seguridad ya están configurados en Nginx para mejorar la protección:

- **X-Frame-Options**: Previene clickjacking.
- **X-XSS-Protection**: Activa la protección contra Cross-Site Scripting (XSS).
- **X-Content-Type-Options**: Evita que el navegador interprete archivos con un tipo MIME diferente al declarado.
- **Referrer-Policy**: Controla cuánta información de referencia se incluye con las solicitudes.
- **Content-Security-Policy (CSP)**: Ayuda a prevenir ataques XSS y de inyección de datos.
- **Strict-Transport-Security (HSTS)**: Fuerza a los navegadores a usar conexiones HTTPS.

## Redirección HTTP a HTTPS

La configuración de Nginx incluye una redirección para todo el tráfico del puerto 80 (HTTP) al 443 (HTTPS), asegurando una conexión cifrada.

```nginx
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    server_name _;

    # Redirigir todo el tráfico HTTP a HTTPS
    return 301 https://$host$request_uri;
}
```

## Verificación de Configuración SSL

### 1. Verificar Sintaxis de Nginx

```bash
# Verificar que la sintaxis de configuración es correcta
docker exec pepadb_nginx nginx -t
```

### 2. Verificar Certificados

```bash
# Verificar la fecha de expiración de tu certificado
openssl x509 -in nginx/certs/fullchain.pem -noout -dates
```

### 3. Verificar Conexión

```bash
# Verificar los headers de respuesta (busca HSTS y otros)
curl -I https://localhost/
```

## Renovación de Certificados

La renovación de certificados depende de tu proveedor.

- **Let's Encrypt**: Se puede automatizar con `certbot`.
- **Comerciales**: Sigue las instrucciones de tu proveedor para renovar y reemplaza los archivos de certificado en el servidor.

Después de renovar, siempre reinicia Nginx:

```bash
docker compose restart nginx
```

## Solución de Problemas SSL

### Errores Comunes

#### 1. Error de Certificado o Clave

Asegúrate de que los archivos `fullchain.pem` y `privkey.pem` son correctos y coinciden.

```bash
# Compara el módulo del certificado y la clave (deben ser iguales)
openssl x509 -noout -modulus -in nginx/certs/fullchain.pem | openssl md5
openssl rsa -noout -modulus -in nginx/certs/privkey.pem | openssl md5
```

#### 2. Error de Permisos

Verifica que los permisos de los archivos de certificado son correctos.

```bash
# Verificar permisos
ls -la nginx/certs/

# Corregir permisos si es necesario
chmod 600 nginx/certs/privkey.pem
chmod 644 nginx/certs/fullchain.pem
```

## Contacto y Soporte

### Para Problemas de SSL

- **Email**: rmarin@sftec.es
- **Asunto**: "Problema SSL PEPAdb"

### Para Consultas Técnicas

- **Email**: codriozola@us.es
- **Asunto**: "Consulta Técnica SSL PEPAdb"

---

**Nota**: Esta configuración SSL está optimizada para el entorno de producción de PEPAdb.
