<?php
echo "Environment variables:\n";
echo "POSTGRES_DB: " . ($_ENV['POSTGRES_DB'] ?? 'NOT SET') . "\n";
echo "POSTGRES_READER_PASSWORD: " . ($_ENV['POSTGRES_READER_PASSWORD'] ?? 'NOT SET') . "\n";

echo "\nTesting database connection...\n";

try {
    $host = 'pepadb_postgres';
    $port = '5432';
    $dbname = 'pepadb';
    $username = 'reader';
    $password = $_ENV['POSTGRES_READER_PASSWORD'] ?? '1234';
    
    echo "Connecting to: host=$host port=$port dbname=$dbname user=$username\n";
    
    $dsn = "pgsql:host=$host;port=$port;dbname=$dbname;options='--client_encoding=UTF8'";
    $pdo = new PDO($dsn, $username, $password, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false,
    ]);
    
    echo "✓ Connection successful!\n";
    
    // Test a simple query
    $stmt = $pdo->query("SELECT 1 as test");
    $result = $stmt->fetch();
    echo "✓ Query test successful: " . $result['test'] . "\n";
    
} catch (Exception $e) {
    echo "✗ Connection failed: " . $e->getMessage() . "\n";
}
?> 