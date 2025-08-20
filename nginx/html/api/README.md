# PEPAdb API Endpoints

This directory contains dynamic API endpoints that replace static JSON files with real-time database queries.

## Available Endpoints

### `/api/frequency-table.php`

**Purpose:** Provides dynamic frequency table data for the database interface page.

**Method:** GET

**Response:** JSON array containing archaeological frequency data

**Response Format:**

```json
[
  {
    "id": 1,
    "structure": "Archaeological Structure Name",
    "country": "Country Name",
    "admin1": "Administration Level 1",
    "admin2": "Administration Level 2",
    "struc_type": "Structure Type",
    "millennium": "Time Period",
    "type": "Item Type",
    "raw_material": "Material Type",
    "n_items": 123
  }
]
```

**Features:**

- Real-time data from PostgreSQL database
- Uses read-only database user for security
- Error handling with fallback queries
- Rate limiting protection
- UTF-8 encoding support
- Compatible with Bootstrap Table

**Replaces:** `/json/frequency_table.json` static file

## Security

- All endpoints use rate limiting (10 requests/second)
- Database connections use read-only user account
- Error responses don't expose sensitive information
- HTTPS enforced for all requests

## Error Handling

If database connection fails, endpoints return:

```json
{
  "error": "Database connection failed",
  "message": "Unable to fetch data. Please try again later."
}
```

## Dependencies

- PHP 8.4 with PDO PostgreSQL extension
- PostgreSQL database with `pepadb` schema
- Nginx with PHP-FPM configuration
