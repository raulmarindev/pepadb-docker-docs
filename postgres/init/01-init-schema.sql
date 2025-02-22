-- Create the schema if it doesn't exist
CREATE SCHEMA IF NOT EXISTS pepadb;

-- Set the search path
ALTER DATABASE pepadb SET search_path TO pepadb, public;

-- Grant usage to pepadb user
GRANT USAGE ON SCHEMA pepadb TO pepadb;

-- Enable PostGIS extension
CREATE EXTENSION IF NOT EXISTS postgis;

-- Grant permissions
ALTER SCHEMA pepadb OWNER TO pepadb; 