# PEPAdb Docker Setup

Dockerized version of PEPAdb (Prehistoric Europe's Personal Adornment database) - a comprehensive database and visualization system for archaeological data about prehistoric personal adornments in Europe.

## Project Overview

PEPAdb is a research project focused on elements of personal adornment in Late Prehistory, made from rare and exotic raw materials. This dockerized setup provides:

- A PostgreSQL database with PostGIS extension for storing archaeological data
- A GeoServer instance for serving spatial data
- Web applications for visualizing and querying the data:
  - Interactive map viewer (Geoviewer)
  - Searchable database interface
  - Project homepage

### Architecture Diagram

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│             │     │             │     │             │
│    Nginx    │────▶│  GeoServer  │────▶│  PostgreSQL │
│             │     │             │     │             │
└─────────────┘     └─────────────┘     └─────────────┘
       │                                       ▲
       │                                       │
       ▼                                       │
┌─────────────────────────────────────────────┘
│
▼
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│             │     │             │     │             │
│  Geoviewer  │     │  Database   │     │    Home     │
│             │     │             │     │             │
└─────────────┘     └─────────────┘     └─────────────┘
```

## Components

- **PostgreSQL 17.2 + PostGIS 3.5.2**: Spatial database storing archaeological data
- **GeoServer 2.26.2**: OGC-compliant server for sharing geospatial data
- **Nginx 1.27.4**: Web server and reverse proxy for the applications

## Prerequisites

- Docker Engine (version 24.0.0+)
- Docker Compose (version 2.20.0+)
- 4GB RAM minimum (8GB recommended)
- 10GB free disk space

## Quick Start

1. Clone this repository:

   ```bash
   git clone https://github.com/your-org/pepadb-docker.git
   cd pepadb-docker
   ```

2. Copy the environment file and adjust values:

   ```bash
   cp .env.example .env
   # Edit .env with your preferred text editor
   ```

3. Start the containers:

   ```bash
   docker compose up -d
   ```

4. Access the applications:
   - Home: http://localhost/
   - Geoviewer: http://localhost/geoviewer
   - Database: http://localhost/database
   - GeoServer: http://localhost/geoserver (admin/password from .env)

## Detailed Directory Structure

```
pepadb-docker/
├── .env.example          # Example environment variables
├── docker-compose.yml    # Docker Compose configuration
├── postgres/             # PostgreSQL + PostGIS container
│   ├── Dockerfile        # PostgreSQL container configuration
│   ├── init/             # Database initialization scripts
│   │   ├── 01-init-schema.sql    # Creates schema and extensions
│   │   └── 02-scriptPepaDB.sql   # Creates tables and loads data
│   └── data/             # CSV data files for import
│       ├── structures.csv
│       ├── sites.csv
│       └── records.csv
├── geoserver/            # GeoServer container
│   ├── Dockerfile        # GeoServer container configuration
│   └── init/             # GeoServer initialization scripts
│       ├── entrypoint.sh # Container entrypoint script
│       └── setup.sh      # GeoServer workspace/layer setup
└── nginx/                # Nginx + Static files container
    ├── Dockerfile        # Nginx container configuration
    ├── conf/             # Nginx configuration
    │   └── conf.d/       # Nginx site configurations
    │       ├── default.conf  # Main site configuration
    │       └── rate_limit.conf # Rate limiting rules
    ├── certs/            # SSL certificates
    └── html/             # Static web files
        ├── home/         # Home page application
        ├── geoviewer/    # Map viewer application
        ├── database/     # Database interface application
        └── assets/       # Shared assets
```

## Environment Variables

Copy `.env.example` to `.env` and configure the following variables:

| Variable                 | Description                          | Default    |
| ------------------------ | ------------------------------------ | ---------- |
| POSTGRES_USER            | PostgreSQL username                  | pepadb     |
| POSTGRES_PASSWORD        | PostgreSQL password                  | _required_ |
| POSTGRES_DB              | PostgreSQL database name             | pepadb     |
| POSTGRES_PORT            | PostgreSQL external port             | 5433       |
| GEOSERVER_ADMIN_USER     | GeoServer admin username             | admin      |
| GEOSERVER_ADMIN_PASSWORD | GeoServer admin password             | _required_ |
| GEOSERVER_PORT           | GeoServer external port              | 8080       |
| INITIAL_MEMORY           | Initial Java heap size for GeoServer | 2G         |
| MAXIMUM_MEMORY           | Maximum Java heap size for GeoServer | 4G         |
| NGINX_PORT               | Nginx HTTP port                      | 80         |

## Data Model

The PostgreSQL database contains the following key tables:

- `full_joint`: Combined archaeological sites and structures with spatial coordinates
- `context`: Archaeological context information (burial contexts, individuals)
- `recsha`: Detailed individual archaeological records/items with measurements
- `radiocarbon`: Radiocarbon and thermoluminescence dating data
- `xrf`: X-Ray Fluorescence elemental analysis data
- `contingency_table`: Pivot table showing frequency of raw materials by site
- `database_table`: Frequency table for the database view

### Entity Relationship Diagram

```
┌─────────────┐       ┌─────────────┐       ┌─────────────┐
│             │       │             │       │             │
│ full_joint  │◄──────┤   context   │◄──────┤   recsha    │
│ (sites+     │       │             │       │ (artifacts) │
│ structures) │       │             │       │             │
└─────────────┘       └─────────────┘       └─────────────┘
       │                     │                     │
       │                     │                     │
       ▼                     ▼                     ▼
┌─────────────┐       ┌─────────────┐       ┌─────────────┐
│             │       │             │       │             │
│ radiocarbon │       │contingency_ │       │     xrf     │
│             │       │   table     │       │             │
│             │       │             │       │             │
└─────────────┘       └─────────────┘       └─────────────┘
                             │
                             ▼
                      ┌─────────────┐
                      │             │
                      │ database_   │
                      │   table     │
                      │             │
                      └─────────────┘
```

## Development

### Local Development Setup

1. Clone this repository
2. Copy your SQL files to `postgres/init/`
3. Copy your CSV data files to `postgres/data/`
4. Copy your web files to `nginx/html/`
5. Configure environment variables in `.env`
6. Run `docker compose up -d`

### Making Changes

- **Database Changes**: Modify SQL scripts in `postgres/init/` and rebuild
- **Web Application Changes**: Modify files in `nginx/html/` directories
- **GeoServer Configuration**: Use the GeoServer web interface or modify `geoserver/init/setup.sh`

### Rebuilding After Changes

```bash
# Rebuild and restart all containers
docker compose down
docker compose up -d --build

# Rebuild and restart a specific container
docker compose up -d --build postgres
```

## Deployment

### Production Deployment

For production deployment, follow these additional steps:

1. Generate proper SSL certificates and replace the self-signed ones in `nginx/certs/`
2. Set strong passwords in the `.env` file
3. Consider setting up a reverse proxy with proper TLS termination
4. Configure regular backups as described in the Maintenance section

### Standard Deployment Path

```bash
# Clone repository
git clone https://github.com/your-org/pepadb-docker.git
cd pepadb-docker

# Configure environment
cp .env.example .env
nano .env  # Edit with your settings

# Deploy
docker compose up -d
```

## Operations

### Common Commands

```bash
# Start containers
docker compose up -d

# Stop containers
docker compose down

# Stop containers and remove volumes (CAUTION: Deletes all data)
docker compose down -v

# Rebuild and start containers
docker compose up -d --build

# View logs for a specific service
docker compose logs -f geoserver

# View logs for all services
docker compose logs -f

# Check container status
docker compose ps
```

## Maintenance

### Backup

```bash
# Backup PostgreSQL data
docker exec pepadb_postgres pg_dump -U pepadb pepadb > backup_$(date +%Y%m%d).sql

# Backup GeoServer data
docker cp pepadb_geoserver:/opt/geoserver_data ./geoserver_backup_$(date +%Y%m%d)

# Create a full backup script
cat > backup.sh << 'EOF'
#!/bin/bash
BACKUP_DIR="./backups/$(date +%Y%m%d)"
mkdir -p $BACKUP_DIR

# Backup PostgreSQL
docker exec pepadb_postgres pg_dump -U pepadb pepadb > $BACKUP_DIR/pepadb_$(date +%Y%m%d).sql

# Backup GeoServer data
docker cp pepadb_geoserver:/opt/geoserver_data $BACKUP_DIR/geoserver_data

# Backup web files
cp -r nginx/html $BACKUP_DIR/html

echo "Backup completed in $BACKUP_DIR"
EOF
chmod +x backup.sh
```

### Restore

```bash
# Restore PostgreSQL backup
docker exec -i pepadb_postgres psql -U pepadb pepadb < backup.sql

# Restore GeoServer data
docker cp ./geoserver_backup pepadb_geoserver:/opt/geoserver_data
docker restart pepadb_geoserver
```

### Logs

```bash
# View container logs
docker compose logs -f

# View logs for specific service
docker compose logs -f [service_name]

# View last 100 lines
docker compose logs --tail=100 -f
```

### Updating

To update the system with a new version:

1. Pull the latest changes from the repository
2. Back up your data
3. Update the containers

```bash
git pull
./backup.sh
docker compose down
docker compose up -d --build
```

## Troubleshooting

### Common Issues

1. **Containers fail to start**

   - Check logs: `docker compose logs -f`
   - Verify environment variables in `.env`
   - Check disk space: `df -h`

2. **Database connection issues**

   - Verify PostgreSQL is healthy: `docker compose ps`
   - Check connection parameters: `docker exec pepadb_postgres pg_isready -U pepadb`
   - Check logs: `docker compose logs postgres`

3. **GeoServer issues**

   - Check logs: `docker compose logs -f geoserver`
   - Verify memory settings in `.env`
   - Try increasing `INITIAL_MEMORY` and `MAXIMUM_MEMORY`

4. **Web application not loading**
   - Check Nginx logs: `docker compose logs nginx`
   - Verify Nginx configuration: `docker exec pepadb_nginx nginx -t`
   - Check browser console for JavaScript errors

### Diagnostic Commands

```bash
# Check container status
docker compose ps

# Check disk space
df -h

# Check memory usage
docker stats

# Check network connectivity between containers
docker exec pepadb_nginx ping postgres
docker exec pepadb_nginx ping geoserver
```

## Contributing

1. Fork the repository
2. Create a feature branch: `git checkout -b feature/my-feature`
3. Commit your changes: `git commit -am 'Add new feature'`
4. Push to the branch: `git push origin feature/my-feature`
5. Submit a pull request

## License

This project is licensed under the Creative Commons Attribution-NonCommercial-ShareAlike 4.0 International License (CC BY-NC-SA 4.0).

## Contact

- Project Leader: Carlos P. Odriozola Lloret (codriozola@us.es)
- Project Website: https://pepadb.us.es/
