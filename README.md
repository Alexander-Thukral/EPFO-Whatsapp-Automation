# EPFO WhatsApp Automation System

A self-hosted WhatsApp automation system for EPFO helpdesk with automated responses, human agent handoff, and multilingual support (English, Hindi, Telugu).

---

## Features

- **Automated Responses**: Menu-driven bot for Member, Pensioner, and Employer queries
- **Multilingual Support**: English, Hindi, and Telugu
- **Human Handoff**: Seamless transfer to Chatwoot for complex queries
- **Self-Hosted**: Runs entirely free on Oracle Cloud
- **Containerized**: Easy deployment with Docker Compose

---

## System Architecture

```
WhatsApp (your number)
    │
    ▼
Evolution API (WhatsApp connector)
    │
    ▼
n8n (Bot logic & workflow automation)
    │
    ├──► Auto-reply for simple queries
    │
    └──► Chatwoot (Human agent dashboard)
```

---

## Prerequisites

1. **Oracle Cloud Free Tier Account**
   - Sign up at https://www.oracle.com/cloud/free/
   - Create a VM with Ubuntu 20.04/22.04
   - Minimum: 2 CPU cores, 8GB RAM (Free Tier provides 24GB RAM)

2. **WhatsApp Number**
   - A phone number with active WhatsApp account
   - Will be used to scan QR code

3. **Basic Linux Knowledge**
   - SSH access to server
   - Basic command line operations

---

## Quick Start (5 Steps)

### Step 1: Set Up Oracle Cloud VM

1. Create a VM instance on Oracle Cloud
2. Choose Ubuntu 20.04 or 22.04
3. Configure Security List to allow ports: 22, 80, 443, 3000, 5678, 8080
4. SSH into your VM:
   ```bash
   ssh ubuntu@YOUR_SERVER_IP
   ```

### Step 2: Run Setup Script

```bash
# Download and run setup script
sudo bash setup.sh
```

This will:
- Update system packages
- Install Docker and Docker Compose
- Configure firewall
- Create project directories

### Step 3: Configure Environment

```bash
# Navigate to project directory
cd /opt/epfo-whatsapp

# Copy environment template
cp .env.example .env

# Edit environment variables
nano .env
```

**Required Changes in .env:**
- Replace `your-oracle-cloud-ip-here` with your actual server IP
- Change all passwords (use strong random values)
- Generate encryption keys (use: `openssl rand -hex 32`)

### Step 4: Start Services

```bash
# Start all services
docker-compose up -d

# View logs
docker-compose logs -f

# Check service status
docker-compose ps
```

Wait 2-3 minutes for all services to start.

### Step 5: Configure Services

#### A. Connect WhatsApp (Evolution API)

1. Open browser: `http://YOUR_SERVER_IP:8080/manager`
2. Create new instance:
   - Instance name: `epfo-whatsapp`
   - API Key: (use the one from .env)
3. Scan QR code with WhatsApp
4. Wait for "Connected" status

#### B. Set Up n8n Workflow

1. Open browser: `http://YOUR_SERVER_IP:5678`
2. Login with credentials from .env
3. Import workflow:
   - Settings → Import from File
   - Select: `n8n/workflows/epfo-bot.json`
4. Activate workflow (toggle switch)

#### C. Configure Chatwoot

1. Open browser: `http://YOUR_SERVER_IP:3000`
2. Complete initial setup:
   - Create admin account
   - Set organization name: "EPFO Helpdesk"
3. Create WhatsApp Inbox:
   - Settings → Inboxes → Add Inbox
   - Select "API" type
   - Name: "EPFO WhatsApp"
   - **Save the Inbox ID and API Access Token**
4. Add the token to .env:
   ```bash
   nano /opt/epfo-whatsapp/.env
   # Add: CHATWOOT_API_TOKEN=your-token-here
   # Add: CHATWOOT_INBOX_ID=1
   ```
5. Restart n8n:
   ```bash
   docker-compose restart n8n
   ```

---

## Testing

