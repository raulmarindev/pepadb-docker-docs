# GeoServer Container

This directory contains the GeoServer setup for PEPAdb (Prehistoric Europe's Personal Adornment database).

## Overview

GeoServer is an open-source server for sharing geospatial data. In this project, it serves as the OGC-compliant web service that provides spatial data from the PostgreSQL database to the web applications, particularly the Geoviewer.

## Technical Specifications

- **Version**: GeoServer 2.26.2
- **Base Image**: docker.osgeo.org/geoserver:2.26.2
- **Exposed Port**: 8080 (mapped to `GEOSERVER_PORT` from .env)
- **Data Volume**: `geoserver_data` Docker volume

## Directory Structure

```
geoserver/
├── Dockerfile        # Container configuration
└── init/             # Initialization scripts
    ├── entrypoint.sh # Container entrypoint script
    └── setup.sh      # GeoServer workspace/layer setup
```

## Configuration

### Environment Variables

Required in `.env`:

| Variable                 | Description              | Default    |
| ------------------------ | ------------------------ | ---------- |
| GEOSERVER_ADMIN_USER     | Admin username           | admin      |
| GEOSERVER_ADMIN_PASSWORD | Admin password           | _required_ |
| GEOSERVER_PORT           | External port mapping    | 8080       |
| INITIAL_MEMORY           | Initial Java heap size   | 2G         |
| MAXIMUM_MEMORY           | Maximum Java heap size   | 4G         |
| POSTGRES_USER            | PostgreSQL username      | pepadb     |
| POSTGRES_PASSWORD        | PostgreSQL password      | _required_ |
| POSTGRES_DB              | PostgreSQL database name | pepadb     |

### Data Persistence

Configuration is persisted in Docker volume:

- `geoserver_data`: GeoServer data directory containing all configuration, styles, and cached data

### Initialization Process

When the container starts for the first time:

1. The `entrypoint.sh` script initializes the GeoServer environment
2. The `setup.sh` script is executed to configure:
   - Creates a workspace named `pepadb`
   - Creates a PostGIS store connecting to the PostgreSQL database
   - Publishes the `contingency_table` as a feature layer named `structures_rawmaterial`

## Published Layers

The GeoServer publishes the following layers:

### structures_rawmaterial

- **Source**: `pepadb.contingency_table` table in PostgreSQL
- **Geometry**: Point geometries representing archaeological structures
- **Attributes**:
  - Structure information (id, name, location, type, etc.)
  - Raw material counts (Amber, Bone, Ceramic, etc.)
  - Total item count

## Web Services

GeoServer provides the following OGC-compliant web services:

- **WMS** (Web Map Service): For rendering map images
- **WFS** (Web Feature Service): For querying and retrieving feature data
- **WCS** (Web Coverage Service): For accessing raster data

### Example URLs

- WMS GetCapabilities: `http://localhost/geoserver/wms?service=WMS&version=1.1.0&request=GetCapabilities`
- WFS GetCapabilities: `http://localhost/geoserver/wfs?service=WFS&version=2.0.0&request=GetCapabilities`
- WMS GetMap: `http://localhost/geoserver/pepadb/wms?service=WMS&version=1.1.0&request=GetMap&layers=pepadb:structures_rawmaterial&styles=&bbox=-10,35,5,45&width=768&height=512&srs=EPSG:4326&format=image/png`

## Administration

### Accessing the Admin Interface

The GeoServer admin interface is available at:

```
http://localhost/geoserver/web/
```

Login with:

- Username: `GEOSERVER_ADMIN_USER` from .env (default: admin)
- Password: `GEOSERVER_ADMIN_PASSWORD` from .env

### Common Administrative Tasks

#### Adding a New Layer

1. Log in to the GeoServer admin interface
2. Navigate to "Layers" > "Add a new layer"
3. Select the "pepadb:pepadb_store" data store
4. Click "Publish" next to the table you want to publish
5. Configure the layer settings and save

#### Styling Layers

1. Navigate to "Styles" in the admin interface
2. Create a new style or edit an existing one
3. Use SLD (Styled Layer Descriptor) to define the appearance
4. Assign the style to your layer

Example SLD for point features with variable size based on item count:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<StyledLayerDescriptor version="1.0.0"
    xmlns="http://www.opengis.net/sld"
    xmlns:ogc="http://www.opengis.net/ogc"
    xmlns:xlink="http://www.w3.org/1999/xlink"
    xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
    xsi:schemaLocation="http://www.opengis.net/sld http://schemas.opengis.net/sld/1.0.0/StyledLayerDescriptor.xsd">
  <NamedLayer>
    <Name>structures_rawmaterial</Name>
    <UserStyle>
      <Title>Variable Size Points</Title>
      <FeatureTypeStyle>
        <Rule>
          <PointSymbolizer>
            <Graphic>
              <Mark>
                <WellKnownName>circle</WellKnownName>
                <Fill>
                  <CssParameter name="fill">#ff0000</CssParameter>
                </Fill>
              </Mark>
              <Size>
                <ogc:Function name="Interpolate">
                  <ogc:PropertyName>n_items</ogc:PropertyName>
                  <ogc:Literal>1</ogc:Literal>
                  <ogc:Literal>5</ogc:Literal>
                  <ogc:Literal>100</ogc:Literal>
                  <ogc:Literal>20</ogc:Literal>
                </ogc:Function>
              </Size>
            </Graphic>
          </PointSymbolizer>
        </Rule>
      </FeatureTypeStyle>
    </UserStyle>
  </NamedLayer>
</StyledLayerDescriptor>
```

## Maintenance

### Backup and Restore

```bash
# Backup GeoServer data directory
docker cp pepadb_geoserver:/opt/geoserver_data ./geoserver_backup_$(date +%Y%m%d)

# Restore GeoServer data directory
docker cp ./geoserver_backup pepadb_geoserver:/opt/geoserver_data
docker restart pepadb_geoserver
```

### Viewing Logs

```bash
# View GeoServer logs
docker compose logs -f geoserver

# View GeoServer logs directly from container
docker exec pepadb_geoserver cat /opt/geoserver/data_dir/logs/geoserver.log
```

### Performance Tuning

GeoServer performance can be tuned by adjusting the Java memory settings in `.env`:

- `INITIAL_MEMORY`: Initial Java heap size (default: 2G)
- `MAXIMUM_MEMORY`: Maximum Java heap size (default: 4G)

For better performance with large datasets:

1. Increase memory allocation if resources allow
2. Enable GeoWebCache for frequently requested layers
3. Consider adding a spatial index to PostgreSQL tables

## Troubleshooting

### Common Issues

1. **Container fails to start**

   - Check GeoServer logs: `docker compose logs geoserver`
   - Verify environment variables in `.env`
   - Check if memory settings are appropriate for your system

2. **Connection to PostgreSQL fails**

   - Verify PostgreSQL is running: `docker compose ps postgres`
   - Check PostgreSQL credentials in `.env`
   - Verify network connectivity between containers

3. **Layers not appearing**
   - Check layer configuration in GeoServer admin
   - Verify data exists in PostgreSQL
   - Check for errors in GeoServer logs

### Diagnostic Commands

```bash
# Check if GeoServer is running
docker compose ps geoserver

# Check GeoServer logs
docker compose logs geoserver

# Check GeoServer health
docker exec pepadb_nginx curl -f http://geoserver:8080/geoserver/web/

# Test PostgreSQL connection from GeoServer
docker exec pepadb_geoserver curl -f http://postgres:5432
```

## Development

### Customizing GeoServer Setup

1. Modify the `setup.sh` script to add additional workspaces, stores, or layers
2. Rebuild the container: `docker compose up -d --build geoserver`

### Adding Custom Styles

1. Create SLD files for your styles
2. Add them to GeoServer through the admin interface or via REST API
3. Apply styles to your layers

### Using the REST API

GeoServer provides a comprehensive REST API for automation:

```bash
# Example: List all workspaces
curl -u admin:password http://localhost/geoserver/rest/workspaces

# Example: Create a new workspace
curl -v -u admin:password -XPOST -H "Content-type: application/xml" \
  -d "<workspace><name>newworkspace</name></workspace>" \
  http://localhost/geoserver/rest/workspaces

# Example: Create a new layer
curl -v -u admin:password -XPOST -H "Content-type: application/xml" \
  -d "<featureType><name>newlayer</name><nativeName>table_name</nativeName></featureType>" \
  http://localhost/geoserver/rest/workspaces/pepadb/datastores/pepadb_store/featuretypes
```
