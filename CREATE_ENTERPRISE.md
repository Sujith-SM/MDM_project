# IMPORTANT: Create Your Enterprise ID

## Quick Steps to Create an Enterprise:

### Option 1: Via Google Cloud Console (Recommended)

1. Visit: https://console.cloud.google.com/
2. Make sure you're in project: **your-gcp-project-id**
3. Search for and navigate to: **Android Management API**
4. Look for an option to create/configure an enterprise
5. Fill in your organization name
6. Accept the Terms of Service
7. Copy the Enterprise ID (format will be like: `enterprises/1a2b3c4d`)

### Option 2: Via Command Line

Run this command to list existing enterprises:

```bash
gcloud auth application-default login \
  --scopes=https://www.googleapis.com/auth/cloud-platform

curl -X GET \
  -H "Authorization: Bearer $(gcloud auth application-default print-access-token)" \
  "https://androidmanagement.googleapis.com/v1/enterprises" | python3 -m json.tool
```

If you see a list of enterprises, pick one from the list.

If no enterprises exist, create one:

```bash
curl -X POST \
  -H "Authorization: Bearer $(gcloud auth application-default print-access-token)" \
  -H "Content-Type: application/json" \
  "https://androidmanagement.googleapis.com/v1/enterprises?projectId=your-gcp-project-id" \
  -d '{}' | python3 -m json.tool
```

## Once You Have Enterprise ID:

Update this file:
```
<repo-root>/android-mdm/backend/src/main/resources/application.properties
```

Change:
```properties
google.enterprise.id=enterprises/MDM_DEMO_001
```

To your actual enterprise ID, e.g.:
```properties
google.enterprise.id=enterprises/1a2b3c4d5e6f
```

Then rebuild:
```bash
cd <repo-root>/android-mdm/backend
mvn clean package -DskipTests
```

And restart the server.
