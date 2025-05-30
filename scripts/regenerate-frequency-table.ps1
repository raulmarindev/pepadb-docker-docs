#!/usr/bin/env pwsh

# Regenerate frequency_table.json from PostgreSQL database
# This script connects to the PEPAdb PostgreSQL container and extracts the latest data

param(
    [string]$ContainerName = "pepadb_postgres",
    [string]$OutputPath = "nginx/html/home/json/frequency_table.json"
)

Write-Host "🔄 Regenerating frequency_table.json..." -ForegroundColor Cyan

# Check if Docker is running
try {
    docker info | Out-Null
    if ($LASTEXITCODE -ne 0) {
        throw "Docker is not running"
    }
} catch {
    Write-Host "❌ Error: Docker is not running or not accessible" -ForegroundColor Red
    Write-Host "Please start Docker Desktop and try again." -ForegroundColor Yellow
    exit 1
}

# Check if container exists and is running
$containerExists = docker ps --filter "name=$ContainerName" --format "{{.Names}}" | Where-Object { $_ -eq $ContainerName }
if (-not $containerExists) {
    Write-Host "❌ Error: Container '$ContainerName' is not running" -ForegroundColor Red
    Write-Host "Please start the container with: docker-compose up -d" -ForegroundColor Yellow
    exit 1
}

Write-Host "✅ Container '$ContainerName' is running" -ForegroundColor Green

# Load environment variables from .env file if it exists
$envFile = ".env"
if (Test-Path $envFile) {
    Write-Host "📄 Loading environment variables from $envFile" -ForegroundColor Blue
    Get-Content $envFile | ForEach-Object {
        if ($_ -match '^([^#][^=]*)=(.*)$') {
            [Environment]::SetEnvironmentVariable($matches[1], $matches[2], "Process")
        }
    }
} else {
    Write-Host "⚠️ Warning: .env file not found, using default values" -ForegroundColor Yellow
}

# Get database connection details from environment or use defaults
$dbUser = $env:POSTGRES_USER ?? "pepadb"
$dbPassword = $env:POSTGRES_PASSWORD ?? "pepadb123"
$dbName = $env:POSTGRES_DB ?? "pepadb"

Write-Host "🔍 Connecting to database: $dbName as user: $dbUser" -ForegroundColor Blue

# Check encoding in the database and offer to fix it
Write-Host "🔍 Checking database encoding..." -ForegroundColor Blue

$encodingTestQuery = "SELECT Admin0, COUNT(*) as count FROM pepadb.full_joint WHERE Admin0 LIKE '%├%' GROUP BY Admin0 LIMIT 5;"

