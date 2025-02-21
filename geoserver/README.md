# GeoServer Container

GeoServer 2.26.2 for PEPAdb.

## Configuration

GeoServer configuration is stored in the `config` directory and mounted as a volume.

### Environment Variables

Required in `.env`:

- `GEOSERVER_ADMIN_USER`: Admin username (default: admin)
- `GEOSERVER_ADMIN_PASSWORD`: Admin password

### Data Persistence

Configuration is persisted in Docker volume:

- `geoserver_data`: GeoServer data directory

### Initial Setup

1. Workspace: pepadb
2. Store: PostgreSQL connection to pepadb database
3. Layers published from structures_rawmaterial table
4. CORS enabled for web services

## Maintenance

### Backup

```bash
# Backup GeoServer data directory
docker cp pepadb_geoserver:/opt/geoserver/data_dir ./geoserver_backup
```

### Logs

```bash
# View logs
docker-compose logs -f geoserver
```
