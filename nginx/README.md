# Nginx Container

This directory contains the Nginx web server setup for PEPAdb (Prehistoric Europe's Personal Adornment database).

## Overview

The Nginx container serves as both a web server for static content and a reverse proxy for the GeoServer. It hosts three web applications:

1. **Home**: Main landing page for the PEPAdb project
2. **Geoviewer**: Interactive map viewer for visualizing archaeological data
3. **Database**: Searchable database interface for querying archaeological records

## Technical Specifications

- **Version**: Nginx 1.27.4
- **Base Image**: nginx:1.27.4
- **Exposed Ports**: 80 (HTTP) and 443 (HTTPS)
- **SSL/TLS**: Self-signed certificates (for development)

## Directory Structure

```
nginx/
├── Dockerfile        # Container configuration
├── conf/             # Nginx configuration
│   └── conf.d/       # Site configurations
│       ├── default.conf      # Main site configuration
│       └── rate_limit.conf   # Rate limiting rules
├── certs/            # SSL certificates
│   ├── nginx-selfsigned.crt  # Self-signed certificate
│   └── nginx-selfsigned.key  # Private key
└── html/             # Static web files
    ├── home/         # Home page application
    │   ├── index.html        # Main HTML file
    │   ├── css/              # Stylesheets
    │   ├── js/               # JavaScript files
    │   ├── json/             # JSON data files
    │   └── imagenes_app/     # Images
    ├── geoviewer/    # Map viewer application
    │   ├── map.html          # Main HTML file
    │   ├── css/              # Stylesheets
    │   └── js/               # JavaScript files
    ├── database/     # Database interface application
    │   ├── database.html     # Main HTML file
    │   └── css/              # Stylesheets
    └── assets/       # Shared assets
```

## Configuration

### Nginx Configuration

The main Nginx configuration is in `conf/conf.d/default.conf` and includes:

- HTTP to HTTPS redirection
- SSL/TLS configuration
- Reverse proxy for GeoServer
- Static file serving for web applications
- Security headers
- Rate limiting

### SSL/TLS Certificates

The container uses self-signed certificates for development. For production, replace these with proper certificates:

- `certs/nginx-selfsigned.crt`: SSL certificate
- `certs/nginx-selfsigned.key`: Private key

### Rate Limiting

Rate limiting is configured in `conf/conf.d/rate_limit.conf` to protect the API endpoints from abuse.

## Web Applications

### Home Application

The home application serves as the landing page for the PEPAdb project and provides:

- Project overview and information
- Links to the Geoviewer and Database applications
- Information about the research team
- Documentation and resources

**URL**: `http://localhost/`

### Geoviewer Application

The Geoviewer is an interactive map application that visualizes archaeological data:

- Built with Leaflet.js and Bootstrap 5
- Displays archaeological structures on a map
- Provides filtering by raw material
- Allows searching for specific structures
- Supports data export and printing

**URL**: `http://localhost/geoviewer`

**Features**:

- Interactive map with zoom controls
- Search box for finding structures by name
- Pop-up windows with archaeological information
- Filtering by raw material
- Data download options
- Print functionality
- GeoJSON import capability

### Database Application

The Database application provides a searchable interface to the archaeological records:

- Built with Bootstrap 5 and Bootstrap Table
- Allows searching and filtering records
- Supports advanced queries
- Provides data export in multiple formats

**URL**: `http://localhost/database`

**Features**:

- Search box for querying the database
- Advanced search with multiple criteria
- Column selection and sorting
- Pagination controls
- Data export in JSON, XML, CSV, TXT, and SQL formats

## Reverse Proxy Configuration

Nginx serves as a reverse proxy for GeoServer:

- GeoServer is accessible at `http://localhost/geoserver`
- Requests are proxied to the GeoServer container
- Headers are properly set for proxy communication

```nginx
location /geoserver {
    proxy_pass http://geoserver:8080/geoserver;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
}
```

## Maintenance

### Updating Web Applications

To update the web applications:

1. Modify the files in the respective directories:

   - `html/home/` for the Home application
   - `html/geoviewer/` for the Geoviewer application
   - `html/database/` for the Database application

2. Rebuild the container:
   ```bash
   docker compose up -d --build nginx
   ```

### SSL Certificate Management

For production, replace the self-signed certificates with proper ones:

1. Obtain SSL certificates from a certificate authority
2. Place the certificate and key in the `certs/` directory
3. Update the Nginx configuration if necessary
4. Rebuild the container

```bash
# Example using Let's Encrypt certificates
cp /etc/letsencrypt/live/yourdomain.com/fullchain.pem nginx/certs/nginx-selfsigned.crt
cp /etc/letsencrypt/live/yourdomain.com/privkey.pem nginx/certs/nginx-selfsigned.key
chmod 644 nginx/certs/nginx-selfsigned.crt
chmod 600 nginx/certs/nginx-selfsigned.key
docker compose up -d --build nginx
```

### Viewing Logs

```bash
# View Nginx logs
docker compose logs -f nginx

# View Nginx access logs directly from container
docker exec pepadb_nginx cat /var/log/nginx/access.log

# View Nginx error logs directly from container
docker exec pepadb_nginx cat /var/log/nginx/error.log
```

## Troubleshooting

### Common Issues

1. **SSL Certificate Issues**

   - Check certificate and key permissions
   - Verify certificate and key are valid
   - Check Nginx error logs for certificate errors

2. **Reverse Proxy Issues**

   - Verify GeoServer is running: `docker compose ps geoserver`
   - Check Nginx configuration for proxy settings
   - Check network connectivity between containers

3. **Static Content Not Loading**
   - Check file permissions in the container
   - Verify files exist in the correct locations
   - Check browser console for 404 errors

### Diagnostic Commands

```bash
# Check if Nginx is running
docker compose ps nginx

# Check Nginx configuration
docker exec pepadb_nginx nginx -t

# Check Nginx logs
docker compose logs nginx

# Test connectivity to GeoServer
docker exec pepadb_nginx curl -f http://geoserver:8080/geoserver/web/

# List files in web directories
docker exec pepadb_nginx ls -la /usr/share/nginx/html/geoviewer
docker exec pepadb_nginx ls -la /usr/share/nginx/html/database
```

## Development

### Local Development

For local development of web applications:

1. Mount local directories to the container for real-time updates:

   ```yaml
   # In docker-compose.yml
   volumes:
     - ./nginx/html/geoviewer:/usr/share/nginx/html/geoviewer
     - ./nginx/html/database:/usr/share/nginx/html/database
     - ./nginx/html/home:/usr/share/nginx/html/home
   ```

2. Make changes to the files locally
3. Refresh the browser to see changes

### Customizing Nginx Configuration

To customize the Nginx configuration:

1. Modify the configuration files in `conf/conf.d/`
2. Rebuild the container:
   ```bash
   docker compose up -d --build nginx
   ```

### Adding New Web Applications

To add a new web application:

1. Create a new directory in `html/`
2. Add your application files
3. Update the Nginx configuration in `conf/conf.d/default.conf`
4. Rebuild the container