try {
    $encodingResult = docker exec -i $ContainerName psql -U $dbUser -d $dbName -t -A -c $encodingTestQuery

    Write-Host "Encoding result: $encodingResult" -ForegroundColor Blue
    
    if ($encodingResult -and $encodingResult.ToString().Contains("├")) {
        Write-Host "⚠️ Database contains encoding issues:" -ForegroundColor Yellow
        $encodingResult | ForEach-Object { 
            if ($_ -and $_.Contains("├")) {
                Write-Host "   $($_.Split('|')[0]) (appears $($_.Split('|')[1]) times)" -ForegroundColor Red
            }
        }
        
        Write-Host ""
        Write-Host "🔧 Would you like to fix the encoding in the database? (y/N)" -ForegroundColor Cyan
        $userResponse = Read-Host
        
        if ($userResponse -eq 'y' -or $userResponse -eq 'Y') {
            Write-Host "🔄 Fixing database encoding..." -ForegroundColor Blue
            
            # SQL to fix common encoding issues
            $fixEncodingQuery = @"
-- Fix common Spanish encoding issues
UPDATE pepadb.full_joint SET Admin0 = 'España' WHERE Admin0 LIKE '%Espa├▒a%';
UPDATE pepadb.full_joint SET admin1 = REPLACE(admin1, '├⌐', 'é');
UPDATE pepadb.full_joint SET admin1 = REPLACE(admin1, '├▒', 'ñ');
UPDATE pepadb.full_joint SET admin1 = REPLACE(admin1, '├í', 'á');
UPDATE pepadb.full_joint SET admin1 = REPLACE(admin1, '├│', 'ó');
UPDATE pepadb.full_joint SET admin1 = REPLACE(admin1, '├╣', 'ú');
UPDATE pepadb.full_joint SET admin1 = REPLACE(admin1, '├¡', 'í');
UPDATE pepadb.full_joint SET admin1 = REPLACE(admin1, '├º', 'ü');

UPDATE pepadb.full_joint SET admin2 = REPLACE(admin2, '├⌐', 'é');
UPDATE pepadb.full_joint SET admin2 = REPLACE(admin2, '├▒', 'ñ');
UPDATE pepadb.full_joint SET admin2 = REPLACE(admin2, '├í', 'á');
UPDATE pepadb.full_joint SET admin2 = REPLACE(admin2, '├│', 'ó');
UPDATE pepadb.full_joint SET admin2 = REPLACE(admin2, '├╣', 'ú');
UPDATE pepadb.full_joint SET admin2 = REPLACE(admin2, '├¡', 'í');
UPDATE pepadb.full_joint SET admin2 = REPLACE(admin2, '├º', 'ü');

UPDATE pepadb.full_joint SET Structure = REPLACE(Structure, '├⌐', 'é');
UPDATE pepadb.full_joint SET Structure = REPLACE(Structure, '├▒', 'ñ');
UPDATE pepadb.full_joint SET Structure = REPLACE(Structure, '├í', 'á');
UPDATE pepadb.full_joint SET Structure = REPLACE(Structure, '├│', 'ó');
UPDATE pepadb.full_joint SET Structure = REPLACE(Structure, '├╣', 'ú');
UPDATE pepadb.full_joint SET Structure = REPLACE(Structure, '├¡', 'í');
UPDATE pepadb.full_joint SET Structure = REPLACE(Structure, '├º', 'ü');

-- Recreate derived tables with corrected data
DROP TABLE IF EXISTS pepadb.database_table;
CREATE TABLE pepadb.database_table AS (
SELECT 
    fj.id_structure as id,
    fj.Structure as structure,
    fj.Admin0 as country,
    fj.admin1,
    fj.admin2,
    fj.Type as struc_type,
    fj.SPD as millennium,
    r.type,
    r."raw.material" as raw_material,
    COUNT(r."raw.material") as n_items
FROM pepadb.full_joint fj
LEFT JOIN pepadb.recsha r ON fj.id_site = r.id_site AND fj.id_structure = r."id_structure.x"
WHERE r.id_inv IS NOT NULL
GROUP BY fj.id_structure, fj.Structure, fj.Admin0, fj.admin1, fj.admin2, fj.Type, fj.SPD, r.type, r."raw.material"
ORDER BY fj.id_structure, fj.Structure, fj.Admin0, fj.admin1, fj.admin2, fj.Type, fj.SPD, r.type, r."raw.material"
);

SELECT 'Encoding fixes applied successfully' as result;
"@
            
            docker exec -i $ContainerName psql -U $dbUser -d $dbName -c $fixEncodingQuery
            
            if ($LASTEXITCODE -eq 0) {
                Write-Host "✅ Database encoding fixed successfully" -ForegroundColor Green
            } else {
                Write-Host "⚠️ Some encoding fixes may have failed" -ForegroundColor Yellow
            }
        }
    } else {
        Write-Host "✅ No encoding issues detected in database" -ForegroundColor Green
    }
} catch {
    Write-Host "⚠️ Could not check database encoding" -ForegroundColor Yellow
}

# Execute the PostgreSQL function to get frequency table data using simple query method
Write-Host "🔄 Extracting frequency table data..." -ForegroundColor Blue

$psqlCommand = "COPY (SELECT pepadb.get_frequency_table()) TO STDOUT;"

