# EPFO WhatsApp Automation System - Claude Code Build Guide

## Project Overview

Build a self-hosted WhatsApp automation system for EPFO (Employees' Provident Fund Organisation) helpdesk that:
1. Provides automated responses to common queries from Members, Pensioners, and Employers
2. Hands off complex queries to human agents
3. Runs entirely free on Oracle Cloud

---

## System Architecture (Simple)

```
WhatsApp (your existing number)
    │
    ▼
Evolution API (WhatsApp connector)
    │
    ▼
n8n (Bot logic - decides what to reply)
    │
    ├──► Auto-reply for simple queries
    │
    └──► Chatwoot (Human agent dashboard) for complex queries
```

---

## What You Need to Set Up

### Services (All Free & Open Source)
| Service | Purpose | RAM |
|---------|---------|-----|
| Evolution API | Connects WhatsApp | ~500MB |
| n8n | Bot logic & workflows | ~300MB |
| Chatwoot | Agent inbox UI | ~3GB |
| PostgreSQL | Database | ~500MB |
| Redis | Cache | ~100MB |

### Hosting
- **Oracle Cloud Free Tier** (24GB RAM, 4 CPU cores - forever free)
- Sign up: https://www.oracle.com/cloud/free/

---

## STEP 1: Set Up Oracle Cloud VM

### Task for Claude Code:
Create a shell script that:
1. Updates the system
2. Installs Docker and Docker Compose
3. Opens required firewall ports (80, 443, 8080, 5678, 3000)
4. Creates project directory structure

```bash
# Expected directory structure
/opt/epfo-whatsapp/
├── docker-compose.yml
├── .env
├── n8n/
│   └── workflows/          # Bot workflow JSON files
├── evolution/
│   └── instances/          # WhatsApp session data
├── chatwoot/
└── postgres/
    └── data/
```

---

## STEP 2: Create Docker Compose Setup

### Task for Claude Code:
Create a `docker-compose.yml` file with these services:

```yaml
# Services needed:
# 1. postgres (database for all services)
# 2. redis (cache for Chatwoot)
# 3. evolution-api (WhatsApp connector)
# 4. n8n (workflow automation)
# 5. chatwoot-rails (main Chatwoot app)
# 6. chatwoot-sidekiq (background jobs)
```

### Environment Variables Needed (.env file):
```
# Database
POSTGRES_USER=epfo_user
POSTGRES_PASSWORD=<generate-strong-password>
POSTGRES_DB=epfo_db

# Evolution API
EVOLUTION_API_KEY=<generate-api-key>

# n8n
N8N_BASIC_AUTH_USER=admin
N8N_BASIC_AUTH_PASSWORD=<generate-password>
N8N_ENCRYPTION_KEY=<generate-key>

# Chatwoot
CHATWOOT_SECRET_KEY_BASE=<generate-64-char-hex>
CHATWOOT_FRONTEND_URL=http://your-server-ip:3000

# Your server IP (update after VM creation)
SERVER_IP=<your-oracle-cloud-ip>
```

---

## STEP 3: Create n8n Workflow for EPFO Bot

### Task for Claude Code:
Create an n8n workflow JSON file that implements the following conversation flow:

### Language Selection (Very First Message)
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

**Store the selected language for this user's session. All subsequent messages will be in that language.**

---

### Main Menu - English (After selecting "1")
```
🏛️ Welcome to EPFO Helpdesk!

Please select your category:

1️⃣ Member
2️⃣ Pensioner  
3️⃣ Employer
4️⃣ 💬 Talk to Agent

Reply with 1, 2, 3 or 4
```

### Main Menu - Hindi (After selecting "2")
```
🏛️ EPFO हेल्पडेस्क में आपका स्वागत है!

कृपया अपनी श्रेणी चुनें:

1️⃣ सदस्य (Member)
2️⃣ पेंशनभोगी (Pensioner)
3️⃣ नियोक्ता (Employer)
4️⃣ 💬 एजेंट से बात करें

1, 2, 3 या 4 लिखें
```

### Main Menu - Telugu (After selecting "3")
```
🏛️ EPFO హెల్ప్‌డెస్క్‌కు స్వాగతం!

దయచేసి మీ వర్గాన్ని ఎంచుకోండి:

1️⃣ సభ్యుడు (Member)
2️⃣ పింఛనుదారు (Pensioner)
3️⃣ యజమాని (Employer)
4️⃣ 💬 ఏజెంట్‌తో మాట్లాడండి

1, 2, 3 లేదా 4 టైప్ చేయండి
```

### Member Sub-Menu - English
```
📋 Member Services

1️⃣ Check PF Balance
2️⃣ UAN Status
3️⃣ Claim Status
4️⃣ KYC Update
5️⃣ Transfer PF
0️⃣ Back to Main Menu

Reply with number
```

### Member Sub-Menu - Hindi
```
📋 सदस्य सेवाएं

1️⃣ PF बैलेंस जांचें
2️⃣ UAN स्थिति
3️⃣ क्लेम स्थिति
4️⃣ KYC अपडेट
5️⃣ PF ट्रांसफर
0️⃣ मुख्य मेनू पर वापस जाएं

नंबर लिखें
```

### Member Sub-Menu - Telugu
```
📋 సభ్యుల సేవలు

1️⃣ PF బ్యాలెన్స్ చెక్ చేయండి
2️⃣ UAN స్థితి
3️⃣ క్లెయిమ్ స్థితి
4️⃣ KYC అప్‌డేట్
5️⃣ PF ట్రాన్స్‌ఫర్
0️⃣ మెయిన్ మెనూకు తిరిగి వెళ్ళండి

నంబర్ టైప్ చేయండి
```

### Pensioner Sub-Menu - English
```
👴 Pensioner Services

1️⃣ Pension Status
2️⃣ Life Certificate (Jeevan Pramaan)
3️⃣ PPO Number Query
4️⃣ Pension Slip
5️⃣ Bank Change Request
0️⃣ Back to Main Menu

Reply with number
```

### Pensioner Sub-Menu - Hindi
```
👴 पेंशनभोगी सेवाएं

1️⃣ पेंशन स्थिति
2️⃣ जीवन प्रमाण पत्र
3️⃣ PPO नंबर जानकारी
4️⃣ पेंशन स्लिप
5️⃣ बैंक बदलने का अनुरोध
0️⃣ मुख्य मेनू पर वापस जाएं

नंबर लिखें
```

### Pensioner Sub-Menu - Telugu
```
👴 పింఛనుదారు సేవలు

1️⃣ పింఛను స్థితి
2️⃣ జీవన ప్రమాణం (Life Certificate)
3️⃣ PPO నంబర్ వివరాలు
4️⃣ పింఛను స్లిప్
5️⃣ బ్యాంక్ మార్పు అభ్యర్థన
0️⃣ మెయిన్ మెనూకు తిరిగి వెళ్ళండి

నంబర్ టైప్ చేయండి
```

### Employer Sub-Menu - English
```
🏢 Employer Services

1️⃣ ECR Filing
2️⃣ Establishment Registration
3️⃣ UAN Allotment
4️⃣ KYC Approval
5️⃣ Compliance Status
0️⃣ Back to Main Menu

Reply with number
```

### Employer Sub-Menu - Hindi
```
🏢 नियोक्ता सेवाएं

1️⃣ ECR फाइलिंग
2️⃣ स्थापना पंजीकरण
3️⃣ UAN आवंटन
4️⃣ KYC अनुमोदन
5️⃣ अनुपालन स्थिति
0️⃣ मुख्य मेनू पर वापस जाएं

नंबर लिखें
```

### Employer Sub-Menu - Telugu
```
🏢 యజమాని సేవలు

1️⃣ ECR ఫైలింగ్
2️⃣ సంస్థ నమోదు
3️⃣ UAN కేటాయింపు
4️⃣ KYC ఆమోదం
5️⃣ సమ్మతి స్థితి
0️⃣ మెయిన్ మెనూకు తిరిగి వెళ్ళండి

నంబర్ టైప్ చేయండి
```

### Auto-Responses for Common Queries

---

#### PF Balance Check (Member > 1)

**English:**
```
📊 PF Balance Check

You can check your PF balance through:

1️⃣ SMS: Send EPFOHO UAN to 7738299899
2️⃣ Missed Call: Give missed call to 011-22901406
3️⃣ UMANG App: Download from Play Store/App Store
4️⃣ Online: Visit https://passbook.epfindia.gov.in

📝 You need: UAN number linked with Aadhaar

Need more help? Reply "agent" to talk to our team.
```

**Hindi:**
```
📊 PF बैलेंस जांचें

आप अपना PF बैलेंस इन तरीकों से जांच सकते हैं:

1️⃣ SMS: EPFOHO UAN भेजें 7738299899 पर
2️⃣ मिस्ड कॉल: 011-22901406 पर मिस्ड कॉल दें
3️⃣ UMANG ऐप: Play Store/App Store से डाउनलोड करें
4️⃣ ऑनलाइन: https://passbook.epfindia.gov.in पर जाएं

📝 आवश्यक: आधार से जुड़ा UAN नंबर

और मदद चाहिए? "agent" लिखें।
```

**Telugu:**
```
📊 PF బ్యాలెన్స్ చెక్

మీరు మీ PF బ్యాలెన్స్‌ను ఈ విధంగా చెక్ చేయవచ్చు:

1️⃣ SMS: EPFOHO UAN ను 7738299899 కు పంపండి
2️⃣ మిస్డ్ కాల్: 011-22901406 కు మిస్డ్ కాల్ ఇవ్వండి
3️⃣ UMANG యాప్: Play Store/App Store నుండి డౌన్‌లోడ్ చేయండి
4️⃣ ఆన్‌లైన్: https://passbook.epfindia.gov.in సందర్శించండి

📝 అవసరం: ఆధార్‌తో లింక్ చేసిన UAN నంబర్

మరిన్ని సహాయం కావాలా? "agent" అని టైప్ చేయండి.
```

---

#### UAN Status (Member > 2)

**English:**
```
🔢 UAN Status

To check/activate your UAN:

1️⃣ Visit: https://unifiedportal-mem.epfindia.gov.in
2️⃣ Click "Know Your UAN"
3️⃣ Enter: Member ID, Mobile, Aadhaar/PAN

To Activate UAN:
• Click "Activate UAN" on the portal
• Verify with Aadhaar OTP

📞 UAN Helpline: 1800-118-005 (Toll Free)

Need more help? Reply "agent"
```

**Hindi:**
```
🔢 UAN स्थिति

अपना UAN जांचने/एक्टिवेट करने के लिए:

1️⃣ जाएं: https://unifiedportal-mem.epfindia.gov.in
2️⃣ "Know Your UAN" पर क्लिक करें
3️⃣ दर्ज करें: Member ID, मोबाइल, आधार/PAN

UAN एक्टिवेट करने के लिए:
• पोर्टल पर "Activate UAN" पर क्लिक करें
• आधार OTP से वेरिफाई करें

📞 UAN हेल्पलाइन: 1800-118-005 (टोल फ्री)

और मदद चाहिए? "agent" लिखें
```

**Telugu:**
```
🔢 UAN స్థితి

మీ UAN తనిఖీ/యాక్టివేట్ చేయడానికి:

1️⃣ సందర్శించండి: https://unifiedportal-mem.epfindia.gov.in
2️⃣ "Know Your UAN" క్లిక్ చేయండి
3️⃣ నమోదు చేయండి: Member ID, మొబైల్, ఆధార్/PAN

UAN యాక్టివేట్ చేయడానికి:
• పోర్టల్‌లో "Activate UAN" క్లిక్ చేయండి
• ఆధార్ OTP తో వెరిఫై చేయండి

📞 UAN హెల్ప్‌లైన్: 1800-118-005 (టోల్ ఫ్రీ)

మరిన్ని సహాయం? "agent" టైప్ చేయండి
```

---

#### Claim Status (Member > 3)

**English:**
```
📋 Claim Status

Check your claim status:

1️⃣ Visit: https://passbook.epfindia.gov.in/MemberPassBook/login
2️⃣ Login with UAN & Password
3️⃣ Go to "Track Claim Status"

⏱️ Normal processing time: 10-20 days

Common reasons for delay:
• KYC not updated
• Bank details mismatch
• Employer approval pending

Please provide your UAN number for specific status.
Format: 12-digit number (e.g., 100123456789)
```

**Hindi:**
```
📋 क्लेम स्थिति

अपने क्लेम की स्थिति जांचें:

1️⃣ जाएं: https://passbook.epfindia.gov.in/MemberPassBook/login
2️⃣ UAN और पासवर्ड से लॉगिन करें
3️⃣ "Track Claim Status" पर जाएं

⏱️ सामान्य प्रोसेसिंग समय: 10-20 दिन

देरी के सामान्य कारण:
• KYC अपडेट नहीं है
• बैंक विवरण मेल नहीं खाते
• नियोक्ता अनुमोदन लंबित

विशेष स्थिति के लिए अपना UAN नंबर दें।
फॉर्मेट: 12 अंक (जैसे 100123456789)
```

**Telugu:**
```
📋 క్లెయిమ్ స్థితి

మీ క్లెయిమ్ స్థితిని తనిఖీ చేయండి:

1️⃣ సందర్శించండి: https://passbook.epfindia.gov.in/MemberPassBook/login
2️⃣ UAN & పాస్‌వర్డ్‌తో లాగిన్ చేయండి
3️⃣ "Track Claim Status" కు వెళ్ళండి

⏱️ సాధారణ ప్రాసెసింగ్ సమయం: 10-20 రోజులు

ఆలస్యానికి సాధారణ కారణాలు:
• KYC అప్‌డేట్ కాలేదు
• బ్యాంక్ వివరాలు సరిపోలడం లేదు
• యజమాని ఆమోదం పెండింగ్‌లో ఉంది

నిర్దిష్ట స్థితి కోసం మీ UAN నంబర్ ఇవ్వండి.
ఫార్మాట్: 12 అంకెలు (ఉదా: 100123456789)
```

---

#### Pension Status (Pensioner > 1)

**English:**
```
👴 Pension Status

To check pension status:

1️⃣ Visit: https://passbook.epfindia.gov.in
2️⃣ Click "Pensioner Portal"
3️⃣ Enter PPO Number

📝 Please provide your PPO Number for specific help.
Format: XX/XXX/XXXXXXX (e.g., DL/HYD/1234567)

Or reply "agent" for personal assistance.
```

**Hindi:**
```
👴 पेंशन स्थिति

पेंशन स्थिति जांचने के लिए:

1️⃣ जाएं: https://passbook.epfindia.gov.in
2️⃣ "Pensioner Portal" पर क्लिक करें
3️⃣ PPO नंबर दर्ज करें

📝 विशेष सहायता के लिए अपना PPO नंबर दें।
फॉर्मेट: XX/XXX/XXXXXXX (जैसे DL/HYD/1234567)

या व्यक्तिगत सहायता के लिए "agent" लिखें।
```

**Telugu:**
```
👴 పింఛను స్థితి

పింఛను స్థితి తనిఖీ చేయడానికి:

1️⃣ సందర్శించండి: https://passbook.epfindia.gov.in
2️⃣ "Pensioner Portal" క్లిక్ చేయండి
3️⃣ PPO నంబర్ నమోదు చేయండి

📝 నిర్దిష్ట సహాయం కోసం మీ PPO నంబర్ ఇవ్వండి.
ఫార్మాట్: XX/XXX/XXXXXXX (ఉదా: DL/HYD/1234567)

లేదా వ్యక్తిగత సహాయం కోసం "agent" టైప్ చేయండి.
```

---

#### Life Certificate / Jeevan Pramaan (Pensioner > 2)

**English:**
```
📜 Digital Life Certificate (Jeevan Pramaan)

Submit DLC through:

1️⃣ Jeevan Pramaan App (Aadhaar + Fingerprint)
2️⃣ Face Authentication Technology (FAT)
   - Download "Jeevan Pramaan Face App"
   - Use Aadhaar-linked mobile
3️⃣ Visit nearest:
   - Post Office (IPPB)
   - Bank Branch
   - Common Service Centre (CSC)

📅 Deadline: November every year

Need help submitting? Reply "agent"
```

**Hindi:**
```
📜 डिजिटल जीवन प्रमाण पत्र

DLC जमा करने के तरीके:

1️⃣ जीवन प्रमाण ऐप (आधार + फिंगरप्रिंट)
2️⃣ फेस ऑथेंटिकेशन टेक्नोलॉजी (FAT)
   - "Jeevan Pramaan Face App" डाउनलोड करें
   - आधार से जुड़े मोबाइल का उपयोग करें
3️⃣ नजदीकी जाएं:
   - पोस्ट ऑफिस (IPPB)
   - बैंक शाखा
   - कॉमन सर्विस सेंटर (CSC)

📅 अंतिम तिथि: हर साल नवंबर

जमा करने में मदद? "agent" लिखें
```

**Telugu:**
```
📜 డిజిటల్ జీవన ప్రమాణం

DLC సమర్పించే మార్గాలు:

1️⃣ జీవన ప్రమాణ్ యాప్ (ఆధార్ + వేలిముద్ర)
2️⃣ ఫేస్ ఆథెంటికేషన్ టెక్నాలజీ (FAT)
   - "Jeevan Pramaan Face App" డౌన్‌లోడ్ చేయండి
   - ఆధార్-లింక్డ్ మొబైల్ ఉపయోగించండి
3️⃣ సమీపంలోని వీటిని సందర్శించండి:
   - పోస్ట్ ఆఫీస్ (IPPB)
   - బ్యాంక్ బ్రాంచ్
   - కామన్ సర్వీస్ సెంటర్ (CSC)

📅 గడువు: ప్రతి సంవత్సరం నవంబర్

సమర్పించడంలో సహాయం? "agent" టైప్ చేయండి
```

### Human Handoff Trigger
When user replies "4", "agent", "talk to agent", "help", or similar:

**English:**
```
🤝 Connecting to Agent...

Please wait, a support agent will assist you shortly.

Our working hours: Mon-Sat, 9:30 AM - 5:30 PM IST

⏱️ Average response time: 5-10 minutes
```

**Hindi:**
```
🤝 एजेंट से जोड़ रहे हैं...

कृपया प्रतीक्षा करें, एक सहायता एजेंट जल्द ही आपकी सहायता करेगा।

हमारे कार्य समय: सोम-शनि, सुबह 9:30 - शाम 5:30

⏱️ औसत प्रतिक्रिया समय: 5-10 मिनट
```

**Telugu:**
```
🤝 ఏజెంట్‌కు కనెక్ట్ చేస్తున్నాము...

దయచేసి వేచి ఉండండి, సపోర్ట్ ఏజెంట్ త్వరలో మీకు సహాయం చేస్తారు.

మా పని సమయాలు: సోమ-శని, ఉదయం 9:30 - సాయంత్రం 5:30

⏱️ సగటు ప్రతిస్పందన సమయం: 5-10 నిమిషాలు
```

Then: Create conversation in Chatwoot, mark as pending, stop bot for this chat.

---

## STEP 4: n8n Workflow Logic (Pseudocode)

### Task for Claude Code:
Create an n8n workflow with this logic:

```
TRIGGER: Webhook from Evolution API (new WhatsApp message)
    │
    ▼
CHECK: Is this chat in "human_mode"? (Check Chatwoot or database)
    │
    ├── YES → Forward to Chatwoot only, don't reply
    │
    └── NO → Continue to bot logic
           │
           ▼
    CHECK: Does this user have a language set? (Check database/cache)
           │
           ├── NO (New user) → Send Language Selection Menu
           │                   Store: state = "awaiting_language"
           │
           └── YES → Continue with user's language
                  │
                  ▼
           CHECK: Current state of conversation
                  │
                  ├── state = "awaiting_language"
                  │     │
                  │     ├── "1" → Set language = "en", Send Main Menu (English)
                  │     ├── "2" → Set language = "hi", Send Main Menu (Hindi)
                  │     ├── "3" → Set language = "te", Send Main Menu (Telugu)
                  │     └── other → Repeat Language Menu
                  │
                  ├── state = "main_menu" or no state
                  │     │
                  │     ├── "1" or "member" → Send Member Menu, state = "member_menu"
                  │     ├── "2" or "pensioner" → Send Pensioner Menu, state = "pensioner_menu"
                  │     ├── "3" or "employer" → Send Employer Menu, state = "employer_menu"
                  │     ├── "4" or "agent" → Trigger Human Handoff
                  │     └── other → Repeat Main Menu
                  │
                  ├── state = "member_menu"
                  │     │
                  │     ├── "1" → Send PF Balance info (in user's language)
                  │     ├── "2" → Send UAN Status info
                  │     ├── "3" → Send Claim Status info, state = "awaiting_uan"
                  │     ├── "4" → Send KYC Update info
                  │     ├── "5" → Send Transfer PF info
                  │     ├── "0" → Send Main Menu, state = "main_menu"
                  │     └── other → Repeat Member Menu
                  │
                  ├── state = "pensioner_menu"
                  │     │
                  │     ├── "1" → Send Pension Status info, state = "awaiting_ppo"
                  │     ├── "2" → Send Life Certificate info
                  │     ├── "3" → Send PPO Query info, state = "awaiting_ppo"
                  │     ├── "4" → Send Pension Slip info
                  │     ├── "5" → Send Bank Change info
                  │     ├── "0" → Send Main Menu, state = "main_menu"
                  │     └── other → Repeat Pensioner Menu
                  │
                  ├── state = "employer_menu"
                  │     │
                  │     ├── "1" → Send ECR Filing info
                  │     ├── "2" → Send Registration info
                  │     ├── "3" → Send UAN Allotment info
                  │     ├── "4" → Send KYC Approval info
                  │     ├── "5" → Send Compliance info
                  │     ├── "0" → Send Main Menu, state = "main_menu"
                  │     └── other → Repeat Employer Menu
                  │
                  ├── state = "awaiting_uan"
                  │     │
                  │     └── Validate UAN format (12 digits starting with 10)
                  │           ├── Valid → Store UAN, Acknowledge, offer more help
                  │           └── Invalid → Ask again with format hint
                  │
                  ├── state = "awaiting_ppo"
                  │     │
                  │     └── Validate PPO format
                  │           ├── Valid → Store PPO, Acknowledge, offer more help
                  │           └── Invalid → Ask again with format hint
                  │
                  └── ANY state + ("agent" or "help" or "talk") → Human Handoff

HUMAN HANDOFF LOGIC:
    1. Send "Connecting..." message (in user's language)
    2. Create/update conversation in Chatwoot
    3. Set human_mode = true for this phone number
    4. Include language preference in Chatwoot notes
    5. Stop bot from responding to this chat

LANGUAGE CHANGE:
    If user types "language" or "भाषा" or "భాష" at any time:
    → Show Language Selection Menu again
    → Reset state to "awaiting_language"
```

### Data to Store Per User (in database or n8n static data):
```json
{
  "919876543210": {
    "language": "te",           // en, hi, or te
    "state": "member_menu",     // current conversation state
    "human_mode": false,        // is human agent handling?
    "uan": null,                // if provided
    "ppo": null,                // if provided
    "last_activity": "2024-01-15T10:30:00Z"
  }
}
```

---

## STEP 5: Chatwoot Configuration

### Task for Claude Code:
Create a script/guide to configure Chatwoot:

1. **Create Admin Account**
   - Access Chatwoot at http://SERVER_IP:3000
   - Complete setup wizard

2. **Create WhatsApp Inbox**
   - Settings → Inboxes → Add Inbox
   - Select "API" type
   - Name: "EPFO WhatsApp"
   - Save the Inbox ID and API token

3. **Create Agent Accounts**
   - Settings → Agents → Add Agent
   - Create accounts for your human agents

4. **Configure Canned Responses** (Quick replies for agents)
   - Settings → Canned Responses
   - Add common responses like:
     - "Your claim is being processed..."
     - "Please visit your nearest EPFO office..."
     - "Your grievance has been registered..."

---

## STEP 6: Connect Everything

### Evolution API → n8n Connection
```
Evolution API Webhook URL: http://n8n:5678/webhook/whatsapp
Events to send: messages.upsert
```

### n8n → Evolution API Connection
```
Evolution API URL: http://evolution:8080
API Key: (from .env file)
Instance Name: epfo-whatsapp
```

### n8n → Chatwoot Connection
```
Chatwoot URL: http://chatwoot:3000
API Token: (from Chatwoot inbox settings)
Account ID: 1 (default)
Inbox ID: (from inbox creation)
```

---

## STEP 7: Files to Create

### Task for Claude Code:
Create these files in `/opt/epfo-whatsapp/`:

1. **docker-compose.yml** - All services configured
2. **.env** - Environment variables (with placeholders)
3. **setup.sh** - Initial setup script
4. **n8n/workflows/epfo-bot.json** - The main workflow
5. **README.md** - Setup instructions

---

## Bot Behavior Rules

1. **Language Selection**: First message MUST be language selection (English/Hindi/Telugu)
2. **Language Persistence**: Once selected, all messages are in that language until changed
3. **Language Change**: User can type "language", "भाषा", or "భాష" anytime to change language
4. **Timeout**: If no response for 30 minutes, send reminder in user's language
5. **Human Handoff Triggers**:
   - User types "agent", "help", "human", "talk", "एजेंट", "सहायता", "ఏజెంట్", "సహాయం"
   - User selects option 4 from main menu
   - Bot doesn't understand 3 consecutive messages
6. **Working Hours Message**: Outside 9:30 AM - 5:30 PM IST, inform users about expected response time
7. **Data Collection**: When user provides UAN/PPO, validate format before storing
8. **Agent Language Note**: When handing off to agent, include user's preferred language in notes

---

## UAN/PPO Validation Rules

### UAN Validation:
- Must be exactly 12 digits
- Must start with 10 (current format)
- Regex: `^10\d{10}$`

### PPO Validation:
- Format: XX/XXX/XXXXXXX or similar
- Contains regional code (like DL, MH, KA, TN, AP, TS, etc.)
- Regex: `^[A-Z]{2}/[A-Z]{2,4}/\d{5,10}$`

---

## Default/Fallback Messages

### When bot doesn't understand (English):
```
❓ I didn't understand that.

Please reply with a number from the menu, or type:
• "menu" - to see main menu
• "agent" - to talk to a person
• "language" - to change language
```

### When bot doesn't understand (Hindi):
```
❓ मुझे समझ नहीं आया।

कृपया मेनू से एक नंबर लिखें, या टाइप करें:
• "menu" - मुख्य मेनू देखने के लिए
• "agent" - व्यक्ति से बात करने के लिए
• "भाषा" - भाषा बदलने के लिए
```

### When bot doesn't understand (Telugu):
```
❓ నాకు అర్థం కాలేదు.

దయచేసి మెనూ నుండి నంబర్ టైప్ చేయండి, లేదా టైప్ చేయండి:
• "menu" - మెయిన్ మెనూ చూడటానికి
• "agent" - వ్యక్తితో మాట్లాడటానికి
• "భాష" - భాషను మార్చడానికి
```

---

## Testing Checklist

After setup, test these scenarios:

**Language Selection:**
- [ ] Send "Hi" → Should receive language selection menu (3 options)
- [ ] Reply "1" → Should receive Main Menu in English
- [ ] Reply "2" → Should receive Main Menu in Hindi
- [ ] Reply "3" → Should receive Main Menu in Telugu
- [ ] Type "language" mid-conversation → Should show language menu again

**Navigation (test in each language):**
- [ ] From Main Menu, reply "1" → Should receive Member menu
- [ ] Reply "1" again → Should receive PF Balance info
- [ ] Reply "0" → Should go back to main menu
- [ ] Reply "4" → Should trigger human handoff

**Human Handoff:**
- [ ] After handoff, new message → Should NOT get bot reply
- [ ] Agent replies in Chatwoot → Customer receives on WhatsApp
- [ ] Agent closes conversation → Bot resumes for new messages
- [ ] Chatwoot shows user's language preference in notes

**Edge Cases:**
- [ ] Invalid input 3 times → Should offer agent handoff
- [ ] Type "agent" from any menu → Should handoff
- [ ] Type "एजेंट" (Hindi) → Should handoff
- [ ] Type "ఏజెంట్" (Telugu) → Should handoff

---

## Deployment Commands

```bash
# Start all services
cd /opt/epfo-whatsapp
docker-compose up -d

# View logs
docker-compose logs -f

# Restart a specific service
docker-compose restart n8n

# Stop everything
docker-compose down

# Update services
docker-compose pull
docker-compose up -d
```

---

## Access URLs (after deployment)

| Service | URL | Purpose |
|---------|-----|---------|
| n8n | http://SERVER_IP:5678 | Bot workflow editor |
| Chatwoot | http://SERVER_IP:3000 | Agent dashboard |
| Evolution API | http://SERVER_IP:8080 | WhatsApp connector |
| Evolution Manager | http://SERVER_IP:8080/manager | QR Code scanning |

---

## Security Notes

1. Change all default passwords in .env
2. Set up firewall to allow only necessary ports
3. Use HTTPS in production (add Nginx reverse proxy + Let's Encrypt)
4. Backup PostgreSQL data regularly

---

## Troubleshooting

### WhatsApp not connecting:
- Check Evolution API logs: `docker-compose logs evolution`
- Re-scan QR code in Evolution Manager
- Ensure phone has internet connection

### Bot not responding:
- Check n8n workflow is active
- Verify webhook URL in Evolution API settings
- Check n8n logs: `docker-compose logs n8n`

### Agent replies not reaching WhatsApp:
- Check Chatwoot webhook configuration
- Verify Evolution API instance name matches
- Check n8n Chatwoot→WhatsApp workflow

---

## Summary for Claude Code

**Create these deliverables:**

1. `setup.sh` - Server preparation script
2. `docker-compose.yml` - All services configured
3. `.env.example` - Environment template
4. `n8n/workflows/epfo-bot.json` - Complete workflow with:
   - Webhook trigger
   - State management (using n8n's built-in or simple file/DB)
   - All menu responses (bilingual)
   - Handoff logic
   - Chatwoot integration
5. `README.md` - Step-by-step setup guide

**Key Requirements:**
- Everything must work with `docker-compose up -d`
- Minimal manual configuration
- Clear comments in code
- Bilingual messages (Hindi + English)
- Proper error handling

---

## Example Message Formats

### Sending via Evolution API:
```json
{
  "number": "919876543210",
  "text": "Your message here"
}
```

### Receiving from Evolution API webhook:
```json
{
  "event": "messages.upsert",
  "instance": "epfo-whatsapp",
  "data": {
    "key": {
      "remoteJid": "919876543210@s.whatsapp.net",
      "fromMe": false
    },
    "message": {
      "conversation": "1"
    },
    "pushName": "Customer Name"
  }
}
```

---

**End of Prompt File**

When you provide this to Claude Code, it should have everything needed to build the complete system. The key is that all services are containerized and the n8n workflow handles all the bot logic visually.
