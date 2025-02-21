# PostgreSQL + PostGIS Container

PostgreSQL 17.2 with PostGIS 3.5.2 extension for PEPAdb.

## Configuration

Database initialization happens automatically through scripts in `init/` directory.

### Environment Variables

Required in `.env`:

- `POSTGRES_USER`: Database user (default: pepadb)
- `POSTGRES_PASSWORD`: Database password
- `POSTGRES_DB`: Database name (default: pepadb)

### Data Persistence

Data is stored in the `postgres_data` volume.

### Initialization

1. Database is created using `POSTGRES_DB`
2. PostGIS extensions are enabled
3. Schema and data are imported from `init/scriptPepaDB.sql`

## Maintenance

### Backup

```bash
# Create backup
docker exec pepadb_postgres pg_dump -U pepadb pepadb > backup.sql

# Restore backup
docker exec -i pepadb_postgres psql -U pepadb pepadb < backup.sql
```

### Logs

```bash
# View logs
docker-compose logs -f postgres
```
