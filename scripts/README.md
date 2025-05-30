# PEPAdb Frequency Table Regeneration Scripts

This directory contains scripts to regenerate the `frequency_table.json` file from the PostgreSQL database.

## Files

- `regenerate-frequency-table.ps1` - Main PowerShell script
- `regenerate-frequency-table.bat` - Windows batch wrapper for easy execution
- `README.md` - This documentation

## Prerequisites

1. **Docker Desktop** must be running
2. **PEPAdb containers** must be running (`docker-compose up -d`)
3. **PostgreSQL database** must be populated with data
4. **PowerShell** (comes with Windows 11)

## Usage

### Option 1: Run the Batch File (Recommended for Windows)

Double-click `regenerate-frequency-table.bat` or run from command prompt:

```cmd
scripts\regenerate-frequency-table.bat
```

### Option 2: Run PowerShell Script Directly

```powershell
# From project root directory
.\scripts\regenerate-frequency-table.ps1

# With custom parameters
.\scripts\regenerate-frequency-table.ps1 -ContainerName "my_postgres" -OutputPath "custom/path/frequency_table.json"
```

### Option 3: Run from Any Directory

```powershell
# Navigate to project directory first
cd "E:\Repos\pepadb-docker"
.\scripts\regenerate-frequency-table.ps1
```

## What the Script Does

1. **Validates Environment**

   - Checks if Docker is running
   - Verifies PostgreSQL container is active
   - Loads environment variables from `.env` file

2. **Connects to Database**

   - Uses Docker exec to connect to PostgreSQL container
   - Executes the `pepadb.get_frequency_table()` function
   - Retrieves JSON data containing frequency table

3. **Updates JSON File**

   - Writes data to `nginx/html/home/json/frequency_table.json`
   - Uses UTF-8 encoding for web compatibility
   - Validates JSON format

4. **Provides Feedback**
   - Shows progress with colored output
   - Displays record count and sample data
   - Indicates if container rebuild is needed

## Expected Output

```
🔄 Regenerating frequency_table.json...
✅ Container 'pepadb_postgres' is running
📄 Loading environment variables from .env
🔍 Connecting to database: pepadb as user: pepadb
🔄 Executing database query...
✅ Retrieved valid JSON data from database
💾 Writing JSON data to: nginx/html/home/json/frequency_table.json
✅ Successfully wrote frequency_table.json
📊 File size: 45.2 KB
✅ Validation successful: 1247 records in frequency table
📋 Sample data preview:
   Site: Abri Pataud | Type: bead | Material: Amber | Count: 3
   Site: Abric Romani | Type: pendant | Material: Shell | Count: 1
   Site: Arene Candide | Type: bead | Material: Shell | Count: 45
   ... and 1244 more records

🎉 frequency_table.json regeneration completed successfully!
📝 Note: If you're using Docker, you may need to rebuild the nginx container
   to see changes: docker-compose build nginx && docker-compose up -d
```

## Troubleshooting

### "Container not running" Error

- Start containers: `docker-compose up -d`
- Check status: `docker-compose ps`

### "Docker not accessible" Error

- Start Docker Desktop
- Wait for Docker to fully initialize

### "Database returned empty result" Error

- Verify database has data: `docker-compose logs postgres`
- Check if import was successful
- Ensure `get_frequency_table()` function exists

### Permission Errors

- Run PowerShell as Administrator
- Check file permissions on output directory

### PostgreSQL Connection Errors

- Verify `.env` file has correct database credentials
- Check container logs: `docker-compose logs postgres`

## When to Run This Script

- **After data imports** - When new archaeological data is added
- **After schema changes** - When database structure is modified
- **Regular updates** - As part of data maintenance workflow
- **Before deployments** - To ensure web interface has latest data

## Integration with Development Workflow

The script is designed to be run manually when needed, but could be integrated into:

- **CI/CD pipelines** - Automated regeneration during deployments
- **Scheduled tasks** - Regular data updates
- **Data import workflows** - Automatic refresh after new data arrives

## File Location

The generated `frequency_table.json` is saved to:

```
nginx/html/home/json/frequency_table.json
```

This location is copied into the nginx Docker container during build time. If the container is already running, you'll need to rebuild it to see the changes:

```bash
docker-compose build nginx && docker-compose up -d
```
