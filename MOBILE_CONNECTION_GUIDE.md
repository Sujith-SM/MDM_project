# Mobile Device Connection Guide - Android MDM

## Overview
This guide walks you through connecting an Android mobile device to your MDM system in 5 main steps:

1. ✅ Start the Backend Server
2. 🏢 Create an Enterprise (if new)
3. 🎫 Generate Enrollment Token
4. 📱 Configure Mobile Device
5. ✔️ Verify Connection

---

## Step 1: Start the Backend Server

### Prerequisites
- Java 17+ installed
- Service account key file: `<path-to-service-account-key.json>`
- Port 8080 available

### Command to Start

```bash
# Set the Google Cloud credentials
export GOOGLE_APPLICATION_CREDENTIALS=<path-to-service-account-key.json>

# Navigate to backend directory
cd <repo-root>/backend

# Start the application
java -jar target/android-mdm-backend-0.0.1-SNAPSHOT.jar
```

### Expected Output
```
Started MdmApplication in X.XXX seconds (process running for Y.YYY)
2026-04-05T17:51:33.279+05:30  INFO .... Tomcat started on port(s): 8080 (http)
```

**✓ Server is running at: http://localhost:8080**

---

## Step 2: Create an Enterprise (Google Cloud)

### Background
The Android Management API requires an "enterprise" entity which represents your organization in Google Cloud.

### Using Google Cloud Console (Recommended)

**Option A: Via Google Cloud Console**
1. Go to: https://console.cloud.google.com/
2. Select project: `your-gcp-project-id`
3. Navigate to: Android Management API > Overview
4. Click: **"Create Enterprise"**
5. Fill in your organization details:
   - Organization Name: Your Company Name
   - Terms: Accept the Management Terms of Service
6. Click **"CREATE"**
7. **Copy the Enterprise Name** (format: `enterprises/ABC123XYZ`)

**Option B: Via gcloud CLI**

```bash
# Authenticate
gcloud auth application-default login

# Set project
gcloud config set project your-gcp-project-id

# Create enterprise
curl -X POST \
  -H "Authorization: Bearer $(gcloud auth application-default print-access-token)" \
  -H "Content-Type: application/json" \
  "https://androidmanagement.googleapis.com/v1/enterprises?projectId=your-gcp-project-id" \
  -d '{}'
```

**Response will include:**
```json
{
  "name": "enterprises/ABC123XYZ",
  "projectId": "your-gcp-project-id"
}
```

---

## Step 3: Configure Enterprise ID in Backend

### Update Application Properties

**File:** `backend/src/main/resources/application.properties`

```properties
spring.application.name=android-mdm-backend
google.enterprise.id=enterprises/ABC123XYZ  # ← REPLACE with your enterprise ID
google.project.id=your-gcp-project-id
server.port=8080
spring.h2.console.enabled=true
spring.datasource.url=jdbc:h2:mem:mdm
```

### Rebuild Application

```bash
cd <repo-root>/backend
mvn clean package -DskipTests
```

### Restart Server

```bash
export GOOGLE_APPLICATION_CREDENTIALS=<path-to-service-account-key.json>
java -jar target/android-mdm-backend-0.0.1-SNAPSHOT.jar
```

---

## Step 4: Generate Enrollment Token

### What is an Enrollment Token?
A token that acts like an invitation code for your mobile device to join your enterprise.

### Using curl

```bash
# Get enrollment token
curl -X POST http://localhost:8080/devices/enroll \
  -H "Content-Type: application/json" \
  -d '{
    "policyName": "enterprises/ABC123XYZ/policies/default"
  }' | python3 -m json.tool
```

### Response Example
```json
{
  "token": "7dH8kL9mN2pQ4rS5tU6vW7xY8zA9bC0dE1fG2hI3jK4",
  "enterpriseName": "enterprises/ABC123XYZ",
  "name": "enterprises/ABC123XYZ/enrollmentTokens/token123"
}
```

**✓ Copy the "token" value - you'll need this on your mobile device**

---

## Step 5: Configure Mobile Device for Enrollment

### For Android Device (Physical Phone or Emulator)

#### Option A: Android 8.0+ with Google Account

1. **Factory Reset (if needed)**
   - Settings → System → Reset Options → Erase all data
   - Confirm and wait for restart

