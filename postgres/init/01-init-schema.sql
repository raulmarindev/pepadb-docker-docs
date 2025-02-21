-- Create schema
CREATE SCHEMA IF NOT EXISTS pepadb;

-- Enable PostGIS extension
CREATE EXTENSION IF NOT EXISTS postgis;

-- Grant permissions
ALTER SCHEMA pepadb OWNER TO pepadb; 