#!/bin/bash
set -e

# Function to check if curl request was successful
check_response() {
    if [ $? -ne 0 ]; then
        echo "Error: $1 failed"
        return 1
    fi
    echo "$1 successful"
    return 0
}

# Function to retry commands
retry() {
    local retries=$1
    shift
    local count=0
    until "$@"; do
        exit=$?
        count=$(($count + 1))
        if [ $count -lt $retries ]; then
            echo "Command failed. Attempt $count/$retries:"
            sleep 5
        else
            return $exit
        fi
    done
    return 0
}

echo "Creating workspace..."
retry 3 curl -v -u admin:${GEOSERVER_ADMIN_PASSWORD} -XPOST -H "Content-type: application/xml" \
  -d "<workspace><name>pepadb</name></workspace>" \
  "http://localhost:8080/geoserver/rest/workspaces"
check_response "Workspace creation"

echo "Creating PostGIS store..."
retry 3 curl -v -u admin:${GEOSERVER_ADMIN_PASSWORD} -XPOST -H "Content-type: application/xml" \
  -d "<dataStore>
        <name>pepadb_store</name>
        <connectionParameters>
          <host>pepadb_postgres</host>
          <port>5432</port>
          <database>${POSTGRES_DB}</database>
          <schema>pepadb</schema>
          <user>${POSTGRES_USER}</user>
          <passwd>${POSTGRES_PASSWORD}</passwd>
          <dbtype>postgis</dbtype>
        </connectionParameters>
      </dataStore>" \
  "http://localhost:8080/geoserver/rest/workspaces/pepadb/datastores"
check_response "PostGIS store creation"

echo "Creating layer..."
retry 3 curl -v -u admin:${GEOSERVER_ADMIN_PASSWORD} -XPOST -H "Content-type: application/xml" \
  -d "<featureType>
        <name>structures_rawmaterial</name>
        <nativeName>contingency_table</nativeName>
        <title>Structures Raw Material</title>
        <srs>EPSG:4326</srs>
        <enabled>true</enabled>
      </featureType>" \
  "http://localhost:8080/geoserver/rest/workspaces/pepadb/datastores/pepadb_store/featuretypes"
check_response "Layer creation"

echo "Setup complete!"