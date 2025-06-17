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

# Admin credentials will be set after GeoServer starts using REST API
echo "Admin credentials will be configured after startup..."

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

# Configure admin credentials using REST API after startup
if [ -n "${GEOSERVER_ADMIN_PASSWORD}" ]; then
    echo "Configuring admin credentials via REST API..."
    
    # Try to change the admin password using the REST API with default credentials
    echo "Attempting to update admin password to ${GEOSERVER_ADMIN_PASSWORD}..."
    
    MAX_ATTEMPTS=5
    attempt=1
    
    while [ $attempt -le $MAX_ATTEMPTS ]; do
        echo "Password update attempt $attempt/$MAX_ATTEMPTS..."
        
        # Use the REST API to update the password
        response=$(curl -s -w "%{http_code}" -u admin:geoserver -X PUT \
            -H "Content-Type: application/xml" \
            -d "<user><userName>admin</userName><password>${GEOSERVER_ADMIN_PASSWORD}</password><enabled>true</enabled></user>" \
            "http://localhost:8080/geoserver/rest/security/usergroup/users/admin")
        
        http_code="${response: -3}"
        
        if [ "$http_code" = "200" ]; then
            echo "Admin password updated successfully!"
            break
        elif [ "$http_code" = "404" ]; then
            echo "REST endpoint not found, trying alternative method..."
            # Try the usergroup service API
            response2=$(curl -s -w "%{http_code}" -u admin:geoserver -X PUT \
                -H "Content-Type: application/xml" \
                -d "<user><userName>admin</userName><password>${GEOSERVER_ADMIN_PASSWORD}</password><enabled>true</enabled></user>" \
                "http://localhost:8080/geoserver/rest/security/usergroup/default/users/admin")
            
            http_code2="${response2: -3}"
            if [ "$http_code2" = "200" ]; then
                echo "Admin password updated successfully using alternative endpoint!"
                break
            fi
        else
            echo "Password update failed with HTTP code: $http_code"
        fi
        
        if [ $attempt -eq $MAX_ATTEMPTS ]; then
            echo "Warning: Could not update admin password via REST API. Using default credentials."
            export GEOSERVER_ADMIN_PASSWORD="geoserver"
        fi
        
        attempt=$((attempt + 1))
        sleep 2
    done
    
    # Run setup script
    echo "Running setup script..."
    /usr/local/tomcat/bin/scripts/setup.sh
else
    echo "No custom admin password provided, using defaults"
    
    # Run setup script with default credentials
    echo "Running setup script with default credentials..."
    export GEOSERVER_ADMIN_PASSWORD="geoserver"
    /usr/local/tomcat/bin/scripts/setup.sh
fi

# Keep container running and tail logs
tail -f /usr/local/tomcat/logs/catalina.out