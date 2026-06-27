# Android MDM (Portfolio Project)

Production-style starter for Android Enterprise device management using:
- Spring Boot backend (Java 17+)
- Python CLI client
- Google Android Management API

## What This Project Demonstrates
- API-first backend integration with Google Android Management
- Device enrollment token generation
- Device listing and command dispatch (reboot, install app)
- Developer tooling and scripts for local testing

## Repository Structure
- `backend/` Spring Boot API service
- `cli/` Python command-line client
- `api-tests.http` quick request collection
- `test_android_api.py` standalone API auth/connectivity test
- `QUICK_START.md`, `SETUP_GUIDE.md`, `MOBILE_CONNECTION_GUIDE.md` setup docs

## Prerequisites
- Java 17+
- Maven 3.9+
- Python 3.10+
- Google Cloud project with Android Management API enabled

## Configuration
Use environment variables (recommended):

```bash
export GOOGLE_PROJECT_ID="your-project-id"
export GOOGLE_ENTERPRISE_ID="enterprises/your-enterprise-id"
export GOOGLE_CREDENTIALS_PATH="/absolute/path/to/service-account.json"
export SERVER_PORT=8080
```

Notes:
- Do not commit service account keys.
- `backend/src/main/resources/application.properties` supports env-based defaults.

## Run Locally
1. Backend
```bash
cd backend
mvn clean test
mvn spring-boot:run
```

2. CLI (new terminal)
```bash
cd ../cli
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
python3 mdm_cli.py list
```

## CLI Commands
```bash
python3 cli/mdm_cli.py enroll <policyName>
python3 cli/mdm_cli.py list
python3 cli/mdm_cli.py install <device_id> <package_name>
python3 cli/mdm_cli.py notify <device_id> "<message>"
python3 cli/mdm_cli.py reboot <device_id>
```

## API Endpoints
- `POST /devices/enroll`
- `GET /devices`
- `POST /devices/{id}/install`
- `POST /devices/{id}/notify`
- `POST /devices/{id}/reboot`

## Security and GitHub Readiness
- Secrets and build outputs are excluded via `.gitignore`.
- Keep credentials outside version control.
- Replace placeholder values before integration testing.

## Suggested GitHub Metadata
- Repo name: `android-mdm-springboot`
- Topics: `android-management`, `spring-boot`, `java`, `python-cli`, `mdm`, `google-cloud`
- Add screenshots or short demo video for job applications.
