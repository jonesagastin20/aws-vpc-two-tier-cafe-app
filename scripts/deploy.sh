#!/bin/bash

# ========================================
# Complete Deployment Script
# AWS VPC Two-Tier Cafe Management System
# ========================================
# This script automates the complete deployment process
# Author: jonesagastin20
# Date: December 2025
# ========================================

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# Configuration
APP_DIR="/var/www/html"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

print_banner() {
    echo -e "${CYAN}"
    echo "  ╔═══════════════════════════════════════════╗"
    echo "  ║     ☕ CAFE MANAGEMENT SYSTEM             ║"
    echo "  ║     AWS VPC Two-Tier Deployment          ║"
    echo "  ╚═══════════════════════════════════════════╝"
    echo -e "${NC}"
}

print_header() {
    echo -e "\n${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}  $1${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"
}

print_success() { echo -e "${GREEN}✓ $1${NC}"; }
print_warning() { echo -e "${YELLOW}⚠ $1${NC}"; }
print_error() { echo -e "${RED}✗ $1${NC}"; }
print_info() { echo -e "${CYAN}ℹ $1${NC}"; }

# Check if running as root
check_root() {
    if [ "$EUID" -ne 0 ]; then
        print_error "This script must be run with sudo"
        echo "Usage: sudo ./deploy.sh"
        exit 1
    fi
}

# Menu function
show_menu() {
    echo ""
    echo "Select deployment option:"
    echo "  1) Full deployment (LAMP + Database + Application)"
    echo "  2) Install LAMP stack only"
    echo "  3) Initialize database only"
    echo "  4) Deploy application only"
    echo "  5) Update existing application"
    echo "  6) Check system status"
    echo "  7) Exit"
    echo ""
    echo -n "Enter choice [1-7]: "
}

# Install LAMP stack
install_lamp() {
    print_header "Installing LAMP Stack"
    
    if [ -f "${SCRIPT_DIR}/lamp-setup.sh" ]; then
        chmod +x "${SCRIPT_DIR}/lamp-setup.sh"
        "${SCRIPT_DIR}/lamp-setup.sh"
    else
        print_error "lamp-setup.sh not found!"
        exit 1
    fi
}

# Initialize database
init_database() {
    print_header "Initializing Database"
    
    if [ -f "${SCRIPT_DIR}/database-init.sh" ]; then
        chmod +x "${SCRIPT_DIR}/database-init.sh"
        "${SCRIPT_DIR}/database-init.sh"
    else
        print_error "database-init.sh not found!"
        exit 1
    fi
}

