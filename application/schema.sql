-- Cafe Management System Database Schema
-- AWS VPC Two-Tier Architecture
-- Author: jonesagastin20
-- Date: December 2025
-- ========================================

-- Create database if not exists
CREATE DATABASE IF NOT EXISTS cafe_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE cafe_db;

-- ========================================
-- Menu Items Table
-- ========================================
CREATE TABLE IF NOT EXISTS menu_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    item_name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL CHECK (price >= 0),
    category ENUM('Beverage', 'Food', 'Dessert') NOT NULL,
    description TEXT DEFAULT NULL,
    is_available BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    -- Indexes for better query performance
    INDEX idx_category (category),
    INDEX idx_availability (is_available),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- Create Application User
-- ========================================
-- Note: Change 'YourStrongPassword123!' to a secure password

CREATE USER IF NOT EXISTS 'cafe_user'@'localhost' 
    IDENTIFIED BY 'YourStrongPassword123!';

-- Grant specific permissions (least privilege principle)
GRANT SELECT, INSERT, UPDATE, DELETE ON cafe_db.menu_items TO 'cafe_user'@'localhost';

-- Apply permission changes
FLUSH PRIVILEGES;

-- ========================================
-- Sample Data (Optional)
-- ========================================
-- Uncomment the following lines to insert sample data

INSERT INTO menu_items (item_name, price, category, description) VALUES
-- Beverages
('Cappuccino', 150.00, 'Beverage', 'Classic Italian coffee with steamed milk foam'),
('Masala Chai', 50.00, 'Beverage', 'Traditional Indian spiced tea'),
('Cold Brew Coffee', 180.00, 'Beverage', 'Smooth, cold-steeped coffee served over ice'),
('Green Tea', 80.00, 'Beverage', 'Premium Japanese green tea'),
('Mango Smoothie', 120.00, 'Beverage', 'Fresh mango blended with yogurt'),

-- Food
('Paneer Sandwich', 120.00, 'Food', 'Grilled sandwich with cottage cheese and veggies'),
('Chicken Burger', 180.00, 'Food', 'Juicy chicken patty with fresh toppings'),
('Veg Pasta', 150.00, 'Food', 'Creamy pasta with seasonal vegetables'),
('Caesar Salad', 140.00, 'Food', 'Crisp romaine lettuce with classic Caesar dressing'),
('Margherita Pizza', 250.00, 'Food', 'Classic pizza with tomato, mozzarella, and basil'),

-- Desserts
('Chocolate Brownie', 90.00, 'Dessert', 'Rich chocolate brownie with walnuts'),
('Cheesecake', 150.00, 'Dessert', 'New York style creamy cheesecake'),
('Tiramisu', 180.00, 'Dessert', 'Italian coffee-flavored layered dessert'),
('Ice Cream Sundae', 120.00, 'Dessert', 'Vanilla ice cream with chocolate sauce'),
('Gulab Jamun', 80.00, 'Dessert', 'Traditional Indian milk-solid dessert');

-- ========================================
-- Useful Queries
-- ========================================

-- View all menu items
-- SELECT * FROM menu_items ORDER BY category, item_name;

-- View items by category
-- SELECT * FROM menu_items WHERE category = 'Beverage';

-- Count items by category
-- SELECT category, COUNT(*) as count FROM menu_items GROUP BY category;

-- Get total inventory value
-- SELECT SUM(price) as total_value FROM menu_items;

-- Search items
-- SELECT * FROM menu_items WHERE item_name LIKE '%coffee%';

-- ========================================
-- Backup Command (Run from terminal)
-- ========================================
-- mysqldump -u root -p cafe_db > cafe_db_backup.sql

-- ========================================
-- Restore Command (Run from terminal)
-- ========================================
-- mysql -u root -p cafe_db < cafe_db_backup.sql
