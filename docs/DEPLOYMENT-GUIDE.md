# 📖 Deployment Guide

## AWS VPC Two-Tier Cafe Management System

This guide provides detailed step-by-step instructions for deploying the complete infrastructure and application.

---

## Table of Contents

1. [Phase 1: VPC Infrastructure](#phase-1-vpc-infrastructure)
2. [Phase 2: Security Configuration](#phase-2-security-configuration)
3. [Phase 3: EC2 Deployment](#phase-3-ec2-deployment)
4. [Phase 4: LAMP Stack Installation](#phase-4-lamp-stack-installation)
5. [Phase 5: Application Deployment](#phase-5-application-deployment)
6. [Verification Steps](#verification-steps)

---

## Phase 1: VPC Infrastructure

### Step 1.1: Create VPC

1. Navigate to **VPC Dashboard** → **Your VPCs** → **Create VPC**
2. Configure:
   - **Name tag**: `CafeApp-VPC`
   - **IPv4 CIDR block**: `10.0.0.0/16`
   - **Tenancy**: Default
3. Click **Create VPC**
4. Enable DNS hostnames:
   - Select VPC → **Actions** → **Edit DNS hostnames** → Enable

### Step 1.2: Create Subnets

#### Public Subnet
1. Navigate to **Subnets** → **Create subnet**
2. Configure:
   - **VPC**: CafeApp-VPC
   - **Subnet name**: `Public-Subnet`
   - **Availability Zone**: us-east-1a
   - **IPv4 CIDR block**: `10.0.1.0/24`
3. Enable auto-assign public IP:
   - Select subnet → **Actions** → **Edit subnet settings** → Enable

#### Private Subnet
1. Create another subnet:
   - **VPC**: CafeApp-VPC
   - **Subnet name**: `Private-Subnet`
   - **Availability Zone**: us-east-1b
   - **IPv4 CIDR block**: `10.0.2.0/24`

### Step 1.3: Create Internet Gateway

1. Navigate to **Internet Gateways** → **Create internet gateway**
2. **Name tag**: `CafeApp-IGW`
3. Click **Create internet gateway**
4. **Actions** → **Attach to VPC** → Select CafeApp-VPC

### Step 1.4: Create NAT Gateway

1. Navigate to **NAT Gateways** → **Create NAT gateway**
2. Configure:
   - **Name**: `CafeApp-NAT`
   - **Subnet**: Public-Subnet
   - **Elastic IP**: Click "Allocate Elastic IP"
3. Click **Create NAT gateway**

### Step 1.5: Configure Route Tables

#### Public Route Table
1. Navigate to **Route Tables** → **Create route table**
2. **Name**: `Public-RT`, **VPC**: CafeApp-VPC
3. Edit routes → Add route:
   - **Destination**: `0.0.0.0/0`
   - **Target**: CafeApp-IGW
4. **Subnet associations** → Associate Public-Subnet

#### Private Route Table
1. Create another route table: `Private-RT`
2. Edit routes → Add route:
   - **Destination**: `0.0.0.0/0`
   - **Target**: CafeApp-NAT
3. **Subnet associations** → Associate Private-Subnet

---

## Phase 2: Security Configuration

### Step 2.1: Create Security Group

1. Navigate to **Security Groups** → **Create security group**
2. Configure:
   - **Name**: `WebServer-SG`
   - **Description**: Security group for web server
   - **VPC**: CafeApp-VPC

3. **Inbound Rules**:

| Type | Port | Source | Description |
|------|------|--------|-------------|
| SSH | 22 | Your IP/32 | SSH access |
| HTTP | 80 | 0.0.0.0/0 | Web traffic |
| HTTPS | 443 | 0.0.0.0/0 | Secure web traffic |
| MySQL/Aurora | 3306 | 10.0.1.0/24 | Database access |

4. **Outbound Rules**: All traffic to 0.0.0.0/0

---

## Phase 3: EC2 Deployment

### Step 3.1: Launch EC2 Instance

1. Navigate to **EC2 Dashboard** → **Launch Instance**
2. Configure:
   - **Name**: `CafeWebServer`
   - **AMI**: Amazon Linux 2023
   - **Instance type**: t2.micro (Free Tier)
   - **Key pair**: Create or select existing
   - **Network settings**:
     - VPC: CafeApp-VPC
     - Subnet: Public-Subnet
     - Auto-assign public IP: Enable
     - Security group: WebServer-SG
   - **Storage**: 8 GB gp3

3. Click **Launch Instance**

### Step 3.2: Allocate Elastic IP (Optional but Recommended)

1. Navigate to **Elastic IPs** → **Allocate Elastic IP address**
2. Click **Allocate**
3. Select the Elastic IP → **Actions** → **Associate Elastic IP address**
4. Select your EC2 instance

---

## Phase 4: LAMP Stack Installation

### Step 4.1: Connect via SSH

```bash
# Linux/Mac
chmod 400 your-key.pem
ssh -i your-key.pem ec2-user@YOUR_PUBLIC_IP

# Windows (PowerShell)
ssh -i your-key.pem ec2-user@YOUR_PUBLIC_IP
```

### Step 4.2: Update System

```bash
sudo yum update -y
```

### Step 4.3: Install Apache

```bash
sudo yum install -y httpd
sudo systemctl start httpd
sudo systemctl enable httpd
sudo systemctl status httpd
```

### Step 4.4: Install PHP

```bash
sudo yum install -y php php-mysqlnd php-mbstring php-xml php-json
php -v
```

### Step 4.5: Install MariaDB

```bash
sudo yum install -y mariadb105-server
sudo systemctl start mariadb
sudo systemctl enable mariadb
sudo systemctl status mariadb
```

### Step 4.6: Secure MariaDB

```bash
sudo mysql_secure_installation
```

Follow prompts:
- Set root password: Yes
- Remove anonymous users: Yes
- Disallow root login remotely: Yes
- Remove test database: Yes
- Reload privilege tables: Yes

---

## Phase 5: Application Deployment

### Step 5.1: Create Database

```bash
sudo mysql -u root -p
```

```sql
CREATE DATABASE cafe_db;
CREATE USER 'cafe_user'@'localhost' IDENTIFIED BY 'YourStrongPassword123!';
GRANT ALL PRIVILEGES ON cafe_db.* TO 'cafe_user'@'localhost';
FLUSH PRIVILEGES;
EXIT;
```

### Step 5.2: Initialize Schema

```bash
sudo mysql -u root -p cafe_db < /path/to/application/schema.sql
```

### Step 5.3: Deploy Application Files

```bash
cd /var/www/html

# Copy application files
sudo cp /path/to/application/index.php .
sudo cp /path/to/application/db_config.php .
sudo cp /path/to/application/styles.css .

# Update database credentials in db_config.php
sudo nano db_config.php
```

### Step 5.4: Set Permissions

```bash
sudo chown -R apache:apache /var/www/html
sudo chmod -R 755 /var/www/html
sudo systemctl restart httpd
```

### Step 5.5: Access Application

Open browser and navigate to:
```
http://YOUR_PUBLIC_IP/
```

---

## Verification Steps

### Infrastructure Verification

```bash
# Check Apache status
sudo systemctl status httpd

# Check MariaDB status
sudo systemctl status mariadb

# Check PHP installation
php -v

# Test database connection
mysql -u cafe_user -p -e "SHOW DATABASES;"
```

### Network Verification

```bash
# Check active ports
sudo netstat -tlnp

# Check firewall (if applicable)
sudo iptables -L

# Test HTTP response
curl -I http://localhost
```

### Application Verification

1. Access `http://YOUR_PUBLIC_IP/` in browser
2. Test adding a menu item
3. Test viewing menu items
4. Test deleting a menu item

---

## Quick Reference Commands

```bash
# Restart services
sudo systemctl restart httpd
sudo systemctl restart mariadb

# View logs
sudo tail -f /var/log/httpd/error_log
sudo tail -f /var/log/httpd/access_log

# Check disk space
df -h

# Monitor resources
htop
```

---

## 📝 Notes

- Replace `YOUR_PUBLIC_IP` with your actual EC2 public IP or Elastic IP
- Replace `your-key.pem` with your actual key pair file
- Update database credentials in `db_config.php` before deployment
- Ensure your security group allows traffic from your IP

---

*For troubleshooting, see [TROUBLESHOOTING.md](TROUBLESHOOTING.md)*
