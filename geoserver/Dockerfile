FROM docker.osgeo.org/geoserver:2.26.2

# Create required directories and set permissions for apt
RUN mkdir -p /tmp && chmod 1777 /tmp

# Install curl for healthcheck and dos2unix for line ending conversion
RUN apt-get update && \
    apt-get install -y curl dos2unix && \
    rm -rf /var/lib/apt/lists/*

# Set GEOSERVER_DATA_DIR environment variable
ENV GEOSERVER_DATA_DIR=/opt/geoserver_data

# Copy scripts
COPY init/entrypoint.sh /usr/local/tomcat/bin/scripts/
COPY init/setup.sh /usr/local/tomcat/bin/scripts/

# Convert line endings and set execute permissions
RUN dos2unix /usr/local/tomcat/bin/scripts/entrypoint.sh && \
    dos2unix /usr/local/tomcat/bin/scripts/setup.sh && \
    chmod +x /usr/local/tomcat/bin/scripts/entrypoint.sh && \
    chmod +x /usr/local/tomcat/bin/scripts/setup.sh

ENTRYPOINT ["/usr/local/tomcat/bin/scripts/entrypoint.sh"]