try {
    # Add explicit UTF-8 handling to your script
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
    [Console]::InputEncoding = [System.Text.Encoding]::UTF8

    $result = docker exec -i -e "LC_ALL=C.UTF-8" -e "LANG=C.UTF-8" -e "PGCLIENTENCODING=UTF8" $ContainerName psql -U $dbUser -d $dbName -c $psqlCommand
    
    if ($LASTEXITCODE -ne 0) {
        throw "PostgreSQL query failed with exit code $LASTEXITCODE"
    }

    # Clean up the result - remove any extra whitespace and get the JSON
    $jsonData = ($result | Out-String).Trim()
    
    if ([string]::IsNullOrWhiteSpace($jsonData) -or $jsonData -eq "null") {
        throw "Database returned empty or null result"
    }

    # Validate JSON format
    try {
        $jsonData | ConvertFrom-Json | Out-Null
        Write-Host "✅ Retrieved valid JSON data from database" -ForegroundColor Green
    } catch {
        throw "Invalid JSON returned from database: $($_.Exception.Message)"
    }

} catch {
    Write-Host "❌ Error executing database query: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# Ensure output directory exists
$outputDir = Split-Path -Parent $OutputPath
if (-not (Test-Path $outputDir)) {
    Write-Host "📁 Creating output directory: $outputDir" -ForegroundColor Blue
    New-Item -ItemType Directory -Path $outputDir -Force | Out-Null
}

# Write JSON data to file
try {
    Write-Host "💾 Writing JSON data to: $OutputPath" -ForegroundColor Blue
    
    # Use UTF8 encoding without BOM for web compatibility
    $utf8NoBom = New-Object System.Text.UTF8Encoding $false
    [System.IO.File]::WriteAllText((Resolve-Path $OutputPath -ErrorAction Stop), $jsonData, $utf8NoBom)
    
    Write-Host "✅ Successfully wrote frequency_table.json" -ForegroundColor Green
    
    # Display file size
    $fileSize = (Get-Item $OutputPath).Length
    Write-Host "📊 File size: $([math]::Round($fileSize / 1KB, 2)) KB" -ForegroundColor Blue
    
} catch {
    Write-Host "❌ Error writing file: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# Validate the written file
try {
    $writtenContent = [System.IO.File]::ReadAllText($OutputPath, [System.Text.Encoding]::UTF8)
    $parsedJson = $writtenContent | ConvertFrom-Json
    $recordCount = ($parsedJson | Measure-Object).Count
    
    Write-Host "✅ Validation successful: $recordCount records in frequency table" -ForegroundColor Green
    
    # Check for encoding issues
    if ($writtenContent -match "├") {
        Write-Host "⚠️ Warning: Still contains encoding issues - consider running the encoding fix" -ForegroundColor Yellow
    } else {
        Write-Host "✅ No encoding issues detected in output" -ForegroundColor Green
    }
    
    # Show sample of first few records
    if ($recordCount -gt 0) {
        Write-Host "📋 Sample data preview:" -ForegroundColor Blue
        $parsedJson | Select-Object -First 3 | ForEach-Object {
            $siteDisplay = if ($_.structure) { $_.structure } else { "N/A" }
            $materialDisplay = if ($_.raw_material) { $_.raw_material } else { "N/A" }
            $countryDisplay = if ($_.country) { $_.country } else { "N/A" }
            Write-Host "   Site: $siteDisplay | Country: $countryDisplay | Material: $materialDisplay | Count: $($_.n_items)" -ForegroundColor Gray
        }
        if ($recordCount -gt 3) {
            Write-Host "   ... and $($recordCount - 3) more records" -ForegroundColor Gray
        }
    }
    
} catch {
    Write-Host "⚠️ Warning: Could not validate written file: $($_.Exception.Message)" -ForegroundColor Yellow
}

Write-Host "" -ForegroundColor White
Write-Host "🎉 frequency_table.json regeneration completed successfully!" -ForegroundColor Green
Write-Host "📝 Note: If you're using Docker, you may need to rebuild the nginx container" -ForegroundColor Yellow
Write-Host "   to see changes: docker-compose build nginx && docker-compose up -d" -ForegroundColor Yellow