Send a message to your WhatsApp number from another phone:

1. **First Message**: Should receive language selection menu
2. **Select Language**: Reply "1" for English
3. **Main Menu**: Should receive category selection
4. **Test Member Menu**: Reply "1" → Should receive Member submenu
5. **Test PF Balance**: Reply "1" → Should receive PF balance info
6. **Test Agent Handoff**: Reply "agent" → Should connect to Chatwoot

### Testing Checklist

- [ ] Language selection works (EN/HI/TE)
- [ ] Main menu displays correctly
- [ ] Member menu and auto-responses work
- [ ] Pensioner menu and auto-responses work
- [ ] Employer menu and auto-responses work
- [ ] "agent" keyword triggers handoff
- [ ] Chatwoot receives conversation
- [ ] Messages in Chatwoot reach WhatsApp

---

## Service URLs

| Service | URL | Purpose |
|---------|-----|---------|
| Evolution API | http://YOUR_SERVER_IP:8080 | WhatsApp API |
| Evolution Manager | http://YOUR_SERVER_IP:8080/manager | QR Code & Settings |
| n8n | http://YOUR_SERVER_IP:5678 | Workflow Editor |
| Chatwoot | http://YOUR_SERVER_IP:3000 | Agent Dashboard |

---

## Bot Features

### Language Support
- **English** (en)
- **Hindi** (hi) - हिंदी
- **Telugu** (te) - తెలుగు

Users can change language anytime by typing: `language`, `भाषा`, or `భాష`

### Menus

#### Main Menu
1. Member
2. Pensioner
3. Employer
4. Talk to Agent

#### Member Services
1. Check PF Balance
2. UAN Status
3. Claim Status
4. KYC Update
5. Transfer PF

#### Pensioner Services
1. Pension Status
2. Life Certificate (Jeevan Pramaan)
3. PPO Number Query
4. Pension Slip
5. Bank Change Request

#### Employer Services
1. ECR Filing
2. Establishment Registration
3. UAN Allotment
4. KYC Approval
5. Compliance Status

### Human Handoff Triggers
- User selects option "4" from main menu
- User types: `agent`, `help`, `human`, `talk`
- User types in Hindi: `एजेंट`, `सहायता`
- User types in Telugu: `ఏజెంట్`, `సహాయం`

---

## Maintenance

### View Logs
```bash
# All services
docker-compose logs -f

# Specific service
docker-compose logs -f n8n
docker-compose logs -f evolution
docker-compose logs -f chatwoot-rails
```

### Restart Services
```bash
# All services
docker-compose restart

# Specific service
docker-compose restart n8n
```

### Stop All Services
```bash
docker-compose down
```

### Update Services
```bash
docker-compose pull
docker-compose up -d
```

### Backup Data
```bash
# Backup all volumes
docker run --rm -v epfo-whatsapp_postgres_data:/data -v $(pwd):/backup ubuntu tar czf /backup/postgres-backup.tar.gz -C /data .
docker run --rm -v epfo-whatsapp_n8n_data:/data -v $(pwd):/backup ubuntu tar czf /backup/n8n-backup.tar.gz -C /data .
docker run --rm -v epfo-whatsapp_chatwoot_data:/data -v $(pwd):/backup ubuntu tar czf /backup/chatwoot-backup.tar.gz -C /data .
```

---

## Troubleshooting

### WhatsApp Not Connecting

**Problem**: QR code not appearing or connection fails

**Solution**:
```bash
# Check Evolution API logs
docker-compose logs evolution

# Restart Evolution API
docker-compose restart evolution

# Re-scan QR code at http://YOUR_SERVER_IP:8080/manager
```

### Bot Not Responding

**Problem**: Bot doesn't reply to messages

**Solutions**:
1. Check if n8n workflow is active:
   - Open n8n → Workflows → EPFO WhatsApp Bot
   - Toggle should be ON (blue)

2. Check webhook configuration:
   ```bash
   # View n8n logs
   docker-compose logs n8n
   ```