2. **Initial Setup**
   - Power on device
   - Select language and Wi-Fi network
   - Skip Google Account (for now if you're testing)

3. **Enable MDM Enrollment**
   - Go to: **Settings → Apps & Notifications → Special App Access**
   - Tap: **Device Admin Apps** (or similar)
   - Enable your MDM app if available

4. **Manual Enrollment via Token (Testing)**
   - Open browser → http://localhost:8080 (if on same network)
   - Or use `adb` commands:

   ```bash
   # Via adb (Android Debug Bridge)
   adb shell am broadcast -a com.android.managedprovisioning.ACTION_PROVISION_MANAGED_DEVICE \
     -e google.com/enterprise/provisioning/extra_provisioning_admin_extras_bundle '{}' \
     -e google.com/enterprise/provisioning/extra_provisioning_device_admin_component_name 'com.google.android.apps.enterprise.dmagent/.mdm.MdmAdminReceiver' \
     -e google.com/enterprise/provisioning/extra_provisioning_enterprise_mdm_package_name 'com.google.android.apps.enterprise.dmagent' \
     -e google.com/enterprise/provisioning/extra_provisioning_enrollment_token '7dH8kL9mN2pQ4rS5tU6vW7xY8zA9bC0dE1fG2hI3jK4'
   ```

#### Option B: Using Android Emulator

```bash
# List available emulators
emulator -list-avds

# Start emulator with specific image
emulator -avd Pixel_5_API_30 &

# Once booted, enroll using adb
adb install google-apps-enterprise.apk
adb shell am broadcast -a com.android.managedprovisioning.ACTION_PROVISION_MANAGED_DEVICE \
  -e google.com/enterprise/provisioning/extra_provisioning_enrollment_token 'YOUR_TOKEN_HERE'
```

---

## Step 6: Verify Device Connection

### Check Enrolled Devices

**Via curl:**
```bash
curl http://localhost:8080/devices \
  -H "Content-Type: application/json" | python3 -m json.tool
```

**Expected Response:**
```json
[
  {
    "name": "enterprises/ABC123XYZ/devices/device-12345",
    "state": "ACTIVE",
    "deviceUsers": [
      {
        "userName": "user@example.com",
        "userHandle": 10
      }
    ],
    "hardwareInfo": {
      "manufacturer": "Google",
      "model": "Pixel 5",
      "serialNumber": "ABC123XYZ123"
    }
  }
]
```

### Via Google Cloud Console

1. Go to: https://console.cloud.google.com/
2. Navigate to: Android Management API > Devices
3. Select your enterprise
4. View enrolled devices and their status

---

## Troubleshooting

### Device Not Appearing in List

**Problem:** Device enrolled but not showing up
**Solution:**
- Wait 2-5 minutes for sync
- Verify enrollment token is valid
- Check device has internet connectivity
- Review device logs: `adb logcat | grep -i mdm`

```bash
# View device enrollment logs
adb logcat -s MDM ManagedProvisioning
```

### "Invalid Enrollment Token" Error

**Problem:** Device rejected enrollment token
**Solution:**
- Token expired (tokens last 30 days)
- Token format wrong - verify it matches exactly
- Generate a new token
- Ensure device has internet connectivity

### "Enterprise Not Found" Error

**Problem:** Enterprise ID doesn't exist
**Solution:**
1. Verify you created enterprise in Step 2
2. Check enterprise ID format: `enterprises/ABC123XYZ`
3. Confirm it says `ABC123XYZ` not just `ABC123XYZ`
4. Create new enterprise if needed

### Device Admin App Issues

**Problem:** Device Admin app not installing
**Solution:**
```bash
# Ensure device admin is properly configured
adb shell pm grant com.google.android.apps.enterprise.dmagent \
  android.permission.ACCESS_COURSE_LOCATION

# Check if app is installed
adb shell pm list packages | grep dmagent
```

---

## API Endpoints Reference

### Device Management

**Create Enrollment Token**
```
POST /devices/enroll
Body: { "policyName": "enterprises/ABC123XYZ/policies/default" }
```

**List Enrolled Devices**
```
GET /devices
```

### Command Management

**Issue Command to Device**
```
POST /devices/{deviceId}/command
Body: { commandType: "LOCK", ... }
```

### Policy Management

**Create/Update Policy**
```
POST /policies
Body: { policyName: "...", allowed_apps: [...] }
```

---

## Network Requirements

### For Local Testing

If device and server are on **same local network**:
1. Find your machine's IP: `hostname -I` or `ipconfig getifaddr en0`
2. Replace `localhost` with your IP in enrollment URL
3. Ensure firewall allows port 8080

```bash
# Example with your machine IP (192.168.1.100)
curl http://192.168.1.100:8080/devices \
  -H "Content-Type: application/json"
```

### For Remote/Production

1. Deploy backend to cloud (GCP, AWS, etc.)
2. Use domain name instead of IP
3. Enable HTTPS (required for production)
4. Configure firewall rules

---

## Next Steps

Once devices are enrolled:
1. **Set policies** - restrict apps, enforce encryption, etc.
2. **Send commands** - lock device, wipe data, install apps
3. **Monitor devices** - check compliance, battery, storage
4. **Handle lifecycle** - unenroll, retire devices

---

## Support

For issues with:
- **Google Cloud Setup**: https://cloud.google.com/docs/authentication
- **Android Management API**: https://developers.google.com/android/management
- **Backend App**: Check application logs: `tail -f /tmp/app.log`

---

**Last Updated:** April 5, 2026  
**Status:** Ready for Mobile Device Enrollment
