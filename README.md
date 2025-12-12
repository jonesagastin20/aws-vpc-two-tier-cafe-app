# ☁️ AWS VPC Two-Tier Web Application Architecture

[![AWS](https://img.shields.io/badge/AWS-Cloud-orange?logo=amazon-aws)](https://aws.amazon.com/)
[![PHP](https://img.shields.io/badge/PHP-8.2-777BB4?logo=php)](https://www.php.net/)
[![MySQL](https://img.shields.io/badge/MySQL-Database-4479A1?logo=mysql)](https://www.mysql.com/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

> A production-ready AWS VPC architecture implementing a two-tier cafe management web application with public/private subnets, NAT Gateway, and complete LAMP stack deployment.

![Architecture Overview](docs/architecture-diagram.png)

---

## 📋 Table of Contents

- [Overview](#overview)
- [Architecture](#architecture)
- [Features](#features)
- [Technologies Used](#technologies-used)
- [Prerequisites](#prerequisites)
- [Deployment Guide](#deployment-guide)
- [Application Features](#application-features)
- [Screenshots](#screenshots)
- [Project Learnings](#project-learnings)
- [Future Enhancements](#future-enhancements)
- [Contributing](#contributing)
- [License](#license)
- [Contact](#contact)

---

## 🎯 Overview

This project demonstrates the implementation of a **secure, scalable two-tier web application** on AWS, featuring:
- Custom VPC with isolated public and private subnets
- Internet Gateway and NAT Gateway for secure internet connectivity
- EC2 instance hosting a PHP-based cafe management system
- MySQL database for persistent data storage
- Proper security group configurations following AWS best practices

**Use Case:** A cafe owner can manage their menu items (add, view, delete) with real-time price updates stored in a MySQL database.

---

## 🏗️ Architecture

### Network Architecture Diagram

![VPC Architecture](docs/architecture-diagram.png)

### Architecture Components

| Component | Configuration | Purpose |
|-----------|--------------|---------|
| **VPC** | `10.0.0.0/16` | Isolated network environment |
| **Public Subnet** | `10.0.1.0/24` | Hosts web server (EC2) |
| **Private Subnet** | `10.0.2.0/24` | Reserved for database tier (scalability) |
| **Internet Gateway** | Attached to VPC | Enables internet access for public subnet |
| **NAT Gateway** | In public subnet | Allows private subnet outbound internet access |
| **Elastic IP** | Static IP | Permanent public IP for EC2 instance |
| **Security Groups** | Port 22, 80, 443, 3306 | Firewall rules for controlled access |

### Traffic Flow

```
Internet → IGW → Public Subnet → EC2 (Web Server + MySQL)
                      ↓
         Route Table (Public) → 0.0.0.0/0 via IGW
                      ↓
         Private Subnet → NAT Gateway → IGW (for updates only)
```

---

## ✨ Features

### Infrastructure Features
- ✅ **Custom VPC** with CIDR block planning
- ✅ **Multi-subnet architecture** (public + private)
- ✅ **Internet Gateway** for public internet access
- ✅ **NAT Gateway** for secure private subnet internet access
- ✅ **Custom Route Tables** with proper associations
- ✅ **Security Groups** with least privilege access
- ✅ **Elastic IP** for production-grade static addressing

### Application Features
- ✅ **CRUD Operations** (Create, Read, Delete menu items)
- ✅ **MySQL Database** with normalized schema
- ✅ **Responsive UI** with inline CSS
- ✅ **Input Validation** and SQL injection protection
- ✅ **Real-time Price Formatting** (Indian Rupee)
- ✅ **Category-based Organization** (Beverages, Food, Desserts)

---

## 🛠️ Technologies Used

### Cloud Infrastructure
- **AWS VPC** - Virtual Private Cloud
- **AWS EC2** - Elastic Compute Cloud (t2.micro)
- **Amazon Linux 2023** - Operating System
- **Elastic IP** - Static IP addressing

### Application Stack (LAMP)
- **Linux** - Amazon Linux 2023
- **Apache** - HTTP Server 2.4
- **MySQL** - MariaDB 10.5
- **PHP** - 8.2 with MySQLi extension

### Networking
- **Internet Gateway** - Public internet connectivity
- **NAT Gateway** - Private subnet internet access
- **Route Tables** - Traffic routing
- **Security Groups** - Stateful firewall

---

## 📦 Prerequisites

Before deploying this project, ensure you have:

- [ ] AWS Account with appropriate permissions
- [ ] AWS CLI configured (optional but recommended)
- [ ] SSH key pair for EC2 access
- [ ] Basic understanding of VPC networking
- [ ] Terminal/SSH client (PuTTY for Windows, Terminal for Mac/Linux)

---

## 🚀 Deployment Guide

### Phase 1: VPC Infrastructure Setup

#### Step 1: Create VPC

```
VPC CIDR: 10.0.0.0/16
Name: CafeApp-VPC
DNS Hostnames: Enabled
DNS Resolution: Enabled
```

![VPC Creation](Images/01-vpc-creation.png)

#### Step 2: Create Subnets

**Public Subnet:**
```
Name: Public-Subnet
CIDR: 10.0.1.0/24
Availability Zone: us-east-1a
```

**Private Subnet:**
```
Name: Private-Subnet
CIDR: 10.0.2.0/24
Availability Zone: us-east-1b
```

![Subnet Configuration](Images/02-subnet-configuration.png)

#### Step 3: Attach Internet Gateway

```
Name: CafeApp-IGW
Attach to: CafeApp-VPC
```

![Internet Gateway](Images/03-internet-gateway.png)

#### Step 4: Create NAT Gateway

```
Name: CafeApp-NAT
Subnet: Public-Subnet
Elastic IP: Allocate new
```

![NAT Gateway](Images/04-nat-gateway.png)

#### Step 5: Configure Route Tables

**Public Route Table:**
```
Name: Public-RT
Routes:
- Destination: 10.0.0.0/16 → Target: local
- Destination: 0.0.0.0/0 → Target: CafeApp-IGW
Subnet Association: Public-Subnet
```

**Private Route Table:**
```
Name: Private-RT
Routes:
- Destination: 10.0.0.0/16 → Target: local
- Destination: 0.0.0.0/0 → Target: CafeApp-NAT
Subnet Association: Private-Subnet
```

![Route Tables](Images/05-route-tables.png)

---

### Phase 2: Security Configuration

#### Step 6: Create Security Group

```
Name: WebServer-SG
VPC: CafeApp-VPC

Inbound Rules:
- SSH (22) from YOUR_IP/32
- HTTP (80) from 0.0.0.0/0
- HTTPS (443) from 0.0.0.0/0
- MySQL (3306) from 10.0.1.0/24

Outbound Rules:
- All traffic to 0.0.0.0/0
```

![EC2 Instance](Images/06-ec2-instance.png)

---

### Phase 3: EC2 Instance Deployment

#### Step 7: Launch EC2 Instance

```
AMI: Amazon Linux 2023
Instance Type: t2.micro
VPC: CafeApp-VPC
Subnet: Public-Subnet
Auto-assign Public IP: Enable
Security Group: WebServer-SG
Storage: 8 GB gp3
```

![EC2 Launch](Images/07-ec2-launch.png)

---

### Phase 4: Application Installation

#### Step 8: Connect via SSH

```bash
chmod 400 your-key.pem
ssh -i your-key.pem ec2-user@YOUR_ELASTIC_IP
```

![SSH Connection](Images/08-ssh-connection.png)

#### Step 9: Install LAMP Stack

Run the automated installation script:

```bash
# Download and execute the setup script
curl -O https://raw.githubusercontent.com/YOUR_USERNAME/aws-vpc-cafe-management-system/main/scripts/lamp-setup.sh
chmod +x lamp-setup.sh
sudo ./lamp-setup.sh
```

Or manual installation:
```bash
sudo yum update -y
sudo yum install httpd php php-mysqlnd mariadb105-server -y
sudo systemctl start httpd mariadb
sudo systemctl enable httpd mariadb
```

#### Step 10: Initialize Database

```bash
sudo mysql -u root -p < scripts/schema.sql
```

![Database Setup](Images/09-database-setup.png)

![Database Connection](Images/10-database-connection.png)

#### Step 11: Deploy Application

```bash
cd /var/www/html
sudo wget https://raw.githubusercontent.com/YOUR_USERNAME/aws-vpc-cafe-management-system/main/application/index.php
sudo wget https://raw.githubusercontent.com/YOUR_USERNAME/aws-vpc-cafe-management-system/main/application/db_config.example.php -O db_config.php

# Update db_config.php with your credentials
sudo nano db_config.php

sudo chown -R apache:apache /var/www/html
sudo chmod -R 755 /var/www/html
sudo systemctl restart httpd
```

#### Step 12: Access Application

Visit: `http://YOUR_ELASTIC_IP/`

![Cafe Management PHP](Images/11-Cafe_management-PHP.png)

---

## 🖥️ Application Features

### Cafe Management System Interface

![Final Demo](Images/13-final-demo.png)

**Functionality:**
1. **Add Menu Items** - Enter item name, price, and category
2. **View Menu** - Real-time display of all items with formatting
3. **Delete Items** - Remove items with confirmation prompt
4. **Price Display** - Formatted in Indian Rupee (₹)
5. **Timestamp Tracking** - Automatic creation timestamp

---

## 📸 Screenshots

### Infrastructure Setup Process

| Step | Screenshot | Description |
|------|------------|-------------|
| 1 | ![VPC](Images/01-vpc-creation.png) | VPC creation with CIDR block |
| 2 | ![Subnets](Images/02-subnet-configuration.png) | Public and private subnet configuration |
| 3 | ![IGW](Images/03-internet-gateway.png) | Internet Gateway attachment |
| 4 | ![NAT](Images/04-nat-gateway.png) | NAT Gateway with Elastic IP |
| 5 | ![Routes](Images/05-route-tables.png) | Route table configuration |
| 6 | ![EC2](Images/06-ec2-instance.png) | EC2 instance configuration |

### Application Deployment

| Step | Screenshot | Description |
|------|------------|-------------|
| 7 | ![EC2 Launch](Images/07-ec2-launch.png) | EC2 instance launch |
| 8 | ![SSH](Images/08-ssh-connection.png) | SSH connection established |
| 9 | ![DB Setup](Images/09-database-setup.png) | Database initialization |
| 10 | ![DB Connect](Images/10-database-connection.png) | Database connection |
| 11 | ![App](Images/11-Cafe_management-PHP.png) | Application deployment |
| 12 | ![Demo](Images/13-final-demo.png) | Final working demo |

---

## 📚 Project Learnings

### Technical Skills Gained

#### AWS Networking
- ✅ **VPC Design** - CIDR block planning and subnet calculation
- ✅ **Routing** - Understanding route table priorities and associations
- ✅ **Internet Connectivity** - IGW vs NAT Gateway use cases
- ✅ **Network Security** - Security group vs NACL differences
- ✅ **High Availability** - Multi-AZ subnet distribution

#### Cloud Infrastructure
- ✅ **EC2 Management** - Instance types, AMI selection, user data
- ✅ **Elastic IP** - Static IP addressing and association
- ✅ **Cost Optimization** - Free tier usage and resource management
- ✅ **SSH Access** - Key pair management and secure connections

#### Application Development
- ✅ **LAMP Stack** - Apache configuration, PHP deployment
- ✅ **Database Design** - MySQL schema design and normalization
- ✅ **Security** - SQL injection prevention, input validation
- ✅ **Web Development** - PHP CRUD operations, responsive design

### DevOps Practices
- ✅ **Infrastructure Documentation** - Clear architecture diagrams
- ✅ **Automation Scripts** - Deployment automation with bash
- ✅ **Version Control** - GitHub repository management
- ✅ **Security Best Practices** - Least privilege access, port restrictions

---

## 🚀 Future Enhancements

### Three-Tier Architecture Migration

**Planned Improvements:**
1. **Separate Application Tier**
   - Move PHP backend to private subnet EC2 instances
   - Implement Application Load Balancer
   - Auto-scaling group for high availability

2. **Database Tier**
   - Migrate to Amazon RDS MySQL (Multi-AZ)
   - Implement automated backups
   - Read replicas for performance

3. **Frontend Optimization**
   - Serve static assets from S3 + CloudFront CDN
   - Implement React/Vue.js frontend
   - SSL/TLS with ACM certificates

4. **Additional Features**
   - User authentication and authorization
   - Image upload for menu items (S3 integration)
   - Order management system
   - Sales analytics dashboard
   - API development (RESTful endpoints)

5. **DevOps Integration**
   - Terraform/CloudFormation for IaC
   - CI/CD pipeline with GitHub Actions
   - Container orchestration with ECS/EKS
   - Monitoring with CloudWatch and Grafana

---

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 👤 Contact

**Your Name**
- GitHub: https://github.com/jonesagastin20/
- LinkedIn: https://www.linkedin.com/in/jones-agastin-589816255/
- Email: jonesagastinofficial2001@gmail.com
- Portfolio: https://astra-dev-seven.vercel.app/

---

## 🙏 Acknowledgments

- AWS Documentation for comprehensive guides
- Community tutorials and best practices
- Open-source contributors

---

## 📊 Project Stats

![GitHub stars](https://img.shields.io/github/stars/jonesagastin20/aws-vpc-cafe-management-system?style=social)
![GitHub forks](https://img.shields.io/github/forks/jonesagastin20/aws-vpc-cafe-management-system?style=social)
![GitHub issues](https://img.shields.io/github/issues/jonesagastin20/aws-vpc-cafe-management-system)
![GitHub pull requests](https://img.shields.io/github/issues-pr/jonesagastin20/aws-vpc-cafe-management-system)

---

**⭐ If you found this project helpful, please consider giving it a star!**

---

*Last Updated: December 12, 2025*
