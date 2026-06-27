#!/bin/bash
# MDM Mobile Device Connection - Quick Start Script
# This script guides you through the entire enrollment process

set -e

PROJECT_ID="your-gcp-project-id"
SERVICE_ACCOUNT_KEY="<path-to-service-account-key.json>"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_DIR="$SCRIPT_DIR/backend"
APP_PORT=8080

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Helper functions
print_header() {
    echo -e "\n${BLUE}═══════════════════════════════════════════════════════${NC}"
    echo -e "${BLUE}  $1${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════${NC}\n"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_info() {
    echo -e "${YELLOW}ℹ $1${NC}"
}

# Step 1: Check prerequisites
print_header "Step 1: Checking Prerequisites"

if [ ! -f "$SERVICE_ACCOUNT_KEY" ]; then
    print_error "Service account key not found at $SERVICE_ACCOUNT_KEY"
    exit 1
fi
print_success "Service account key found"

if ! command -v java &> /dev/null; then
    print_error "Java is not installed"
    exit 1
fi
print_success "Java is installed"

if [ ! -f "$BACKEND_DIR/target/android-mdm-backend-0.0.1-SNAPSHOT.jar" ]; then
    print_error "JAR file not found. Please build first: mvn clean package -DskipTests"
    exit 1
fi
print_success "JAR file found"

# Step 2: Check if server is already running
print_header "Step 2: Checking if Server is Already Running"

if netstat -tuln 2>/dev/null | grep -q ":$APP_PORT "; then
    print_info "Server is already running on port $APP_PORT"
    read -p "Do you want to restart it? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        pkill -f "java -jar" || true
        sleep 2
    else
        SKIP_START=true
    fi
else
    print_info "Server is not running. Will start it now."
fi

# Step 3: Start the server
if [ "$SKIP_START" != "true" ]; then
    print_header "Step 3: Starting Backend Server"
    
    export GOOGLE_APPLICATION_CREDENTIALS=$SERVICE_ACCOUNT_KEY
    
    cd "$BACKEND_DIR"
    
    # Check if JAR exists
    if [ ! -f "target/android-mdm-backend-0.0.1-SNAPSHOT.jar" ]; then
        print_error "JAR not found. Building..."
        mvn clean package -DskipTests
    fi
    
    print_info "Starting application..."
    java -Dlogging.level.root=WARN -jar target/android-mdm-backend-0.0.1-SNAPSHOT.jar > /tmp/mdm-backend.log 2>&1 &
    SERVER_PID=$!
    print_success "Server started (PID: $SERVER_PID)"
    
    # Wait for server to be ready
    print_info "Waiting for server to start..."
    for i in {1..30}; do
        if curl -s http://localhost:$APP_PORT/actuator/health > /dev/null 2>&1; then
            print_success "Server is ready!"
            break
        fi
        echo -n "."
        sleep 1
    done
    echo
fi

# Step 4: Check enterprise ID
print_header "Step 4: Enterprise Configuration"

CURRENT_ENTERPRISE=$(grep "google.enterprise.id=" "$BACKEND_DIR/src/main/resources/application.properties" | cut -d'=' -f2)

if [ "$CURRENT_ENTERPRISE" = "REPLACE_ME" ] || [ -z "$CURRENT_ENTERPRISE" ]; then
    print_error "Enterprise ID not configured!"
    echo
    echo "You need to:"
    echo "1. Create an enterprise in Google Cloud Console"
    echo "2. Get the enterprise ID (format: enterprises/ABC123XYZ)"
    echo "3. Update application.properties with your enterprise ID"
    echo
    print_info "Visit: https://console.cloud.google.com/"
    echo "Then come back and run this script again."
    exit 1
else
    print_success "Enterprise configured: $CURRENT_ENTERPRISE"
fi

# Step 5: Generate enrollment token
print_header "Step 5: Generating Enrollment Token"

print_info "Creating enrollment token for your enterprise..."
POLICY_NAME="${CURRENT_ENTERPRISE}/policies/default"

RESPONSE=$(curl -s -X POST http://localhost:$APP_PORT/devices/enroll \
  -H "Content-Type: application/json" \
  -d "{\"policyName\": \"$POLICY_NAME\"}")

TOKEN=$(echo "$RESPONSE" | grep -o '"token":"[^"]*"' | cut -d'"' -f4)

if [ -z "$TOKEN" ]; then
    print_error "Failed to generate enrollment token"
    echo "Response: $RESPONSE"
    exit 1
fi

print_success "Enrollment token generated!"
echo
echo -e "${GREEN}════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}ENROLLMENT TOKEN:${NC}"
echo -e "${YELLOW}$TOKEN${NC}"
echo -e "${GREEN}════════════════════════════════════════════════════════${NC}"
echo

# Step 6: Display enrollment instructions
print_header "Step 6: Mobile Device Enrollment Instructions"

cat << 'EOF'
Now you need to enroll your mobile device. Choose your device type:

┌─ OPTION A: Physical Android Device ─────────────────────────────────┐
│                                                                      │
│ 1. On your phone, go to: Settings → Accounts                       │
│ 2. Tap "Add Account" → Google                                       │
│ 3. Follow Google sign-in process                                    │
│ 4. Once signed in, your device may prompt for MDM enrollment       │
│ 5. Or manually trigger enrollment by visiting:                      │
│    http://localhost:8080/enrollment?token=<TOKEN>                  │
│                                                                      │
│ Note: Device must be on the same network as this machine            │
│       or you need to use your public server IP                      │
│                                                                      │
└──────────────────────────────────────────────────────────────────────┘

┌─ OPTION B: Android Emulator ────────────────────────────────────────┐
│                                                                      │
│ 1. Start Android emulator:                                          │
│    emulator -avd Pixel_5_API_30                                    │
│                                                                      │
│ 2. In another terminal, use adb to enroll:                         │
│    adb shell am broadcast \                                         │
│      -a com.android.managedprovisioning.ACTION_PROVISION_MANAGED_DEVICE \                  │
│      -e 'provision.token.extra' '<TOKEN>'                          │
│                                                                      │
│ 3. Or create a provisioning file and push it:                      │
│    adb push provisioning.xml /sdcard/                              │
│                                                                      │
└──────────────────────────────────────────────────────────────────────┘

┌─ OPTION C: Manual Enrollment via Google Cloud ───────────────────────┐
│                                                                      │
│ 1. Visit Google Cloud Console:                                      │
│    https://console.cloud.google.com/                               │
│                                                                      │
│ 2. Go to Android Management API → Devices                          │
│                                                                      │
│ 3. Manual enrollment with token:                                    │
│    gcloud installs... (see MOBILE_CONNECTION_GUIDE.md)            │
│                                                                      │
└──────────────────────────────────────────────────────────────────────┘

EOF

# Step 7: Wait and check for enrolled devices
print_header "Step 7: Checking for Enrolled Devices"

echo "Checking for enrolled devices (this may take a few moments)..."
echo

DEVICES=$(curl -s -X GET http://localhost:$APP_PORT/devices \
  -H "Content-Type: application/json")

DEVICE_COUNT=$(echo "$DEVICES" | grep -c '"name"' || true)

if [ "$DEVICE_COUNT" -gt 0 ]; then
    print_success "Found $DEVICE_COUNT enrolled device(s)!"
    echo
    echo "$DEVICES" | python3 -m json.tool 2>/dev/null || echo "$DEVICES"
else
    print_info "No devices enrolled yet"
    echo "Once your device completes enrollment, it will appear here."
    echo
    echo "Check device enrollment logs with:"
    echo "  adb logcat | grep -i mdm"
fi

# Step 8: Display summary
print_header "Setup Complete!"

cat << EOF

Your MDM Backend is running and ready for enrollment!

📋 Summary:
  • Backend Server: http://localhost:8080
  • Enterprise ID: $CURRENT_ENTERPRISE
  • Enrollment Token: $TOKEN
  • Database: H2 (in-memory at http://localhost:8080/h2-console)

🔗 Useful URLs:
  • Health Check: http://localhost:8080/actuator/health
  • List Devices: http://localhost:8080/devices
  • H2 Console: http://localhost:8080/h2-console

📚 Documentation:
  • Full Guide: MOBILE_CONNECTION_GUIDE.md
  • API Reference: See controller files in backend/src/main

🛠️  Troubleshooting:
  • Check logs: tail -f /tmp/mdm-backend.log
  • Verify connectivity: curl http://localhost:8080/actuator/health
  • Device logs: adb logcat | grep -i mdm

👤 Next Steps:
  1. Enroll your mobile device (see options above)
  2. Wait 2-5 minutes for device to appear in list
  3. Set policies and send commands to enrolled devices
  4. Monitor device compliance and status

Need help? See MOBILE_CONNECTION_GUIDE.md for detailed instructions.

EOF

echo -e "${GREEN}✓ Everything is set up and ready!${NC}"
echo
