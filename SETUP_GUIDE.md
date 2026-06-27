# Android MDM - Setup & Troubleshooting Guide

## Issue Resolution Summary

You were encountering a `403 PERMISSION_DENIED` error when trying to call the Android Management API. The error had two root causes:

1. **Insufficient Authentication Scopes** - The credentials weren't requesting the required scopes
2. **Missing Quota Project** - Even with proper authentication, ADC requires an explicit quota project

## What Was Fixed

### 1. Service Account Created ✓
```bash
# Service account created:
mdm-service@your-gcp-project-id.iam.gserviceaccount.com

# Key file location:
<path-to-service-account-key.json>

# Permissions granted:
- roles/androidmanagement.admin
```

### 2. Java Configuration Updated ✓
**File:** `backend/src/main/java/com/mdm/config/GoogleCredentialsConfig.java`

**Changes made:**
- Now uses Application Default Credentials (ADC) instead of hardcoded file path
- Added BOTH required scopes:
  - `https://www.googleapis.com/auth/androidmanagement`
  - `https://www.googleapis.com/auth/cloud-platform`
- Imports changed from `Collections.singleton()` to `Arrays.asList()`

**Before:**
```java
GoogleCredentials credentials = GoogleCredentials.fromStream(
        new ClassPathResource("service-account.json").getInputStream())
        .createScoped(Collections.singleton("https://www.googleapis.com/auth/androidmanagement"));
```

**After:**
```java
GoogleCredentials credentials = GoogleCredentials.getApplicationDefault()
        .createScoped(Arrays.asList(
            "https://www.googleapis.com/auth/androidmanagement",
            "https://www.googleapis.com/auth/cloud-platform"
        ));
```

### 3. Application Properties Updated ✓
**File:** `backend/src/main/resources/application.properties`

- Set `google.project.id=your-gcp-project-id`

## How to Use

### Option 1: Run with Service Account (Recommended for Production)

```bash
# Set ADC to use the service account
export GOOGLE_APPLICATION_CREDENTIALS=<path-to-service-account-key.json>

# Build the application
cd backend
mvn clean package

# Run the application
java -jar target/android-mdm-backend-0.0.1-SNAPSHOT.jar
```

### Option 2: Run with User Credentials (Development)

```bash
# Authenticate with user account
gcloud auth application-default login \
  --scopes=https://www.googleapis.com/auth/cloud-platform,https://www.googleapis.com/auth/androidmanagement

# Set quota project
gcloud auth application-default set-quota-project your-gcp-project-id

# Build and run
cd backend
mvn clean package
java -jar target/android-mdm-backend-0.0.1-SNAPSHOT.jar
```

## Testing the API

### Using curl with Service Account

```bash
# Set up credentials
export GOOGLE_APPLICATION_CREDENTIALS=<path-to-service-account-key.json>

# Get access token (using gcloud)
ACCESS_TOKEN=$(gcloud auth application-default print-access-token)

# Test enterprise creation
curl -X POST \
  -H "Authorization: Bearer $ACCESS_TOKEN" \
  -H "Content-Type: application/json" \
  "https://androidmanagement.googleapis.com/v1/enterprises?projectId=your-gcp-project-id" \
  -d '{}'
```

### Using Backend API Endpoints

Once the backend is running on `http://localhost:8080`:

```bash
# Create an enrollment token
curl -X POST http://localhost:8080/api/enrollment-token \
  -H "Content-Type: application/json" \
  -d '{"policyName": "enterprises/YOUR_ENTERPRISE_ID/policies/default"}'

# List devices
curl http://localhost:8080/api/devices

# Send command to device
curl -X POST http://localhost:8080/api/devices/DEVICE_ID/command \
  -H "Content-Type: application/json" \
  -d '{...command payload...}'
```

## Project Structure

```
android-mdm/
├── backend/                           # Java Spring Boot backend
│   ├── pom.xml                       # Maven configuration (updated)
│   └── src/main/java/com/mdm/
│       ├── config/
│       │   └── GoogleCredentialsConfig.java  # ✓ UPDATED
│       ├── controller/               # REST endpoints
│       ├── service/
│       │   └── AndroidManagementService.java # Uses the configured client
│       └── ...
├── cli/                              # Python CLI tools
├── service-account-key.json         # ✓ NEW - Service account credentials
└── README.md
```

## Troubleshooting

### Error: "Request had insufficient authentication scopes"
**Solution:** Ensure both scopes are included in `GoogleCredentialsConfig.java`:
- ✓ `https://www.googleapis.com/auth/androidmanagement`
- ✓ `https://www.googleapis.com/auth/cloud-platform`

### Error: "Local Application Default Credentials requires a quota project"
**Solution:** Ensure either:
1. Your service account key file is set via `GOOGLE_APPLICATION_CREDENTIALS` environment variable, OR
2. You run `gcloud auth application-default set-quota-project your-gcp-project-id`

### Error: "Service is disabled"
**Solution:** Enable the required APIs:
```bash
gcloud services enable androidmanagement.googleapis.com
gcloud services enable cloudresourcemanager.googleapis.com
```

### Error: "Compute Engine Metadata server unavailable"
**Solution:** This happens on non-GCP environments. Ensure `GOOGLE_APPLICATION_CREDENTIALS` points to your service account key file.

## Environment Variables

Set these in your shell or deployment environment:

```bash
# Required
export GOOGLE_APPLICATION_CREDENTIALS=<path-to-service-account-key.json>

# Optional - explicitly set project
export GCLOUD_PROJECT=your-gcp-project-id
```

## Next Steps

1. **Create an Enterprise:**
   - Create enterprise in Android Management API
   - Update `google.enterprise.id` in `application.properties`

2. **Create Enrollment Tokens:**
   - Use the `/api/enrollment-token` endpoint
   - Share tokens with devices for enrollment

3. **Manage Devices:**
   - List enrolled devices using `/api/devices`
   - Send commands to devices using `/api/devices/{id}/command`

## Files Modified

- ✓ `backend/src/main/java/com/mdm/config/GoogleCredentialsConfig.java` - Updated credentials configuration
- ✓ `backend/src/main/resources/application.properties` - Set project ID
- ✓ `service-account-key.json` - NEW service account key file
- ✓ `backend/pom.xml` - Already has correct dependencies

## Build Status

All builds successful:
- ✓ `mvn clean compile` - Code compiles without errors
- ✓ `mvn clean package -DskipTests` - JAR created successfully
- Application ready to deploy

---

**Last Updated:** 2026-04-05  
**Status:** Ready for testing
