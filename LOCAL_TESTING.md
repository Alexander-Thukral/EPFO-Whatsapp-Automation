# Local Testing Guide (Windows)

Test the EPFO WhatsApp automation system on your local Windows machine before deploying to Oracle Cloud.

---

## Prerequisites

1. **Docker Desktop for Windows**
   - Download: https://www.docker.com/products/docker-desktop/
   - Requires Windows 10/11 Pro, Enterprise, or Education
   - Enable WSL 2 backend during installation

2. **WhatsApp Number**
   - For QR code scanning (can use your personal number for testing)

---

## Quick Local Setup (4 Steps)

### Step 1: Install Docker Desktop

1. Download and install Docker Desktop
2. Start Docker Desktop
3. Verify installation:
   ```powershell
   docker --version
   docker-compose --version
   ```

### Step 2: Configure for Local Testing

Create a `.env` file from the example:

```powershell
cd E:\EPFO_whataspp_automation
copy .env.example .env
notepad .env
```

**Update these values for LOCAL testing:**

```env
# Use localhost instead of server IP
SERVER_IP=localhost

# Database
POSTGRES_USER=epfo_user
POSTGRES_PASSWORD=local_test_pass_123
POSTGRES_DB=epfo_db
POSTGRES_HOST=postgres
POSTGRES_PORT=5432

# Redis
REDIS_HOST=redis
REDIS_PORT=6379
REDIS_PASSWORD=local_redis_pass_123

# Evolution API
EVOLUTION_API_KEY=test_api_key_min_32_characters_long_12345

# n8n
N8N_BASIC_AUTH_ACTIVE=true
N8N_BASIC_AUTH_USER=admin
N8N_BASIC_AUTH_PASSWORD=admin123
N8N_ENCRYPTION_KEY=test_encryption_key_32_chars_1234567890ab
N8N_HOST=0.0.0.0
N8N_PORT=5678
N8N_PROTOCOL=http
WEBHOOK_URL=http://localhost:5678

# Chatwoot
CHATWOOT_SECRET_KEY_BASE=1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef
CHATWOOT_FRONTEND_URL=http://localhost:3000
CHATWOOT_INSTALLATION_NAME=EPFO Helpdesk Local

# Database for Chatwoot
POSTGRES_DATABASE=epfo_db
POSTGRES_USERNAME=epfo_user

# Redis for Chatwoot
REDIS_URL=redis://redis:6379
REDIS_OPENSSL_VERIFY_MODE=none

# Environment
RAILS_ENV=production
RAILS_LOG_TO_STDOUT=true
FORCE_SSL=false
DEFAULT_LOCALE=en
TZ=Asia/Kolkata
NODE_ENV=production

# Email (leave as-is for local testing)
MAILER_SENDER_EMAIL=epfo@example.com
SMTP_ADDRESS=smtp.gmail.com
SMTP_PORT=587
SMTP_DOMAIN=example.com
SMTP_USERNAME=your-email@gmail.com
SMTP_PASSWORD=your-app-password
SMTP_AUTHENTICATION=plain
SMTP_ENABLE_STARTTLS_AUTO=true
```

### Step 3: Start All Services

Open PowerShell in the project directory:

```powershell
cd E:\EPFO_whataspp_automation

# Start all services
docker-compose up -d

# View logs (optional)
docker-compose logs -f
```

**Wait 2-3 minutes** for all services to initialize.

Check if services are running:
```powershell
docker-compose ps
```

You should see 6 services running:
- epfo-postgres
- epfo-redis
- epfo-evolution
- epfo-n8n
- epfo-chatwoot
- epfo-chatwoot-sidekiq

### Step 4: Configure Services

#### A. Connect WhatsApp (Evolution API)

1. Open browser: http://localhost:8080/manager
2. Create new instance:
   - **Instance name**: `epfo-whatsapp`
   - **API Key**: `test_api_key_min_32_characters_long_12345` (from .env)
   - Click "Create Instance"
