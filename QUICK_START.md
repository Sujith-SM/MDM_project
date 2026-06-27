# Android MDM - Quick Start Checklist

## 🚀 QUICK START (5 Steps)

### Step 1️⃣: Start the Backend Server
```bash
# Terminal 1 - Start the MDM Backend
export GOOGLE_APPLICATION_CREDENTIALS=<path-to-service-account-key.json>
cd <repo-root>/backend
java -jar target/android-mdm-backend-0.0.1-SNAPSHOT.jar
```

**✓ You should see:** `Started MdmApplication in X.XXX seconds`  
**✓ Server is at:** http://localhost:8080

---

### Step 2️⃣: Create/Get Your Enterprise ID

**If you already have an enterprise ID:** Skip to Step 3

**If you DON'T have one yet:**

```bash
# Terminal 2 - Create enterprise
gcloud auth application-default login \
  --scopes=https://www.googleapis.com/auth/cloud-platform

PROJECT_ID="your-gcp-project-id"
curl -X POST \
  -H "Authorization: Bearer $(gcloud auth application-default print-access-token)" \
  -H "Content-Type: application/json" \
  "https://androidmanagement.googleapis.com/v1/enterprises?projectId=$PROJECT_ID" \
  -d '{}'
```

**Look for in the response:**
```json
{
  "name": "enterprises/ABC123XYZ",  <-- COPY THIS!
  "projectId": "your-gcp-project-id"
}
```

---

### Step 3️⃣: Update Enterprise ID in Application

Edit: `backend/src/main/resources/application.properties`

```properties
google.enterprise.id=enterprises/ABC123XYZ  # ← REPLACE with your enterprise ID
```

Then rebuild:
```bash
cd <repo-root>/backend
mvn clean package -DskipTests
# Restart the server from Step 1
```

---

### Step 4️⃣: Generate Enrollment Token

```bash
# Terminal 2 - Get enrollment token
curl -X POST http://localhost:8080/devices/enroll \
  -H "Content-Type: application/json" \
  -d '{"policyName": "enterprises/ABC123XYZ/policies/default"}' \
  | python3 -m json.tool
```

**Copy the token value from response:**
```json
{
  "token": "7dH8kL9mN2pQ4rS5tU6vW7xY8zA9bC0dE1fG2hI3jK4",  <-- COPY THIS!
  ...
}
```

---

### Step 5️⃣: Enroll Your Mobile Device

#### Option A: Physical Android Phone
1. Go to **Settings → Accounts**
2. Tap **Add Account → Google**
3. Sign in with a Google account
4. Accept MDM enrollment prompt (if shown)
5. Device will sync with your MDM server

#### Option B: Android Emulator
```bash
# Terminal 3 - Start emulator
emulator -avd Pixel_5_API_30 &

# Wait for it to boot, then enroll
adb shell am setting put secure user_setup_complete 1

# Use token from Step 4
TOKEN="7dH8kL9mN2pQ4rS5tU6vW7xY8zA9bC0dE1fG2hI3jK4"
adb shell am broadcast \
  -a com.android.managedprovisioning.ACTION_PROVISION_MANAGED_DEVICE \
  -e device_owner_type 'enterprise' \
  -e provisioning_token "$TOKEN"
```

#### Option C: Manual Enrollment URL
On your mobile device's browser:
```
http://YOUR_MACHINE_IP:8080/enrollment?token=7dH8kL9mN2pQ4rS5tU6vW7xY8zA9bC0dE1fG2hI3jK4
```

Find your machine IP:
```bash
hostname -I  # Linux/Mac
ipconfig     # Windows
```

---

## ✅ Verify Enrollment Success

Once device is enrolled, check the backend:

```bash
curl http://localhost:8080/devices \
  -H "Content-Type: application/json" \
  | python3 -m json.tool
```

**You should see your device:**
```json
[
  {
    "name": "enterprises/ABC123XYZ/devices/device-12345",
    "state": "ACTIVE",
    "hardwareInfo": {
      "manufacturer": "Google",
      "model": "Pixel 5",
      "serialNumber": "ABC123..."
    }
  }
]
```

---

## 🆘 Troubleshooting

| Issue | Solution |
|-------|----------|
| Device won't enroll | Check device internet connectivity, verify token is correct |
| "Enterprise not found" | Check enterprise ID format: `enterprises/ABC123XYZ` |
| Token expired | Tokens last 30 days, generate a new one |
| Device not in list | Wait 2-5 minutes for sync, check device logs: `adb logcat` |
| Server won't start | Ensure port 8080 is free, check `GOOGLE_APPLICATION_CREDENTIALS` is set |

---

## 📱 Next: Manage Enrolled Devices

Once you have enrolled devices, you can:

### Lock a Device
```bash
curl -X POST http://localhost:8080/devices/ABC123/lock \
  -H "Content-Type: application/json"
```

### Wipe Device Data
```bash
curl -X POST http://localhost:8080/devices/ABC123/wipe \
  -H "Content-Type: application/json"
```

### Set Policies
```bash
curl -X POST http://localhost:8080/policies \
  -H "Content-Type: application/json" \
  -d '{
    "screenLockDisabled": false,
    "encryptionRequired": true,
    "minimumApiLevel": 25
  }'
```

---

## 📚 Full Documentation

See: [MOBILE_CONNECTION_GUIDE.md](MOBILE_CONNECTION_GUIDE.md) for complete details

---

**Ready? Let's start! Run Step 1 now → ⬆️**