# Deploy application
deploy_app() {
    print_header "Deploying Application"
    
    # Backup existing files
    if [ "$(ls -A $APP_DIR 2>/dev/null)" ]; then
        print_info "Backing up existing files..."
        BACKUP_DIR="${APP_DIR}_backup_$(date +%Y%m%d_%H%M%S)"
        mkdir -p "$BACKUP_DIR"
        cp -r ${APP_DIR}/* "$BACKUP_DIR/" 2>/dev/null || true
        print_success "Backup created at: $BACKUP_DIR"
    fi
    
    # Copy application files
    print_info "Copying application files..."
    
    cp "${PROJECT_ROOT}/application/index.php" "$APP_DIR/"
    cp "${PROJECT_ROOT}/application/styles.css" "$APP_DIR/"
    
    # Check for db_config.php
    if [ -f "${PROJECT_ROOT}/application/db_config.php" ]; then
        cp "${PROJECT_ROOT}/application/db_config.php" "$APP_DIR/"
    elif [ -f "${PROJECT_ROOT}/application/db_config.example.php" ]; then
        cp "${PROJECT_ROOT}/application/db_config.example.php" "$APP_DIR/db_config.php"
        print_warning "Copied db_config.example.php as db_config.php"
        print_warning "Please update database credentials in $APP_DIR/db_config.php"
    fi
    
    print_success "Application files copied"
    
    # Set permissions
    print_info "Setting permissions..."
    chown -R apache:apache "$APP_DIR"
    chmod -R 755 "$APP_DIR"
    print_success "Permissions set"
    
    # Restart Apache
    print_info "Restarting Apache..."
    systemctl restart httpd
    print_success "Apache restarted"
    
    print_header "Deployment Complete!"
    
    # Get public IP
    PUBLIC_IP=$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4 2>/dev/null || echo "YOUR_IP")
    
    echo ""
    echo -e "${GREEN}Application deployed successfully!${NC}"
    echo ""
    echo "Access your application at:"
    echo -e "  ${CYAN}http://${PUBLIC_IP}/${NC}"
    echo ""
}

# Update application
update_app() {
    print_header "Updating Application"
    
    # Only copy PHP and CSS files (preserve db_config.php)
    cp "${PROJECT_ROOT}/application/index.php" "$APP_DIR/"
    cp "${PROJECT_ROOT}/application/styles.css" "$APP_DIR/"
    
    chown -R apache:apache "$APP_DIR"
    systemctl restart httpd
    
    print_success "Application updated (db_config.php preserved)"
}

# Check system status
check_status() {
    print_header "System Status"
    
    echo "Services:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    
    if systemctl is-active --quiet httpd; then
        print_success "Apache (httpd): Running"
    else
        print_error "Apache (httpd): Not Running"
    fi
    
    if systemctl is-active --quiet mariadb; then
        print_success "MariaDB: Running"
    else
        print_error "MariaDB: Not Running"
    fi
    
    echo ""
    echo "Network:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    
    PUBLIC_IP=$(curl -s http://169.254.169.254/latest/meta-data/public-ipv4 2>/dev/null || echo "N/A")
    PRIVATE_IP=$(curl -s http://169.254.169.254/latest/meta-data/local-ipv4 2>/dev/null || echo "N/A")
    
    echo "Public IP:  ${PUBLIC_IP}"
    echo "Private IP: ${PRIVATE_IP}"
    
    echo ""
    echo "Application:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    
    if [ -f "$APP_DIR/index.php" ]; then
        print_success "index.php: Present"
    else
        print_error "index.php: Missing"
    fi
    
    if [ -f "$APP_DIR/db_config.php" ]; then
        print_success "db_config.php: Present"
    else
        print_warning "db_config.php: Missing"
    fi
    
    if [ -f "$APP_DIR/styles.css" ]; then
        print_success "styles.css: Present"
    else
        print_warning "styles.css: Missing"
    fi
    
    echo ""
    echo "Disk Usage:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    df -h / | tail -1 | awk '{print "Used: "$3" / "$2" ("$5")"}'
    
    echo ""
    echo "Memory:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    free -h | grep Mem | awk '{print "Used: "$3" / "$2}'
}

# Full deployment
full_deploy() {
    print_header "Starting Full Deployment"
    
    install_lamp
    init_database
    deploy_app
    
    print_header "Full Deployment Complete!"
    check_status
}

# Main
main() {
    print_banner
    check_root
    
    # If argument provided, run specific action
    case "$1" in
        --full)
            full_deploy
            exit 0
            ;;
        --lamp)
            install_lamp
            exit 0
            ;;
        --db)
            init_database
            exit 0
            ;;
        --app)
            deploy_app
            exit 0
            ;;
        --status)
            check_status
            exit 0
            ;;
    esac
    
    # Interactive menu
    while true; do
        show_menu
        read choice
        
        case $choice in
            1) full_deploy ;;
            2) install_lamp ;;
            3) init_database ;;
            4) deploy_app ;;
            5) update_app ;;
            6) check_status ;;
            7) 
                echo "Goodbye!"
                exit 0
                ;;
            *)
                print_error "Invalid option. Please try again."
                ;;
        esac
        
        echo ""
        echo -n "Press Enter to continue..."
        read
    done
}

main "$@"
