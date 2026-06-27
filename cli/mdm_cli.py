import requests
import sys
import argparse
import json

BASE_URL = "http://localhost:8080"
REQUEST_TIMEOUT_SECONDS = 10


def request_with_handling(method, url, payload=None):
    try:
        if method == "GET":
            return requests.get(url, timeout=REQUEST_TIMEOUT_SECONDS)
        return requests.post(url, json=payload, timeout=REQUEST_TIMEOUT_SECONDS)
    except requests.exceptions.RequestException as exc:
        print(f"Connection error: {exc}")
        print(f"Backend may be down. Verify server at {BASE_URL}.")
        sys.exit(1)

def enroll_device(policy_name):
    url = f"{BASE_URL}/devices/enroll"
    payload = {"policyName": policy_name}
    response = request_with_handling("POST", url, payload)
    if response.status_code == 200:
        print("Enrollment Token Created:")
        print(json.dumps(response.json(), indent=2))
    else:
        print(f"Error: {response.status_code} - {response.text}")

def list_devices():
    url = f"{BASE_URL}/devices"
    response = request_with_handling("GET", url)
    if response.status_code == 200:
        devices = response.json()
        if not devices:
            print("No devices found.")
        for device in devices:
            print(f"ID: {device.get('name')}, State: {device.get('state')}")
    else:
        print(f"Error: {response.status_code} - {response.text}")

def install_app(device_id, package_name):
    url = f"{BASE_URL}/devices/{device_id}/install"
    payload = {"packageName": package_name}
    response = request_with_handling("POST", url, payload)
    if response.status_code == 200:
        print(f"Install command sent to {device_id} for {package_name}")
    else:
        print(f"Error: {response.status_code} - {response.text}")

def notify_device(device_id, message):
    url = f"{BASE_URL}/devices/{device_id}/notify"
    payload = {"message": message}
    response = request_with_handling("POST", url, payload)
    if response.status_code == 200:
        print(f"Notification sent to {device_id}")
    else:
        print(f"Error: {response.status_code} - {response.text}")

def reboot_device(device_id):
    url = f"{BASE_URL}/devices/{device_id}/reboot"
    response = request_with_handling("POST", url)
    if response.status_code == 200:
        print(f"Reboot command sent to {device_id}")
    else:
        print(f"Error: {response.status_code} - {response.text}")

def main():
    parser = argparse.ArgumentParser(description="Android MDM CLI")
    subparsers = parser.add_subparsers(dest="command")

    # devices enroll <policy>
    enroll_parser = subparsers.add_parser("enroll", help="Enroll a new device")
    enroll_parser.add_argument("policy", help="Policy name to use for enrollment")

    # devices list
    list_parser = subparsers.add_parser("list", help="List all devices")

    # install <device_id> <package>
    install_parser = subparsers.add_parser("install", help="Install an app on a device")
    install_parser.add_argument("device_id", help="Target device ID")
    install_parser.add_argument("package", help="Package name to install")

    # notify <device_id> <message>
    notify_parser = subparsers.add_parser("notify", help="Send a notification to a device")
    notify_parser.add_argument("device_id", help="Target device ID")
    notify_parser.add_argument("message", help="Message to send")

    # reboot <device_id>
    reboot_parser = subparsers.add_parser("reboot", help="Reboot a device")
    reboot_parser.add_argument("device_id", help="Target device ID")

    args = parser.parse_args()

    if args.command == "enroll":
        enroll_device(args.policy)
    elif args.command == "list":
        list_devices()
    elif args.command == "install":
        install_app(args.device_id, args.package)
    elif args.command == "notify":
        notify_device(args.device_id, args.message)
    elif args.command == "reboot":
        reboot_device(args.device_id)
    else:
        parser.print_help()

if __name__ == "__main__":
    main()
