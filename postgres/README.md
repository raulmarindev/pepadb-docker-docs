# PostgreSQL + PostGIS Container

This directory contains the PostgreSQL database setup with PostGIS extension for PEPAdb (Prehistoric Europe's Personal Adornment database).

## Overview

The database stores archaeological data about prehistoric personal adornments, including:

- Archaeological structures with spatial coordinates
- Archaeological sites
- Individual archaeological records/items
- Raw material frequencies and distributions

## Technical Specifications

- **Base Image**: PostgreSQL 17.2 with PostGIS 3.5.2
- **Exposed Port**: 5432 (mapped to `POSTGRES_PORT` from .env)
- **Data Volume**: `postgres_data` Docker volume

## Directory Structure

```
postgres/
├── Dockerfile        # Container configuration
├── init/             # Database initialization scripts
│   ├── 01-init-schema.sql    # Creates schema and extensions
│   └── 02-scriptPepaDB.sql   # Creates tables and loads data
└── data/             # CSV data files for import
    ├── structures.csv  # Archaeological structures data
    ├── sites.csv       # Archaeological sites data
    └── records.csv     # Archaeological records data
```

## Database Schema

The database uses a schema named `pepadb` and contains the following tables:

### Primary Tables

1. **sites**

   - `id` (NUMERIC, PK): Site identifier
   - `site` (VARCHAR): Site name

2. **structures**

   - `id` (VARCHAR, PK): Structure identifier
   - `id_site` (NUMERIC, FK): Reference to sites.id
   - `structure` (VARCHAR): Structure name
   - `country` (VARCHAR): Country
   - `adm1` (VARCHAR): Administrative level 1
   - `adm2` (VARCHAR): Administrative level 2
   - `millennium` (VARCHAR): Millennium classification
   - `struc_type` (VARCHAR): Structure type
   - `x_coord` (NUMERIC): Longitude
   - `y_coord` (NUMERIC): Latitude
   - `geom` (GEOMETRY): PostGIS Point geometry

3. **records**
   - `id_inv` (VARCHAR, PK): Inventory identifier
   - `id_structure` (VARCHAR, FK): Reference to structures.id
   - `type` (VARCHAR): Artifact type
   - `raw_material` (VARCHAR): Raw material

### Derived Tables

4. **struc_record**

   - Cross-join between structures and records
   - Contains all fields from both tables

5. **contingency_table**

   - Pivot table showing frequency of raw materials by structure
   - Used by the GeoViewer application

6. **database_table**
   - Frequency table for the database interface
   - Used by the Database application

## Entity Relationship Diagram

```
┌───────────┐       ┌───────────┐       ┌───────────┐
│           │       │           │       │           │
│   sites   │◄──────┤ structures│◄──────┤  records  │
│           │       │           │       │           │
└───────────┘       └───────────┘       └───────────┘
                          │                   │
                          │                   │
                          ▼                   │
                    ┌───────────┐            │
                    │           │            │
                    │struc_record│◄───────────┘
                    │           │
                    └───────────┘
                          │
                          │
          ┌───────────────┴───────────────┐
          │                               │
          ▼                               ▼
    ┌───────────┐                   ┌───────────┐
    │           │                   │           │
    │contingency│                   │ database  │
    │  _table   │                   │  _table   │
    └───────────┘                   └───────────┘
```

## Configuration

### Environment Variables

Required in `.env`:

| Variable          | Description           | Default    |
| ----------------- | --------------------- | ---------- |
| POSTGRES_USER     | Database username     | pepadb     |
| POSTGRES_PASSWORD | Database password     | _required_ |
| POSTGRES_DB       | Database name         | pepadb     |
| POSTGRES_PORT     | External port mapping | 5433       |

### Initialization Process

When the container starts for the first time:

1. PostgreSQL creates the database specified by `POSTGRES_DB`
2. Scripts in `init/` are executed in alphabetical order:
   - `01-init-schema.sql`: Creates the `pepadb` schema and enables PostGIS
   - `02-scriptPepaDB.sql`: Creates tables and imports data from CSV files

The initialization process:

1. Creates the database schema and enables PostGIS extension
2. Creates the primary tables (structures, sites, records)
3. Imports data from CSV files in the `data/` directory
4. Creates foreign key relationships between tables
5. Creates derived tables for the web applications
6. Sets up necessary permissions and functions

## Data Files

The `data/` directory contains CSV files that are imported during initialization:

- `structures.csv`: Contains archaeological structures with spatial coordinates
- `sites.csv`: Contains archaeological sites
- `records.csv`: Contains individual archaeological records/items

### CSV File Format

#### structures.csv

```
id,id_site,structure,country,adm1,adm2,millennium,struc_type,x_coord,y_coord
STR001,1,Example Structure,Spain,Andalusia,Seville,3rd BCE,Burial,-5.9731,37.3828
...
```

#### sites.csv

```
id,site
1,Example Site
...
```

#### records.csv

```
id_inv,id_structure,type,raw_material
INV001,STR001,Bead,Amber
...
```

## Maintenance

### Connecting to the Database

```bash
# Connect using psql client
docker exec -it pepadb_postgres psql -U pepadb -d pepadb

# Connect using external client
psql -h localhost -p 5433 -U pepadb -d pepadb
```

### Backup and Restore

```bash
# Create backup
docker exec pepadb_postgres pg_dump -U pepadb pepadb > backup_$(date +%Y%m%d).sql

# Restore backup
docker exec -i pepadb_postgres psql -U pepadb pepadb < backup.sql
```

### Viewing Logs

```bash
# View PostgreSQL logs
docker compose logs -f postgres

# View PostgreSQL logs directly from container
docker exec pepadb_postgres cat /var/log/postgresql/postgresql.log
```

### Common Queries

```sql
-- Count records by raw material
SELECT raw_material, COUNT(*) FROM pepadb.records GROUP BY raw_material;

-- List structures with their site names
SELECT s.id, s.structure, st.site, s.country
FROM pepadb.structures s
JOIN pepadb.sites st ON s.id_site = st.id;

-- Get spatial data for GeoServer
SELECT * FROM pepadb.contingency_table;
```

## Troubleshooting

### Common Issues

1. **Container fails to start**

   - Check PostgreSQL logs: `docker compose logs postgres`
   - Verify environment variables in `.env`
   - Check disk space: `df -h`

2. **Database initialization fails**

   - Check for errors in SQL scripts
   - Verify CSV files exist and have correct format
   - Check permissions on files

3. **Connection issues**
   - Verify PostgreSQL is running: `docker compose ps`
   - Check port mapping: `docker compose port postgres 5432`
   - Test connection: `docker exec pepadb_postgres pg_isready -U pepadb`

### Diagnostic Commands

```bash
# Check if PostgreSQL is running
docker compose ps postgres

# Check PostgreSQL logs
docker compose logs postgres

# Check PostgreSQL status
docker exec pepadb_postgres pg_isready -U pepadb

# List databases
docker exec pepadb_postgres psql -U pepadb -c "\l"

# List schemas
docker exec pepadb_postgres psql -U pepadb -c "\dn"

# List tables in pepadb schema
docker exec pepadb_postgres psql -U pepadb -c "\dt pepadb.*"
```

## Development

### Adding New Data

1. Add new CSV files to the `data/` directory
2. Modify SQL scripts in `init/` to import the new data
3. Rebuild the container: `docker compose up -d --build postgres`

### Modifying Database Schema

1. Edit SQL scripts in `init/`
2. For major changes, consider creating a migration script
3. Rebuild and restart: `docker compose down -v && docker compose up -d`

### Testing Changes

```bash
# Test SQL scripts locally
psql -U postgres -f init/01-init-schema.sql
psql -U postgres -f init/02-scriptPepaDB.sql

# Validate container build
docker compose build postgres
```
