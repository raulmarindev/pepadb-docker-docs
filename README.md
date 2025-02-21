# PEPAdb Docker Setup

Dockerized version of PEPAdb (Prehistoric Europe's Personal Adornment database).

## Components

- PostgreSQL 17.2 + PostGIS 3.5.2
- GeoServer 2.26.2
- Nginx 1.26.3

## Prerequisites

- Docker
- Docker Compose (Note: `docker-compose` is deprecated, use `docker compose` instead)

## Quick Start

1. Copy `.env.example` to `.env` and adjust values
2. Run `docker compose up -d`
3. Access applications:
   - Geoviewer: http://localhost/geoviewer
   - Database: http://localhost/database
   - GeoServer: http://localhost/geoserver

## Directory Structure

```
pepadb-docker/
├── postgres/       # PostgreSQL + PostGIS container
│   ├── Dockerfile
│   └── init/      # Database initialization scripts
├── geoserver/     # GeoServer container
│   ├── Dockerfile
│   └── config/    # GeoServer configuration
└── nginx/         # Nginx + Static files container
    ├── Dockerfile
    ├── conf/      # Nginx configuration
    └── html/      # Static web files
```

## Environment Variables

Copy `.env.example` to `.env` and configure:

```bash
# PostgreSQL
POSTGRES_USER=pepadb
POSTGRES_PASSWORD=your_secure_password
POSTGRES_DB=pepadb

# GeoServer
GEOSERVER_ADMIN_PASSWORD=your_secure_password
```

## Data Persistence

Data is persisted in Docker volumes:

- `postgres_data`: PostgreSQL data
- `geoserver_data`: GeoServer configuration and data

## Development

For local development:

1. Clone this repository
2. Copy your SQL files to `postgres/init/`
3. Copy your web files to `nginx/html/`
4. Configure environment variables
5. Run `docker compose up -d`

## Operations

### Common Commands

```bash
# Stop containers and remove volumes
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

### Standard Deployment Path

```bash
cd /opt/pepadb-docker/
docker compose down -v
docker compose up -d --build
```

## Maintenance

### Backup

```bash
# Backup PostgreSQL data
docker exec pepadb_postgres pg_dump -U pepadb pepadb > backup.sql

# Backup GeoServer data
docker cp pepadb_geoserver:/opt/geoserver/data_dir ./geoserver_backup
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

### Troubleshooting

1. If containers fail to start, check logs:

```bash
docker compose logs -f
```

2. For database connection issues, verify PostgreSQL is healthy:

```bash
docker compose ps
docker exec pepadb_postgres pg_isready -U pepadb
```

3. For GeoServer issues, check its logs specifically:

```bash
docker compose logs -f geoserver
```
