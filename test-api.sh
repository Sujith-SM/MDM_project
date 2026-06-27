#!/bin/bash

# Set up environment
export GOOGLE_APPLICATION_CREDENTIALS="<path-to-service-account-key.json>"
export PROJECT_ID="your-gcp-project-id"

echo "Testing Android Management API with service account..."
echo "=================================================="

# Get access token
echo "Getting access token..."
ACCESS_TOKEN=$(gcloud auth application-default print-access-token)

if [ -z "$ACCESS_TOKEN" ]; then
    echo "ERROR: Failed to get access token"
    exit 1
fi

echo "✓ Access token obtained"
echo ""

# Test 1: Create Enterprise (requires correct scopes)
echo "Test 1: Creating Enterprise..."
curl -s -X POST \
  -H "Authorization: Bearer $ACCESS_TOKEN" \
  -H "Content-Type: application/json" \
  "https://androidmanagement.googleapis.com/v1/enterprises?projectId=$PROJECT_ID" \
  -d '{}' | python3 -m json.tool > /tmp/create_enterprise_response.json

RESPONSE=$(cat /tmp/create_enterprise_response.json)
echo "$RESPONSE"
echo ""

# Check if enterprise creation was successful
if echo "$RESPONSE" | grep -q "\"name\""; then
    echo "✓ Enterprise creation successful!"
    ENTERPRISE_NAME=$(echo "$RESPONSE" | grep -o '"name": "[^"]*"' | cut -d'"' -f4)
    echo "Enterprise: $ENTERPRISE_NAME"
else
    echo "✗ Enterprise creation failed"
fi

echo ""
echo "=================================================="
echo "Test completed"
