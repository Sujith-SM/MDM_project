#!/usr/bin/env python3
"""
Test script for Android Management API using service account credentials
"""

import json
import sys
import os
from google.oauth2 import service_account
from google.auth.transport.requests import Request
import requests

# Path to service account key
SERVICE_ACCOUNT_FILE = os.getenv('GOOGLE_CREDENTIALS_PATH', './service-account-key.json')
PROJECT_ID = os.getenv('GOOGLE_PROJECT_ID', 'REPLACE_ME')

# Required scopes for Android Management API
SCOPES = [
    'https://www.googleapis.com/auth/androidmanagement',
    'https://www.googleapis.com/auth/cloud-platform'
]

def test_android_management_api():
    """Test creating an enterprise in Android Management API"""
    
    print("=" * 60)
    print("Android Management API Test")
    print("=" * 60)
    print()
    
    try:
        # Load credentials from service account file
        print("1. Loading service account credentials...")
        credentials = service_account.Credentials.from_service_account_file(
            SERVICE_ACCOUNT_FILE,
            scopes=SCOPES
        )
        print("   ✓ Credentials loaded successfully")
        print()
        
        # Refresh credentials to get access token
        print("2. Refreshing credentials to obtain access token...")
        request = Request()
        credentials.refresh(request)
        print("   ✓ Access token obtained")
        print()
        
        # Prepare API request
        print("3. Making API request to create enterprise...")
        url = f"https://androidmanagement.googleapis.com/v1/enterprises?projectId={PROJECT_ID}"
        
        headers = {
            'Authorization': f'Bearer {credentials.token}',
            'Content-Type': 'application/json'
        }
        
        payload = {}
        
        # Send POST request
        response = requests.post(url, json=payload, headers=headers)
        
        print(f"   Status Code: {response.status_code}")
        print()
        
        # Parse and display response
        print("4. Response:")
        try:
            response_data = response.json()
            print(json.dumps(response_data, indent=2))
            
            if 'name' in response_data:
                print()
                print("   ✓ SUCCESS: Enterprise created")
                print(f"   Enterprise Name: {response_data['name']}")
                return True
            elif 'error' in response_data:
                error = response_data['error']
                print()
                print(f"   ✗ ERROR: {error.get('message', 'Unknown error')}")
                return False
        except Exception as e:
            print(f"   Error parsing response: {e}")
            print(f"   Raw response: {response.text}")
            return False
            
    except Exception as e:
        print(f"   ✗ ERROR: {e}")
        import traceback
        traceback.print_exc()
        return False

if __name__ == '__main__':
    success = test_android_management_api()
    print()
    print("=" * 60)
    sys.exit(0 if success else 1)
