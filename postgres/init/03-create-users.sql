-- Create read-only user for web interface
\set reader_password `echo "$POSTGRES_READER_PASSWORD"`
CREATE USER reader WITH PASSWORD :'reader_password';
GRANT USAGE ON SCHEMA pepadb TO reader;
GRANT SELECT ON ALL TABLES IN SCHEMA pepadb TO reader;
GRANT SELECT ON ALL SEQUENCES IN SCHEMA pepadb TO reader;
-- Grant permissions on views specifically
GRANT SELECT ON ALL TABLES IN SCHEMA pepadb TO reader;
ALTER DEFAULT PRIVILEGES IN SCHEMA pepadb GRANT SELECT ON TABLES TO reader;

-- Create editor user for admin access
\set editor_password `echo "$POSTGRES_EDITOR_PASSWORD"`
CREATE USER editor WITH PASSWORD :'editor_password';
GRANT ALL PRIVILEGES ON SCHEMA pepadb TO editor;
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA pepadb TO editor;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA pepadb TO editor;
ALTER DEFAULT PRIVILEGES IN SCHEMA pepadb GRANT ALL ON TABLES TO editor;
ALTER DEFAULT PRIVILEGES IN SCHEMA pepadb GRANT ALL ON SEQUENCES TO editor;
