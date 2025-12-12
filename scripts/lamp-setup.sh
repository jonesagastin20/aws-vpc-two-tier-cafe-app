#!/bin/bash

# ========================================
# LAMP Stack Installation Script
# AWS VPC Two-Tier Cafe Management System
# ========================================
# Supports: Amazon Linux 2 and Amazon Linux 2023
# Author: jonesagastin20
# Date: December 2025
# ========================================

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Functions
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

# Check if running as root or with sudo
check_sudo() {
    if [ "$EUID" -ne 0 ]; then
        print_error "Please run this script with sudo"
        echo "Usage: sudo ./lamp-setup.sh"
        exit 1
    fi
}

# Detect Amazon Linux version
detect_os() {
    if grep -q "Amazon Linux release 2023" /etc/system-release 2>/dev/null; then
        OS_VERSION="AL2023"
        PKG_MANAGER="dnf"
    elif grep -q "Amazon Linux release 2" /etc/system-release 2>/dev/null; then
        OS_VERSION="AL2"
        PKG_MANAGER="yum"
    else
        print_warning "Unknown OS. Attempting with yum..."
        OS_VERSION="Unknown"
        PKG_MANAGER="yum"
    fi
    
    print_success "Detected: $OS_VERSION (using $PKG_MANAGER)"
}

# Main installation
main() {
    print_header "LAMP Stack Installation Starting..."
    
    check_sudo
    detect_os
    
    # Step 1: Update system
    print_header "Step 1: Updating System Packages"
    $PKG_MANAGER update -y
    print_success "System updated"
    
    # Step 2: Install Apache
    print_header "Step 2: Installing Apache HTTP Server"
    $PKG_MANAGER install -y httpd
    systemctl start httpd
    systemctl enable httpd
    print_success "Apache installed and started"
    
    # Step 3: Install PHP
    print_header "Step 3: Installing PHP"
    if [ "$OS_VERSION" == "AL2023" ]; then
        $PKG_MANAGER install -y php-fpm php-mysqli php-json php php-devel php-mysqlnd php-mbstring php-xml
        systemctl start php-fpm
        systemctl enable php-fpm
    else
        $PKG_MANAGER install -y php php-mysqlnd php-mbstring php-xml php-json
    fi
    print_success "PHP installed"
    
    # Step 4: Install MariaDB
    print_header "Step 4: Installing MariaDB"
    if [ "$OS_VERSION" == "AL2023" ]; then
        $PKG_MANAGER install -y mariadb105-server
    else
        $PKG_MANAGER install -y mariadb-server || $PKG_MANAGER install -y mariadb105-server
    fi
    systemctl start mariadb
    systemctl enable mariadb
    print_success "MariaDB installed and started"
    
    # Step 5: Set permissions
    print_header "Step 5: Setting Permissions"
    chown -R apache:apache /var/www/html
    chmod -R 755 /var/www/html
    print_success "Permissions set"
    
    # Step 6: Restart Apache
    print_header "Step 6: Restarting Apache"
    systemctl restart httpd
    print_success "Apache restarted"
    
    # Step 7: Create test PHP file
    print_header "Step 7: Creating Test File"
    echo "<?php phpinfo(); ?>" > /var/www/html/info.php
    chown apache:apache /var/www/html/info.php
    print_success "Test file created at /var/www/html/info.php"
    
    # Print summary
    print_header "Installation Complete!"
    
    echo -e "${GREEN}Services Status:${NC}"
    echo "----------------------------------------"
    systemctl is-active httpd && print_success "Apache: Running" || print_error "Apache: Not Running"
    systemctl is-active mariadb && print_success "MariaDB: Running" || print_error "MariaDB: Not Running"
    
    echo ""
    echo -e "${GREEN}Versions Installed:${NC}"
    echo "----------------------------------------"
    echo "Apache: $(httpd -v | head -1)"
    echo "PHP: $(php -v | head -1)"
    echo "MariaDB: $(mysql --version)"
    
    echo ""
    echo -e "${YELLOW}Next Steps:${NC}"
    echo "----------------------------------------"
    echo "1. Secure MariaDB installation:"
    echo "   sudo mysql_secure_installation"
    echo ""
    echo "2. Test PHP installation:"
    echo "   Visit: http://YOUR_IP/info.php"
    echo ""
    echo "3. Remove test file after verification:"
    echo "   sudo rm /var/www/html/info.php"
    echo ""
    echo "4. Deploy your application:"
    echo "   sudo cp application/* /var/www/html/"
    echo ""
    echo "5. Initialize database:"
    echo "   sudo mysql -u root -p < application/schema.sql"
    echo ""
}

# Run main function
main "$@"
