<?php
/**
 * Database Configuration Example
 * AWS VPC Two-Tier Cafe Management System
 * 
 * INSTRUCTIONS:
 * 1. Copy this file to db_config.php
 * 2. Update the credentials below
 * 3. db_config.php is gitignored for security
 * 
 * @author jonesagastin20
 * @version 1.0.0
 */

// Database connection parameters
$db_host = 'localhost';           // Database host
$db_name = 'cafe_db';             // Database name
$db_user = 'cafe_user';           // Database username
$db_pass = 'YourStrongPassword123!'; // Database password - CHANGE THIS!

// Create connection
$conn = new mysqli($db_host, $db_user, $db_pass, $db_name);

// Check connection
if ($conn->connect_error) {
    // Log error (in production, log to file instead of displaying)
    error_log("Database connection failed: " . $conn->connect_error);

    // Display user-friendly error
    die("
    <div style='font-family: Arial, sans-serif; max-width: 600px; margin: 50px auto; padding: 20px; border: 1px solid #e74c3c; border-radius: 8px; background: #fdf2f2;'>
        <h2 style='color: #e74c3c; margin-top: 0;'>⚠️ Database Connection Error</h2>
        <p>Unable to connect to the database. Please check:</p>
        <ul>
            <li>MariaDB service is running: <code>sudo systemctl status mariadb</code></li>
            <li>Database 'cafe_db' exists: <code>mysql -u root -p -e 'SHOW DATABASES;'</code></li>
            <li>User credentials are correct</li>
            <li>User has proper permissions</li>
        </ul>
        <p><strong>For development:</strong> Run the database initialization script:</p>
        <pre style='background: #333; color: #fff; padding: 10px; border-radius: 4px;'>sudo mysql -u root -p < application/schema.sql</pre>
    </div>
    ");
}

// Set character set to UTF-8
$conn->set_charset("utf8mb4");

// Optional: Set timezone
date_default_timezone_set('Asia/Kolkata');

/**
 * Security Note:
 * In production, consider using:
 * 1. Environment variables for credentials
 * 2. AWS Secrets Manager
 * 3. Parameter Store
 * 
 * Example with environment variables:
 * $db_host = getenv('DB_HOST') ?: 'localhost';
 * $db_name = getenv('DB_NAME') ?: 'cafe_db';
 * $db_user = getenv('DB_USER') ?: 'cafe_user';
 * $db_pass = getenv('DB_PASS') ?: '';
 */
?>