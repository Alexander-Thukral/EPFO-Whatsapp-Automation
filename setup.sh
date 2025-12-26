#!/bin/bash

# ============================================
# EPFO WhatsApp Automation - Server Setup Script
# ============================================
# Purpose: Prepare Oracle Cloud VM for deployment
# OS: Ubuntu 20.04/22.04 or Oracle Linux 8+
# ============================================

set -e  # Exit on error

echo "=========================================="
echo "EPFO WhatsApp Automation - Server Setup"
echo "=========================================="
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo "⚠️  Please run as root (use: sudo bash setup.sh)"
    exit 1
fi

# ============================================
# 1. SYSTEM UPDATE
# ============================================
echo "📦 Step 1: Updating system packages..."
if command -v apt-get &> /dev/null; then
    # Ubuntu/Debian
    apt-get update -y
    apt-get upgrade -y
    apt-get install -y curl wget git nano
elif command -v yum &> /dev/null; then
    # Oracle Linux/RHEL/CentOS
    yum update -y
    yum install -y curl wget git nano
fi
echo "✅ System updated"
echo ""

# ============================================
# 2. INSTALL DOCKER
# ============================================
echo "🐳 Step 2: Installing Docker..."
if command -v docker &> /dev/null; then
    echo "⚠️  Docker already installed, skipping..."
else
    # Install Docker using official script
    curl -fsSL https://get.docker.com -o get-docker.sh
    sh get-docker.sh
    rm get-docker.sh

    # Start and enable Docker
    systemctl start docker
    systemctl enable docker

    echo "✅ Docker installed successfully"
fi
echo ""

# ============================================
# 3. INSTALL DOCKER COMPOSE
# ============================================
echo "📦 Step 3: Installing Docker Compose..."
if command -v docker-compose &> /dev/null; then
    echo "⚠️  Docker Compose already installed, skipping..."
else
    # Install Docker Compose v2 (plugin)
    mkdir -p /usr/local/lib/docker/cli-plugins
    curl -SL https://github.com/docker/compose/releases/latest/download/docker-compose-linux-x86_64 -o /usr/local/lib/docker/cli-plugins/docker-compose
    chmod +x /usr/local/lib/docker/cli-plugins/docker-compose

    # Create symlink for docker-compose command
    ln -sf /usr/local/lib/docker/cli-plugins/docker-compose /usr/local/bin/docker-compose

    echo "✅ Docker Compose installed successfully"
fi
echo ""

# ============================================
# 4. CONFIGURE FIREWALL
# ============================================
echo "🔥 Step 4: Configuring firewall..."

# Check which firewall is in use
if command -v ufw &> /dev/null; then
    # Ubuntu - UFW
    echo "Detected UFW firewall"
    ufw allow 22/tcp    # SSH
    ufw allow 80/tcp    # HTTP
    ufw allow 443/tcp   # HTTPS
    ufw allow 3000/tcp  # Chatwoot
    ufw allow 5678/tcp  # n8n
    ufw allow 8080/tcp  # Evolution API

    # Enable UFW if not already enabled
    echo "y" | ufw enable

elif command -v firewall-cmd &> /dev/null; then
    # Oracle Linux/RHEL - firewalld
    echo "Detected firewalld"
    firewall-cmd --permanent --add-port=22/tcp
    firewall-cmd --permanent --add-port=80/tcp
    firewall-cmd --permanent --add-port=443/tcp
    firewall-cmd --permanent --add-port=3000/tcp
    firewall-cmd --permanent --add-port=5678/tcp
    firewall-cmd --permanent --add-port=8080/tcp
    firewall-cmd --reload

else
    # No firewall detected (Oracle Cloud uses iptables)
    echo "No standard firewall detected - using iptables"

    # Allow established connections
    iptables -A INPUT -m state --state ESTABLISHED,RELATED -j ACCEPT

    # Allow specific ports
    iptables -A INPUT -p tcp --dport 22 -j ACCEPT    # SSH
    iptables -A INPUT -p tcp --dport 80 -j ACCEPT    # HTTP
    iptables -A INPUT -p tcp --dport 443 -j ACCEPT   # HTTPS
    iptables -A INPUT -p tcp --dport 3000 -j ACCEPT  # Chatwoot
    iptables -A INPUT -p tcp --dport 5678 -j ACCEPT  # n8n
    iptables -A INPUT -p tcp --dport 8080 -j ACCEPT  # Evolution API

    # Save iptables rules
    if command -v netfilter-persistent &> /dev/null; then
        netfilter-persistent save
    elif [ -f /etc/redhat-release ]; then
        service iptables save
    fi
fi

echo "✅ Firewall configured"
echo ""

# ============================================
# 5. CREATE PROJECT DIRECTORY STRUCTURE
# ============================================
echo "📁 Step 5: Creating project directories..."

PROJECT_DIR="/opt/epfo-whatsapp"

# Create main directory
mkdir -p $PROJECT_DIR

# Create subdirectories
mkdir -p $PROJECT_DIR/n8n/workflows
mkdir -p $PROJECT_DIR/evolution/instances
mkdir -p $PROJECT_DIR/chatwoot
mkdir -p $PROJECT_DIR/postgres/data

# Set permissions
chmod -R 755 $PROJECT_DIR

echo "✅ Directory structure created at $PROJECT_DIR"
echo ""

# ============================================
# 6. DISPLAY PROJECT STRUCTURE
# ============================================
echo "📂 Project structure:"
tree -L 3 $PROJECT_DIR 2>/dev/null || find $PROJECT_DIR -type d -print | sed -e 's|[^/]*/| |g' | head -20
echo ""

# ============================================
# 7. NEXT STEPS
# ============================================
echo "=========================================="
echo "✅ SERVER SETUP COMPLETE!"
echo "=========================================="
echo ""
echo "📋 Next Steps:"
echo ""
echo "1. Copy your project files to $PROJECT_DIR"
echo "   - docker-compose.yml"
echo "   - .env (copy from .env.example and configure)"
echo "   - n8n/workflows/epfo-bot.json"
echo ""
echo "2. Navigate to project directory:"
echo "   cd $PROJECT_DIR"
echo ""
echo "3. Create .env file:"
echo "   cp .env.example .env"
echo "   nano .env  # Edit and replace placeholder values"
echo ""
echo "4. Start all services:"
echo "   docker-compose up -d"
echo ""
echo "5. View logs:"
echo "   docker-compose logs -f"
echo ""
echo "6. Access services:"
echo "   - Evolution API: http://YOUR_SERVER_IP:8080"
echo "   - n8n: http://YOUR_SERVER_IP:5678"
echo "   - Chatwoot: http://YOUR_SERVER_IP:3000"
echo ""
echo "=========================================="
echo "⚠️  IMPORTANT:"
echo "=========================================="
echo ""
echo "1. Don't forget to configure Oracle Cloud Security List/Network Security Groups"
echo "   to allow ingress traffic on ports: 80, 443, 3000, 5678, 8080"
echo ""
echo "2. Update your .env file with your actual server IP address"
echo ""
echo "3. Change all default passwords in .env before deployment!"
echo ""
echo "=========================================="
