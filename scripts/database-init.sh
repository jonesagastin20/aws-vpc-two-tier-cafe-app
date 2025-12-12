#!/bin/bash

# ========================================
# Database Initialization Script
# AWS VPC Two-Tier Cafe Management System
# ========================================
# Author: jonesagastin20
# Date: December 2025
# ========================================

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_header() {
    echo -e "\n${BLUE}==========================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}==========================================${NC}\n"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

# Configuration
DB_NAME="cafe_db"
DB_USER="cafe_user"
DEFAULT_PASSWORD="YourStrongPassword123!"

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCHEMA_FILE="${SCRIPT_DIR}/../application/schema.sql"

print_header "Database Initialization"

# Check if MariaDB is running
if ! systemctl is-active --quiet mariadb; then
    print_error "MariaDB is not running!"
    echo "Start MariaDB with: sudo systemctl start mariadb"
    exit 1
fi
print_success "MariaDB is running"

# Check if schema file exists
if [ ! -f "$SCHEMA_FILE" ]; then
    print_error "Schema file not found: $SCHEMA_FILE"
    exit 1
fi
print_success "Schema file found"

echo ""
echo "This script will:"
echo "  1. Create database: ${DB_NAME}"
echo "  2. Create user: ${DB_USER}"
echo "  3. Import schema and sample data"
echo ""

# Prompt for MySQL root password
echo -n "Enter MySQL root password (press Enter if none): "
read -s MYSQL_ROOT_PASS
echo ""

# Prompt for new application user password
echo ""
echo -n "Enter password for ${DB_USER} (or press Enter for default): "
read -s APP_PASSWORD
echo ""

if [ -z "$APP_PASSWORD" ]; then
    APP_PASSWORD="$DEFAULT_PASSWORD"
    print_warning "Using default password. Change this in production!"
fi

print_header "Creating Database and User"

# Create database and user
if [ -z "$MYSQL_ROOT_PASS" ]; then
    MYSQL_CMD="sudo mysql"
else
    MYSQL_CMD="sudo mysql -u root -p${MYSQL_ROOT_PASS}"
fi

# Create database
$MYSQL_CMD -e "CREATE DATABASE IF NOT EXISTS ${DB_NAME} CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;" 2>/dev/null
print_success "Database '${DB_NAME}' created"

# Create user
$MYSQL_CMD -e "CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost' IDENTIFIED BY '${APP_PASSWORD}';" 2>/dev/null
print_success "User '${DB_USER}' created"

# Grant privileges
$MYSQL_CMD -e "GRANT ALL PRIVILEGES ON ${DB_NAME}.* TO '${DB_USER}'@'localhost';" 2>/dev/null
$MYSQL_CMD -e "FLUSH PRIVILEGES;" 2>/dev/null
print_success "Privileges granted"

print_header "Importing Schema"

# Import schema (excluding user creation since we created manually with custom password)
$MYSQL_CMD ${DB_NAME} -e "
CREATE TABLE IF NOT EXISTS menu_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    item_name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL CHECK (price >= 0),
    category ENUM('Beverage', 'Food', 'Dessert') NOT NULL,
    description TEXT DEFAULT NULL,
    is_available BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_category (category),
    INDEX idx_availability (is_available),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
" 2>/dev/null

print_success "Schema imported"

# Ask about sample data
echo ""
echo -n "Would you like to insert sample data? (y/n): "
read INSERT_SAMPLE

if [ "$INSERT_SAMPLE" = "y" ] || [ "$INSERT_SAMPLE" = "Y" ]; then
    print_header "Inserting Sample Data"
    
    $MYSQL_CMD ${DB_NAME} -e "
    INSERT INTO menu_items (item_name, price, category, description) VALUES
    ('Cappuccino', 150.00, 'Beverage', 'Classic Italian coffee with steamed milk foam'),
    ('Masala Chai', 50.00, 'Beverage', 'Traditional Indian spiced tea'),
    ('Cold Brew Coffee', 180.00, 'Beverage', 'Smooth, cold-steeped coffee served over ice'),
    ('Paneer Sandwich', 120.00, 'Food', 'Grilled sandwich with cottage cheese and veggies'),
    ('Chicken Burger', 180.00, 'Food', 'Juicy chicken patty with fresh toppings'),
    ('Chocolate Brownie', 90.00, 'Dessert', 'Rich chocolate brownie with walnuts'),
    ('Cheesecake', 150.00, 'Dessert', 'New York style creamy cheesecake');
    " 2>/dev/null
    
    print_success "Sample data inserted"
fi

print_header "Verification"

# Verify database
TABLES=$($MYSQL_CMD ${DB_NAME} -e "SHOW TABLES;" 2>/dev/null | tail -n +2)
echo "Tables in ${DB_NAME}:"
echo "$TABLES"
echo ""

RECORD_COUNT=$($MYSQL_CMD ${DB_NAME} -e "SELECT COUNT(*) FROM menu_items;" 2>/dev/null | tail -n 1)
print_success "Menu items in database: ${RECORD_COUNT}"

# Test application user connection
if mysql -u ${DB_USER} -p"${APP_PASSWORD}" -e "SELECT 1;" ${DB_NAME} &>/dev/null; then
    print_success "Application user can connect to database"
else
    print_warning "Application user connection test failed. Check credentials."
fi

print_header "Database Initialization Complete!"

echo -e "${GREEN}Configuration Summary:${NC}"
echo "----------------------------------------"
echo "Database:  ${DB_NAME}"
echo "User:      ${DB_USER}"
echo "Host:      localhost"
echo ""
echo -e "${YELLOW}Update these in your db_config.php:${NC}"
echo "----------------------------------------"
echo "\$db_host = 'localhost';"
echo "\$db_name = '${DB_NAME}';"
echo "\$db_user = '${DB_USER}';"
echo "\$db_pass = 'YOUR_PASSWORD';"
echo ""
