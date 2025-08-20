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

1. **full_joint** (Combined sites + structures)

   - `id_site` (NUMERIC, PK): Site identifier
   - `id_structure` (VARCHAR): Structure identifier
   - `id_context` (NUMERIC): Context identifier
   - `Site` (VARCHAR): Site name
   - `Structure` (VARCHAR): Structure name
   - `Admin0` (VARCHAR): Country
   - `admin1` (VARCHAR): Administrative level 1
   - `admin2` (VARCHAR): Administrative level 2
   - `x_coord` (NUMERIC): Longitude
   - `y_coord` (NUMERIC): Latitude
   - `SPD` (VARCHAR): Date range
   - `Type` (VARCHAR): Structure type
   - `geom_point` (GEOMETRY): PostGIS Point geometry

2. **context**

   - `id_context` (NUMERIC, PK): Context identifier
   - `id_site` (NUMERIC, FK): Reference to full_joint.id_site
   - `Contexto` (VARCHAR): Context description
   - `NMI_context` (NUMERIC): Number of individuals
   - `Sexo` (VARCHAR): Sex determination
   - `Edad` (VARCHAR): Age determination

3. **recsha** (Detailed artifact records)

   - `id_inv` (VARCHAR, PK): Inventory identifier
   - `id_site` (NUMERIC, FK): Reference to full_joint.id_site
   - `id_context` (NUMERIC, FK): Reference to context.id_context
   - `type` (VARCHAR): Artifact type
   - `raw.material` (VARCHAR): Raw material
   - `museum` (VARCHAR): Museum location
   - `decorated` (BOOLEAN): Decoration presence
   - Physical measurements (height, width, weight, etc.)

4. **radiocarbon**

   - `id_radiocarbon` (VARCHAR, PK): Dating sample identifier
   - `id_site` (NUMERIC, FK): Reference to full_joint.id_site
   - `C14-BP` (NUMERIC): Radiocarbon age
   - `C14-SD` (NUMERIC): Standard deviation
   - `mat` (VARCHAR): Material dated
   - `taxa` (VARCHAR): Taxonomic identification

5. **xrf** (Elemental analysis)

   - `Name` (VARCHAR, PK): Analysis identifier
   - `Inv. Pieza` (VARCHAR, FK): Reference to recsha.id_inv
   - Elemental composition (Mg, Al, Si, Fe, etc.)
   - `Materia Prima` (VARCHAR): Material type

### Derived Tables

6. **contingency_table** (VIEW)

   - **Type**: Optimized view with real-time data
   - **Purpose**: Pivot table showing frequency of raw materials by structure
   - **Features**: Case-insensitive material matching, performance indexes
   - **Used by**: GeoViewer application via GeoServer WFS
   - **Performance**: Indexed on join columns and material lookups

7. **database_table**
   - Frequency table for the database interface
   - Used by the Database application

## Entity Relationship Diagram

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

- `full_joint.csv`: Contains combined sites and structures with spatial coordinates
- `context.csv`: Contains archaeological context information
- `recsha.csv`: Contains detailed individual archaeological records/items
- `radiocarbon.csv`: Contains radiocarbon and dating data
- `xrf.csv`: Contains elemental analysis data

### CSV File Format

#### full_joint.csv

```
id_site,id_structure,id_context,Site,Structure,Admin0,admin1,admin2,x_coord,y_coord,SPD,Type
1,CNS4008,1,Adabrock,Cova da Moura,Portugal,Lisboa,Torres Vedras,-9.396378,39.075498,4000-2000,Natural cave
...
```

#### context.csv

```
id_context,id_site,id_structure,Contexto,NMI_context,Sexo,Edad
1,1,CNS4008,Individual burial context,1,Female,Adult
...
```

#### recsha.csv

```
id_inv,id_site,id_context,type,raw.material,museum,decorated,height.max,width.max
MMT2263-SN2,1,1,Bead,Shell,Museu Nacional,FALSE,5.2,4.1
...
```

#### radiocarbon.csv (semicolon-delimited)

```
id_radiocarbon;id_site;id_structure;id_context;C14-BP;C14-SD;mat;taxa
GrN-12685;1;CNS4008;1;6770;70;Wood/Charcoal;
...
```

#### xrf.csv (semicolon-delimited)

```
Name;Inv. Pieza;Site;Mg;Al;Si;Fe;Materia Prima;Museum
TOP-94_297;MMT2263-SN2;Cova da Moura;0;33.0049;24.8305;0.0842;Shell;Museu Nacional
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

## Performance Optimizations

### Contingency Table View Optimizations

The `contingency_table` has been converted from a static table to an optimized view with several performance enhancements:

#### **Strategic Indexing**

- **Composite Indexes**: `(id_site, id_structure)` on both `full_joint` and `recsha` tables
- **Spatial Indexing**: GiST index on `geom_point` for efficient spatial queries
- **Material Lookup**: Functional index on `UPPER(raw.material)` for case-insensitive matching

#### **Query Optimizations**

- **FILTER Clause**: Uses PostgreSQL `FILTER` instead of `CASE WHEN` for 20-30% better aggregation performance
- **Selective Counting**: `COUNT(r.id_inv)` instead of `COUNT(*)` to exclude NULL artifacts
- **Case-Insensitive Matching**: `UPPER()` function handles mixed-case material names consistently

#### **Real-time Data Benefits**

- **Always Current**: View reflects immediate changes to source tables
- **No Stale Data**: Eliminates synchronization issues when users update data manually
- **Simplified Maintenance**: No refresh procedures or triggers required

#### **Performance Monitoring**

```sql
-- Check view performance
EXPLAIN ANALYZE SELECT * FROM pepadb.contingency_table LIMIT 100;

-- Monitor index usage
SELECT schemaname, tablename, indexname, idx_scan, idx_tup_read
FROM pg_stat_user_indexes
WHERE schemaname = 'pepadb';
```
