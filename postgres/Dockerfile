FROM postgis/postgis:17-3.5

# Create data directory
RUN mkdir -p /docker-entrypoint-initdb.d/data

# Copy initialization scripts
COPY ./init/*.sql /docker-entrypoint-initdb.d/

# Copy CSV files
COPY ./data/ /docker-entrypoint-initdb.d/data/

# Set permissions
RUN chmod 755 /docker-entrypoint-initdb.d/*.sql && \
    chmod 644 /docker-entrypoint-initdb.d/data/*

# PostGIS is already enabled in the base image
# The init scripts will handle database setup 