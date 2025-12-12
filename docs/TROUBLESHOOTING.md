# 🔧 Troubleshooting Guide

## AWS VPC Two-Tier Cafe Management System

This guide covers common issues and their solutions during deployment and operation.

---

## Table of Contents

1. [VPC & Networking Issues](#vpc--networking-issues)
2. [EC2 Connection Issues](#ec2-connection-issues)
3. [LAMP Stack Issues](#lamp-stack-issues)
4. [Database Issues](#database-issues)
5. [Application Issues](#application-issues)
6. [Performance Issues](#performance-issues)

---

## VPC & Networking Issues

### ❌ Cannot Access EC2 Instance from Internet

**Symptoms:**
- SSH connection times out
- HTTP requests don't reach the server

**Solutions:**

1. **Check Internet Gateway attachment**
   ```
   VPC Dashboard → Internet Gateways → Verify attached to your VPC
   ```

2. **Verify Route Table configuration**
   ```
   Route Tables → Public-RT → Routes
   - Should have: 0.0.0.0/0 → igw-xxxxx
   ```

3. **Check Subnet Association**
   ```
   Your subnet must be associated with the public route table
   ```

4. **Enable Auto-assign Public IP**
   ```
   Subnets → Public-Subnet → Edit subnet settings → Enable auto-assign public IPv4
   ```

### ❌ Private Subnet Cannot Access Internet

**Symptoms:**
- Cannot update packages in private subnet
- Outbound connections fail

**Solutions:**

1. **Verify NAT Gateway is active**
   ```
   VPC Dashboard → NAT Gateways → Status should be "Available"
   ```

2. **Check Private Route Table**
   ```
   Route Tables → Private-RT → Routes
   - Should have: 0.0.0.0/0 → nat-xxxxx
   ```

3. **Ensure NAT Gateway is in Public Subnet**

---

## EC2 Connection Issues

### ❌ SSH Connection Refused

**Symptoms:**
- `Connection refused` error
- `Permission denied` error

**Solutions:**

1. **Check Security Group Rules**
   ```
   Security Groups → WebServer-SG → Inbound Rules
   - SSH (22) should allow your IP
   ```

2. **Verify Key Pair Permissions**
   ```bash
   # Linux/Mac
   chmod 400 your-key.pem
   
   # Windows PowerShell
   icacls your-key.pem /inheritance:r
   icacls your-key.pem /grant:r "$($env:USERNAME):R"
   ```

3. **Use Correct Username**
   ```bash
   # Amazon Linux
   ssh -i your-key.pem ec2-user@IP
   
   # Ubuntu
   ssh -i your-key.pem ubuntu@IP
   ```

4. **Check Instance State**
   ```
   EC2 Dashboard → Instances → Status should be "running"
   ```

### ❌ SSH Connection Timeout

**Solutions:**

1. **Check Security Group Source IP**
   - Your IP may have changed (especially on mobile/dynamic IP)
   - Update security group to allow current IP

2. **Verify Instance Public IP**
   - Instance may have new IP after stop/start
   - Use Elastic IP for persistent addressing

3. **Check Network ACLs**
   ```
   VPC → Network ACLs → Verify inbound/outbound rules allow traffic
   ```

---

## LAMP Stack Issues

### ❌ Apache Not Starting

**Symptoms:**
- `Failed to start httpd.service`
- Port 80 already in use

**Solutions:**

1. **Check Apache status**
   ```bash
   sudo systemctl status httpd
   sudo journalctl -xeu httpd
   ```

2. **Check for port conflicts**
   ```bash
   sudo netstat -tlnp | grep :80
   sudo lsof -i :80
   ```

3. **Fix configuration errors**
   ```bash
   sudo apachectl configtest
   ```

4. **Restart Apache**
   ```bash
   sudo systemctl restart httpd
   ```

### ❌ PHP Not Working

**Symptoms:**
- PHP code displays as plain text
- `.php` files download instead of execute

**Solutions:**

1. **Verify PHP installation**
   ```bash
   php -v
   rpm -qa | grep php
   ```

2. **Check Apache PHP module**
   ```bash
   sudo apachectl -M | grep php
   ```

3. **Restart Apache after PHP install**
   ```bash
   sudo systemctl restart httpd
   ```

4. **Test PHP**
   ```bash
   echo "<?php phpinfo(); ?>" | sudo tee /var/www/html/info.php
   # Visit http://YOUR_IP/info.php
   # Delete after testing: sudo rm /var/www/html/info.php
   ```

### ❌ MariaDB Not Starting

**Solutions:**

1. **Check MariaDB status**
   ```bash
   sudo systemctl status mariadb
   sudo journalctl -xeu mariadb
   ```

2. **Check disk space**
   ```bash
   df -h
   ```

3. **Fix permissions**
   ```bash
   sudo chown -R mysql:mysql /var/lib/mysql
   ```

4. **Start in safe mode**
   ```bash
   sudo mysqld_safe --skip-grant-tables &
   ```

---

## Database Issues

### ❌ Cannot Connect to Database

**Symptoms:**
- `Access denied for user`
- `Can't connect to MySQL server`

**Solutions:**

1. **Verify MariaDB is running**
   ```bash
   sudo systemctl status mariadb
   ```

2. **Check credentials in db_config.php**
   ```php
   $host = 'localhost';
   $dbname = 'cafe_db';
   $username = 'cafe_user';
   $password = 'YourPassword';
   ```

3. **Test connection manually**
   ```bash
   mysql -u cafe_user -p
   ```

4. **Reset user password**
   ```sql
   ALTER USER 'cafe_user'@'localhost' IDENTIFIED BY 'NewPassword';
   FLUSH PRIVILEGES;
   ```

### ❌ Database Does Not Exist

**Solutions:**

1. **Create database**
   ```sql
   CREATE DATABASE cafe_db;
   ```

2. **Import schema**
   ```bash
   sudo mysql -u root -p cafe_db < application/schema.sql
   ```

3. **Verify database exists**
   ```sql
   SHOW DATABASES;
   USE cafe_db;
   SHOW TABLES;
   ```

### ❌ Table Does Not Exist

**Solutions:**

1. **Create table manually**
   ```sql
   USE cafe_db;
   
   CREATE TABLE menu_items (
       id INT AUTO_INCREMENT PRIMARY KEY,
       item_name VARCHAR(100) NOT NULL,
       price DECIMAL(10,2) NOT NULL,
       category ENUM('Beverage', 'Food', 'Dessert') NOT NULL,
       created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
   );
   ```

---

## Application Issues

### ❌ Blank Page / 500 Internal Server Error

**Solutions:**

1. **Check Apache error logs**
   ```bash
   sudo tail -50 /var/log/httpd/error_log
   ```

2. **Enable PHP error display (for debugging only)**
   ```php
   // Add to top of index.php temporarily
   ini_set('display_errors', 1);
   error_reporting(E_ALL);
   ```

3. **Check file permissions**
   ```bash
   sudo chown -R apache:apache /var/www/html
   sudo chmod -R 755 /var/www/html
   ```

4. **Check PHP syntax**
   ```bash
   php -l /var/www/html/index.php
   ```

### ❌ CSS Not Loading

**Solutions:**

1. **Check file path**
   ```html
   <link rel="stylesheet" href="styles.css">
   ```

2. **Verify file exists**
   ```bash
   ls -la /var/www/html/styles.css
   ```

3. **Check permissions**
   ```bash
   sudo chmod 644 /var/www/html/styles.css
   ```

### ❌ Form Submission Not Working

**Solutions:**

1. **Check form method and action**
   ```php
   if ($_SERVER['REQUEST_METHOD'] === 'POST') {
       // Handle form
   }
   ```

2. **Verify CSRF protection isn't blocking**

3. **Check database connection**
   ```bash
   sudo tail -f /var/log/httpd/error_log
   ```

---

## Performance Issues

### ❌ Slow Page Load

**Solutions:**

1. **Check server resources**
   ```bash
   top
   free -m
   df -h
   ```

2. **Optimize database queries**
   ```sql
   EXPLAIN SELECT * FROM menu_items;
   ```

3. **Enable Apache caching**
   ```bash
   sudo nano /etc/httpd/conf/httpd.conf
   # Add caching headers
   ```

4. **Consider upgrading instance type**

### ❌ Database Slow

**Solutions:**

1. **Check slow query log**
   ```sql
   SET GLOBAL slow_query_log = 'ON';
   SET GLOBAL long_query_time = 2;
   ```

2. **Add indexes**
   ```sql
   CREATE INDEX idx_category ON menu_items(category);
   ```

3. **Optimize tables**
   ```sql
   OPTIMIZE TABLE menu_items;
   ```

---

## Quick Diagnostic Commands

```bash
# System status
systemctl status httpd mariadb

# View logs
sudo tail -f /var/log/httpd/error_log
sudo tail -f /var/log/mariadb/mariadb.log

# Network status
curl -I http://localhost
netstat -tlnp

# Disk and memory
df -h
free -m

# Process status
ps aux | grep -E 'httpd|mysql'
```

---

## Getting Help

If issues persist:

1. Check AWS documentation: [AWS VPC User Guide](https://docs.aws.amazon.com/vpc/)
2. Review Apache logs: `/var/log/httpd/`
3. Review MariaDB logs: `/var/log/mariadb/`
4. Open an issue on GitHub repository

---

*For detailed deployment steps, see [DEPLOYMENT-GUIDE.md](DEPLOYMENT-GUIDE.md)*