3. **Scan QR code** with your WhatsApp
4. Wait for "Connected" status (green indicator)

#### B. Import n8n Workflow

1. Open browser: http://localhost:5678
2. Login:
   - Username: `admin`
   - Password: `admin123`
3. Import workflow:
   - Click "Workflows" → "Add Workflow" → "Import from File"
   - Select: `E:\EPFO_whataspp_automation\n8n\workflows\epfo-bot.json`
   - Click "Import"
4. **Activate workflow**:
   - Toggle the switch at top right (should turn blue/green)

#### C. Set Up Chatwoot (Optional for basic testing)

1. Open browser: http://localhost:3000
2. Complete setup:
   - **Name**: Your name
   - **Email**: test@example.com
   - **Password**: admin123
3. Create WhatsApp Inbox:
   - Settings → Inboxes → Add Inbox
   - Select "API"
   - **Name**: "EPFO WhatsApp Local"
   - Click "Create"
   - **Copy the Inbox ID** (usually `1`)
4. Get API Token:
   - Settings → Integrations → API
   - Click "Configure"
   - **Copy the Access Token**
5. Add to .env file:
   ```powershell
   notepad .env
   # Add these lines:
   CHATWOOT_API_TOKEN=your-copied-token-here
   CHATWOOT_INBOX_ID=1
   ```
6. Restart n8n:
   ```powershell
   docker-compose restart n8n
   ```

---

## Testing the Bot

### Basic Test Flow

1. **Send a message** to your WhatsApp number (from another phone)
2. **You should receive**: Language selection menu
   ```
   🏛️ EPFO Helpdesk

   Please select your language
   कृपया अपनी भाषा चुनें
   దయచేసి మీ భాషను ఎంచుకోండి

   1️⃣ English
   2️⃣ हिंदी (Hindi)
   3️⃣ తెలుగు (Telugu)

   Reply 1, 2 or 3
   ```

3. **Reply**: `1` (for English)
4. **You should receive**: Main menu
5. **Reply**: `1` (for Member)
6. **You should receive**: Member submenu
7. **Reply**: `1` (for PF Balance)
8. **You should receive**: PF balance information

### Test Human Handoff

1. Type: `agent`
2. Should receive handoff message
3. Check Chatwoot dashboard: http://localhost:3000
4. Your conversation should appear in inbox

---

## Viewing Logs

### All Services
```powershell
docker-compose logs -f
```

### Specific Service
```powershell
# n8n logs
docker-compose logs -f n8n

# Evolution API logs
docker-compose logs -f evolution

# Chatwoot logs
docker-compose logs -f chatwoot-rails
```

Press `Ctrl+C` to stop viewing logs.

---

## Common Local Testing Issues

### Issue 1: Docker Desktop Not Running

**Error**: `Cannot connect to the Docker daemon`

**Solution**:
- Open Docker Desktop from Start Menu
- Wait for it to fully start (whale icon in system tray)
- Try again

### Issue 2: Port Already in Use

**Error**: `port is already allocated`

**Solution**:
```powershell
# Find what's using the port (e.g., 8080)
netstat -ano | findstr :8080

# Kill the process (replace PID with actual process ID)
taskkill /PID <PID> /F

# Or change port in docker-compose.yml
```

### Issue 3: WhatsApp QR Code Not Showing

**Solution**:
1. Check Evolution logs: `docker-compose logs evolution`
2. Restart Evolution: `docker-compose restart evolution`
3. Refresh browser: http://localhost:8080/manager

### Issue 4: Bot Not Responding

