#!/bin/bash
set -e

# Set Java options with fallback values
INITIAL_MEMORY=${INITIAL_MEMORY:-1G}
MAXIMUM_MEMORY=${MAXIMUM_MEMORY:-2G}
export JAVA_OPTS="-Xms${INITIAL_MEMORY} -Xmx${MAXIMUM_MEMORY} -DGEOSERVER_DATA_DIR=${GEOSERVER_DATA_DIR} -Djava.awt.headless=true -XX:+UseG1GC"

echo "Starting Tomcat with GeoServer..."
echo "JAVA_OPTS: ${JAVA_OPTS}"
echo "GEOSERVER_DATA_DIR: ${GEOSERVER_DATA_DIR}"

# Initialize data directory if empty
if [ ! -f "${GEOSERVER_DATA_DIR}/global.xml" ]; then
    echo "Initializing GeoServer data directory..."
    if [ -d "/usr/local/tomcat/webapps/geoserver/data" ]; then
        cp -r /usr/local/tomcat/webapps/geoserver/data/* ${GEOSERVER_DATA_DIR}/
        echo "Data directory initialized from webapp"
    else
        echo "ERROR: Could not find GeoServer data directory to initialize from"
        exit 1
    fi
fi

# Set admin credentials
if [ -n "${GEOSERVER_ADMIN_USER}" ] && [ -n "${GEOSERVER_ADMIN_PASSWORD}" ]; then
    echo "Setting admin credentials..."
    # Create users.xml if it doesn't exist
    USERS_XML="${GEOSERVER_DATA_DIR}/security/usergroup/default/users.xml"
    if [ ! -f "${USERS_XML}" ]; then
        mkdir -p "${GEOSERVER_DATA_DIR}/security/usergroup/default"
        cat > "${USERS_XML}" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<userRegistry version="1.0" xmlns="http://www.geoserver.org/security/users">
  <users>
    <user enabled="true" name="${GEOSERVER_ADMIN_USER}" password="crypt1:${GEOSERVER_ADMIN_PASSWORD}"/>
  </users>
  <groups/>
</userRegistry>
EOF
    else
        # Update existing users.xml
        sed -i "s|<user enabled=\".*\" name=\".*\" password=\".*\"/>|<user enabled=\"true\" name=\"${GEOSERVER_ADMIN_USER}\" password=\"crypt1:${GEOSERVER_ADMIN_PASSWORD}\"/>|" "${USERS_XML}"
    fi

    # Update role assignments
    ROLES_XML="${GEOSERVER_DATA_DIR}/security/role/default/roles.xml"
    mkdir -p "${GEOSERVER_DATA_DIR}/security/role/default"
    cat > "${ROLES_XML}" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<roleRegistry version="1.0" xmlns="http://www.geoserver.org/security/roles">
  <roleList>
    <role id="ADMIN"/>
    <role id="GROUP_ADMIN"/>
  </roleList>
  <userList>
    <userRoles username="${GEOSERVER_ADMIN_USER}">
      <roleRef roleID="ADMIN"/>
    </userRoles>
  </userList>
  <groupList/>
</roleRegistry>
EOF
fi

# List data directory contents
echo "Current data directory contents:"
ls -la ${GEOSERVER_DATA_DIR}

# Start Tomcat in background
catalina.sh start

# Wait for GeoServer to be ready
echo "Waiting for GeoServer to be ready..."
max_attempts=60
attempt=1

while [ $attempt -le $max_attempts ]; do
    echo "Attempt $attempt/$max_attempts - Checking GeoServer status..."
    
    # Check if Tomcat process is still running
    if ! pgrep -f "catalina" > /dev/null; then
        echo "Tomcat process has stopped! Checking logs..."
        if [ -f "/usr/local/tomcat/logs/catalina.out" ]; then
            echo "=== Last 20 lines of catalina.out ==="
            tail -20 /usr/local/tomcat/logs/catalina.out
        fi
        exit 1
    fi
    
    if curl -s -f "http://localhost:8080/geoserver/web/" > /dev/null; then
        echo "GeoServer is ready!"
        break
    fi
    
    # Show some progress every 10 attempts
    if [ $((attempt % 10)) -eq 0 ]; then
        echo "Still waiting... checking if Tomcat is responding on port 8080..."
        if curl -s "http://localhost:8080/" > /dev/null; then
            echo "Tomcat is responding, but GeoServer web interface not ready yet."
        else
            echo "Tomcat not responding yet on port 8080."
        fi
    fi
    
    if [ $attempt -eq $max_attempts ]; then
        echo "GeoServer failed to start after $max_attempts attempts"
        echo "=== Final Tomcat logs ==="
        if [ -f "/usr/local/tomcat/logs/catalina.out" ]; then
            tail -50 /usr/local/tomcat/logs/catalina.out
        fi
        exit 1
    fi
    
    attempt=$((attempt + 1))
    sleep 10
done

# Run setup script
echo "Running setup script..."
/usr/local/tomcat/bin/scripts/setup.sh

# Keep container running and tail logs
tail -f /usr/local/tomcat/logs/catalina.out