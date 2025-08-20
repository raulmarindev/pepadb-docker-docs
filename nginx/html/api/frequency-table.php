<?php
/**
 * PEPAdb Frequency Table API Endpoint
 * 
 * This endpoint replaces the static JSON file with dynamic data
 * fetched directly from the PostgreSQL database.
 * 
 * Returns JSON data in the same format as the original static file
 * to maintain compatibility with the existing Bootstrap Table implementation.
 */

// Set response headers
header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-cache, must-revalidate');
header('Expires: Thu, 19 Nov 1981 08:52:00 GMT');

// Enable error reporting for debugging (remove in production)
ini_set('display_errors', 1);
error_reporting(E_ALL);

try {
    // Database connection parameters
    $host = 'pepadb_postgres';  // Docker service name
    $port = '5432';
    $dbname = 'pepadb';
    $username = 'reader';  // Read-only user for security
    
    // Try both methods to get the password
    $password_env = $_ENV['POSTGRES_READER_PASSWORD'] ?? null;
    $password_getenv = getenv('POSTGRES_READER_PASSWORD');
    $password = $password_getenv ?: ($password_env ?: '1234');
    
    // Debug output - remove this in production
    error_log("DEBUG: Environment variables:");
    error_log("DEBUG: \$_ENV['POSTGRES_READER_PASSWORD'] = " . ($password_env ?: 'NOT SET'));
    error_log("DEBUG: getenv('POSTGRES_READER_PASSWORD') = " . ($password_getenv ?: 'NOT SET'));
    error_log("DEBUG: Using password: " . $password);
    error_log("DEBUG: Connection string: host=$host port=$port dbname=$dbname user=$username");
    
    // Create PDO connection
    $dsn = "pgsql:host={$host};port={$port};dbname={$dbname};options='--client_encoding=UTF8'";
    $pdo = new PDO($dsn, $username, $password, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false,
    ]);
    
    // Use the direct join query from the SQL script (same query used to populate database_table)
    $stmt = $pdo->prepare("
        SELECT 
            fj.id_structure as id,
            INITCAP(fj.Structure) as structure,
            INITCAP(fj.Admin0) as country,
            INITCAP(fj.admin1) as admin1,
            INITCAP(fj.admin2) as admin2,
            INITCAP(fj.Type) as struc_type,
            fj.SPD as millennium,
            INITCAP(r.type) as type,
            INITCAP(r.\"raw.material\") as raw_material,
            COUNT(r.\"raw.material\") as n_items
        FROM pepadb.full_joint fj
        INNER JOIN pepadb.recsha r ON fj.id_site = r.id_site AND fj.id_structure = r.\"id_structure.x\"
        WHERE fj.Structure IS NOT NULL AND fj.Structure != '' AND r.published = true
        GROUP BY fj.id_structure, fj.Structure, fj.Admin0, fj.admin1, fj.admin2, fj.Type, fj.SPD, r.type, r.\"raw.material\"
        ORDER BY fj.id_structure, fj.Structure, fj.Admin0, fj.admin1, fj.admin2, fj.Type, fj.SPD, r.type, r.\"raw.material\"
    ");
    $stmt->execute();
    $data = $stmt->fetchAll();
    
    // Output JSON in the same format as the original file
    echo json_encode($data, JSON_UNESCAPED_UNICODE | JSON_NUMERIC_CHECK);
    
} catch (PDOException $e) {
    // Log error and return error response
    error_log("Database error in frequency-table.php: " . $e->getMessage());
    
    http_response_code(503);
    echo json_encode([
        'error' => 'Database temporarily unavailable',
        'message' => 'We\'re having trouble accessing the database right now. Please try again in a few moments.',
        'action' => 'Please refresh the page or try again later.'
    ]);
    
} catch (Exception $e) {
    // Log error and return error response
    error_log("General error in frequency-table.php: " . $e->getMessage());
    
    http_response_code(500);
    echo json_encode([
        'error' => 'Something went wrong',
        'message' => 'We encountered an unexpected problem. Our team has been notified.',
        'action' => 'Please refresh the page or try again later.'
    ]);
}
?> 