3. Verify Evolution API webhook URL:
   - Should be: `http://n8n:5678/webhook/whatsapp`

### Chatwoot Not Receiving Messages

**Problem**: Handoff doesn't work

**Solutions**:
1. Verify Chatwoot API token in .env
2. Check Chatwoot inbox ID is correct
3. Restart n8n: `docker-compose restart n8n`

### Services Not Starting

**Problem**: Docker containers keep restarting

**Solutions**:
```bash
# Check which service is failing
docker-compose ps

# View logs of failing service
docker-compose logs [service-name]

# Common fixes:
# 1. Ensure all passwords in .env are set
# 2. Check if ports are already in use
# 3. Verify database is healthy: docker-compose logs postgres
```

### Out of Memory

**Problem**: Services crash due to low memory

**Solution**:
```bash
# Check memory usage
free -h

# Restart services one by one
docker-compose restart postgres
sleep 10
docker-compose restart redis
sleep 10
docker-compose restart evolution
docker-compose restart n8n
docker-compose restart chatwoot-rails
docker-compose restart chatwoot-sidekiq
```

---

## Security Best Practices

1. **Change All Default Passwords**
   - Never use placeholder passwords in production
   - Use strong random passwords (minimum 16 characters)

2. **Firewall Configuration**
   - Only open required ports (22, 80, 443, 3000, 5678, 8080)
   - Restrict SSH access to specific IPs if possible

3. **Regular Updates**
   ```bash
   # Update system
   sudo apt update && sudo apt upgrade -y

   # Update Docker images
   docker-compose pull
   docker-compose up -d
   ```

4. **Enable HTTPS** (After getting a domain)
   ```bash
   # Install Nginx and Certbot
   sudo apt install nginx certbot python3-certbot-nginx -y

   # Configure reverse proxy
   # Add SSL certificate with Let's Encrypt
   sudo certbot --nginx
   ```

5. **Backup Regularly**
   - Schedule daily backups of PostgreSQL database
   - Store backups off-server

---

## Advanced Configuration

### Add More Canned Responses

Edit `n8n/workflows/epfo-bot.json` to add more auto-responses for common queries.

### Customize Messages

All bot messages are in the workflow file. Search for the message you want to change and update it in all three languages (en, hi, te).

### Working Hours Configuration

To add working hours check:
1. Edit workflow in n8n
2. Add a "Schedule" node before message routing
3. Configure business hours (Mon-Sat, 9:30 AM - 5:30 PM IST)
4. Send "out of office" message outside hours

### Add More Languages

1. Add language option in language selection menu
2. Create message templates for new language
3. Update all menu handlers with new language code

---

## Resource Usage

| Service | RAM Usage | CPU Usage |
|---------|-----------|-----------|
| PostgreSQL | ~500MB | Low |
| Redis | ~100MB | Low |
| Evolution API | ~500MB | Medium |
| n8n | ~300MB | Low |
| Chatwoot Rails | ~2GB | Medium |
| Chatwoot Sidekiq | ~500MB | Low |
| **Total** | **~4GB** | **2 cores** |

Oracle Cloud Free Tier provides 24GB RAM, so you have plenty of headroom.

---

## Support

### Official Documentation
- Evolution API: https://doc.evolution-api.com/
- n8n: https://docs.n8n.io/
- Chatwoot: https://www.chatwoot.com/docs/

### Common Issues
- Check `claude.md` for implementation notes
- Review docker-compose logs
- Verify .env configuration

---

## License

This project is provided as-is for EPFO helpdesk automation. Modify as needed for your organization.

---

## Changelog

### Version 1.0 (Initial Release)
- Trilingual support (EN/HI/TE)
- Member, Pensioner, Employer menus
- Human handoff to Chatwoot
- Oracle Cloud deployment ready
- Docker Compose setup

---

## Credits

Built with:
- **Evolution API** - WhatsApp Web API
- **n8n** - Workflow automation
- **Chatwoot** - Customer support platform
- **PostgreSQL** - Database
- **Redis** - Caching
- **Docker** - Containerization