**Checklist**:
- [ ] Is n8n workflow active? (check http://localhost:5678)
- [ ] Is WhatsApp connected? (check http://localhost:8080/manager)
- [ ] Check n8n logs: `docker-compose logs n8n`
- [ ] Check webhook URL in n8n workflow (should be `/webhook/whatsapp`)

### Issue 5: Chatwoot Database Not Created

**Error**: Chatwoot shows database error

**Solution**:
```powershell
# Run database migrations
docker-compose exec chatwoot-rails bundle exec rails db:chatwoot_prepare

# If that fails, recreate Chatwoot containers
docker-compose restart chatwoot-rails chatwoot-sidekiq
```

---

## Stopping and Restarting

### Stop All Services
```powershell
docker-compose down
```

### Start All Services Again
```powershell
docker-compose up -d
```

### Restart a Specific Service
```powershell
docker-compose restart n8n
```

### Clean Slate (Delete All Data)
```powershell
# WARNING: This deletes all data including WhatsApp connection
docker-compose down -v

# Then start fresh
docker-compose up -d
```

---

## Local Testing Checklist

Before deploying to Oracle Cloud, verify:

- [ ] Language selection works (EN/HI/TE)
- [ ] Main menu displays correctly
- [ ] Member services menu works
- [ ] PF Balance auto-response shows
- [ ] UAN Status auto-response shows
- [ ] Claim Status auto-response shows
- [ ] Pensioner services menu works
- [ ] Pension Status auto-response shows
- [ ] Life Certificate auto-response shows
- [ ] Employer services menu works
- [ ] "agent" keyword triggers handoff
- [ ] Handoff message appears in WhatsApp
- [ ] Conversation appears in Chatwoot
- [ ] Language can be changed mid-conversation

---

## Differences: Local vs Production

| Aspect | Local Testing | Oracle Cloud Production |
|--------|---------------|-------------------------|
| URL | localhost | Server public IP |
| Firewall | Not needed | Required (Oracle Security List) |
| HTTPS | Not needed | Recommended with domain |
| Resources | Shared with Windows | Dedicated 24GB RAM |
| Setup Script | Not needed | Use setup.sh |
| Backup | Not needed | Required |

---

## Moving to Production

Once local testing is successful:

1. **Transfer files** to Oracle Cloud VM:
   ```bash
   scp -r E:\EPFO_whataspp_automation ubuntu@YOUR_SERVER_IP:/tmp/
   ```

2. **On Oracle Cloud VM**:
   ```bash
   sudo bash /tmp/EPFO_whataspp_automation/setup.sh
   sudo mv /tmp/EPFO_whataspp_automation/* /opt/epfo-whatsapp/
   ```

3. **Update .env** for production:
   - Change `SERVER_IP=localhost` to actual IP
   - Change all passwords to strong random values
   - Update `WEBHOOK_URL` to public URL

4. **Follow README.md** for production deployment

---

## Resource Usage on Windows

Expected Docker Desktop resource usage:
- **RAM**: ~5-6 GB
- **Disk**: ~3 GB for images + data
- **CPU**: Low (10-20% on modern CPU)

You can adjust Docker Desktop resources:
- Right-click Docker icon → Settings → Resources
- Allocate at least 6GB RAM for smooth operation

---

## Cleanup After Testing

When done with local testing:

```powershell
# Stop and remove everything
docker-compose down -v

# Remove Docker images (optional, frees ~3GB)
docker rmi postgres:15-alpine redis:7-alpine atendai/evolution-api n8nio/n8n chatwoot/chatwoot

# Or use Docker Desktop UI:
# Settings → Resources → Clean / Purge Data
```

---

## Need Help?

1. Check logs: `docker-compose logs -f [service-name]`
2. Check Docker Desktop dashboard for service health
3. Verify .env configuration
4. Check claude.md for implementation notes
5. Review troubleshooting section in README.md

---

## Quick Commands Reference

```powershell
# Start services
docker-compose up -d

# Stop services
docker-compose down

# View all logs
docker-compose logs -f

# View specific service logs
docker-compose logs -f n8n

# Restart a service
docker-compose restart n8n

# Check service status
docker-compose ps

# Execute command in container
docker-compose exec postgres psql -U epfo_user -d epfo_db

# Clean everything
docker-compose down -v
```

---

Happy local testing! Once everything works locally, production deployment will be straightforward. 🚀
