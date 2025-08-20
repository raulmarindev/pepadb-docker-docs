# PEPAdb Deployment Guide

This guide provides detailed instructions for deploying the PEPAdb Docker setup in different environments.

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Development Environment](#development-environment)
3. [Production Environment](#production-environment)
4. [Upgrading](#upgrading)
5. [Backup and Restore](#backup-and-restore)
6. [Troubleshooting](#troubleshooting)

## Prerequisites

Before deploying PEPAdb, ensure your system meets the following requirements:

### System Requirements

- **CPU**: 2+ cores recommended
- **RAM**: 4GB minimum, 8GB recommended
- **Disk Space**: 10GB minimum
- **Operating System**: Linux (recommended), macOS, or Windows with Docker support

### Software Requirements

- **Docker Engine**: Version 24.0.0 or higher
- **Docker Compose**: Version 2.20.0 or higher
- **Git**: For cloning the repository

### Network Requirements

- **Ports**: 80 (HTTP) and 443 (HTTPS) should be available
- **Internet Connection**: Required for pulling Docker images

## Development Environment

### Setup

1. **Clone the Repository**

   ```bash
   git clone https://github.com/your-org/pepadb-docker.git
   cd pepadb-docker
   ```

2. **Configure Environment Variables**

   ```bash
   cp .env.example .env
   # Edit .env with your preferred text editor
   ```

   For development, you can use the default values, but it's recommended to change the passwords.

3. **Start the Containers**

   ```bash
   docker compose up -d
   ```

4. **Verify Deployment**

   ```bash
   docker compose ps
   ```

   All containers should be in the "running" state.

5. **Access the Applications**

   - Home: http://localhost/
   - Geoviewer: http://localhost/geoviewer
   - Database: http://localhost/database
   - GeoServer: http://localhost/geoserver

### Development Workflow

1. **Making Changes to Web Applications**

   Edit files in the `nginx/html/` directory and refresh your browser to see changes.

2. **Making Changes to Database Schema**

   Edit SQL scripts in `postgres/init/` and rebuild:

   ```bash
   docker compose down -v
   docker compose up -d --build postgres
   ```

3. **Making Changes to GeoServer Configuration**

   Use the GeoServer admin interface at http://localhost/geoserver or modify `geoserver/init/setup.sh` and rebuild:

   ```bash
   docker compose down
   docker compose up -d --build geoserver
   ```

4. **Viewing Logs**

   ```bash
   # View all logs
   docker compose logs -f

   # View logs for a specific service
   docker compose logs -f postgres
   docker compose logs -f geoserver
   docker compose logs -f nginx
   ```

## Production Environment

### Setup

1. **Prepare the Server**

   Update the system and install Docker:

   ```bash
   # For Ubuntu/Debian
   sudo apt update && sudo apt upgrade -y
   sudo apt install -y docker.io docker-compose-plugin

   # For CentOS/RHEL
   sudo yum update -y
   sudo yum install -y docker docker-compose-plugin

   # Start and enable Docker
   sudo systemctl start docker
   sudo systemctl enable docker
   ```

2. **Clone the Repository**

   ```bash
   git clone https://github.com/your-org/pepadb-docker.git
   cd pepadb-docker
   ```

3. **Configure Environment Variables**

   ```bash
   cp .env.example .env
   nano .env  # Or use your preferred editor
   ```

   For production, make sure to:

   - Set strong passwords for PostgreSQL and GeoServer
   - Configure memory settings appropriate for your server

4. **Configure SSL Certificates**

   For production, you should use proper SSL certificates:

   ```bash
   # If using Let's Encrypt
   sudo apt install -y certbot
   sudo certbot certonly --standalone -d yourdomain.com

   # Copy certificates to the nginx/certs directory
   sudo cp /etc/letsencrypt/live/yourdomain.com/fullchain.pem nginx/certs/nginx-selfsigned.crt
   sudo cp /etc/letsencrypt/live/yourdomain.com/privkey.pem nginx/certs/nginx-selfsigned.key
   sudo chmod 644 nginx/certs/nginx-selfsigned.crt
   sudo chmod 600 nginx/certs/nginx-selfsigned.key
   ```

5. **Update Nginx Configuration**

   Edit `nginx/conf/conf.d/default.conf` to use your domain name:

   ```nginx
   server_name yourdomain.com;
   ```

6. **Start the Containers**

   ```bash
   docker compose up -d
   ```

7. **Verify Deployment**

   ```bash
   docker compose ps
   ```

8. **Set Up Automatic Backups**

   Create a backup script:

   ```bash
   cat > backup.sh << 'EOF'
   #!/bin/bash
   BACKUP_DIR="./backups/$(date +%Y%m%d)"
   mkdir -p $BACKUP_DIR

   # Backup PostgreSQL
   docker exec pepadb_postgres pg_dump -U pepadb pepadb > $BACKUP_DIR/pepadb_$(date +%Y%m%d).sql

   # Backup GeoServer data
   docker cp pepadb_geoserver:/opt/geoserver_data $BACKUP_DIR/geoserver_data

   # Backup web files
   cp -r nginx/html $BACKUP_DIR/html

   # Cleanup old backups (keep last 7 days)
   find ./backups -type d -mtime +7 -exec rm -rf {} \;

   echo "Backup completed in $BACKUP_DIR"
   EOF
   chmod +x backup.sh
   ```

   Add to crontab:

   ```bash
   crontab -e
   # Add the following line to run backup daily at 2 AM
   0 2 * * * /path/to/pepadb-docker/backup.sh >> /path/to/pepadb-docker/backup.log 2>&1
   ```

### Security Considerations

1. **Firewall Configuration**

   Configure your firewall to allow only necessary ports:

   ```bash
   # For Ubuntu/Debian with UFW
   sudo ufw allow 80/tcp
   sudo ufw allow 443/tcp
   sudo ufw enable

   # For CentOS/RHEL with firewalld
   sudo firewall-cmd --permanent --add-service=http
   sudo firewall-cmd --permanent --add-service=https
   sudo firewall-cmd --reload
   ```

2. **Reverse Proxy (Optional)**

   For additional security, consider using a reverse proxy like Traefik or Nginx Proxy Manager in front of the PEPAdb stack.

3. **Regular Updates**

   Keep your system and Docker images updated:

   ```bash
   # Update system
   sudo apt update && sudo apt upgrade -y

   # Update Docker images
   docker compose pull
   docker compose up -d
   ```

## Upgrading

### Minor Updates

For minor updates (bug fixes, small features):

1. **Backup your data**

   ```bash
   ./backup.sh
   ```

2. **Pull the latest changes**

   ```bash
   git pull
   ```

3. **Rebuild and restart containers**

   ```bash
   docker compose down
   docker compose up -d --build
   ```

### Major Updates

For major updates (database schema changes, major version upgrades):

1. **Backup your data**

   ```bash
   ./backup.sh
   ```

2. **Pull the latest changes**

   ```bash
   git pull
   ```

3. **Check for migration scripts**

   Look for migration scripts in the repository that need to be run.

4. **Rebuild from scratch**

   ```bash
   docker compose down -v
   docker compose up -d --build
   ```

5. **Restore data if needed**

   If the update includes migration scripts, you may need to restore your data:

   ```bash
   # Restore PostgreSQL data
   docker exec -i pepadb_postgres psql -U pepadb pepadb < backups/YYYYMMDD/pepadb_YYYYMMDD.sql
   ```

## Backup and Restore

### Manual Backup

```bash
# Run the backup script
./backup.sh

# Or manually backup individual components
docker exec pepadb_postgres pg_dump -U pepadb pepadb > backup_$(date +%Y%m%d).sql
docker cp pepadb_geoserver:/opt/geoserver_data ./geoserver_backup_$(date +%Y%m%d)
```

### Restore from Backup

```bash
# Restore PostgreSQL data
docker exec -i pepadb_postgres psql -U pepadb pepadb < backup.sql

# Restore GeoServer data
docker cp ./geoserver_backup pepadb_geoserver:/opt/geoserver_data
docker restart pepadb_geoserver
```

### Offsite Backups

For production environments, consider setting up offsite backups:

```bash
# Add to backup.sh
# Upload to S3, Google Cloud Storage, or similar
aws s3 cp $BACKUP_DIR s3://your-bucket/pepadb-backups/ --recursive
```

## Troubleshooting

### Common Issues

1. **Containers fail to start**

   Check logs:

   ```bash
   docker compose logs -f
   ```

   Verify environment variables in `.env`.

2. **Database connection issues**

   Verify PostgreSQL is running:

   ```bash
   docker compose ps postgres
   docker exec pepadb_postgres pg_isready -U pepadb
   ```

3. **GeoServer not working**

   Check logs:

   ```bash
   docker compose logs geoserver
   ```

   Verify memory settings in `.env`.

4. **Web applications not loading**

   Check Nginx logs:

   ```bash
   docker compose logs nginx
   ```

   Verify Nginx configuration:

   ```bash
   docker exec pepadb_nginx nginx -t
   ```

### Diagnostic Commands

```bash
# Check container status
docker compose ps

# Check disk space
df -h

# Check memory usage
docker stats

# Check network connectivity between containers
docker exec pepadb_nginx ping postgres
docker exec pepadb_nginx ping geoserver

# Check PostgreSQL tables
docker exec pepadb_postgres psql -U pepadb -c "\dt pepadb.*"

# Check GeoServer health
docker exec pepadb_nginx curl -f http://geoserver:8080/geoserver/web/
```

### Getting Help

If you encounter issues that you cannot resolve:

1. Check the project's GitHub issues
2. Contact the project maintainers
3. Provide detailed information about your environment and the issue:
   - Docker and Docker Compose versions
   - Operating system
   - Logs from the affected containers
   - Steps to reproduce the issue
