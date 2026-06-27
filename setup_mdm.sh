#!/bin/bash

# Android MDM System Scaffold Generator
# This script generates the complete project scaffold.

PROJECT_NAME="android-mdm"
BASE_DIR=$(pwd)/$PROJECT_NAME

echo "🚀 Starting scaffold generation for $PROJECT_NAME..."

# 1. Create Folder Structure
mkdir -p "$BASE_DIR/backend/src/main/java/com/mdm/controller"
mkdir -p "$BASE_DIR/backend/src/main/java/com/mdm/service"
mkdir -p "$BASE_DIR/backend/src/main/java/com/mdm/model"
mkdir -p "$BASE_DIR/backend/src/main/java/com/mdm/dto"
mkdir -p "$BASE_DIR/backend/src/main/java/com/mdm/config"
mkdir -p "$BASE_DIR/backend/src/main/resources"
mkdir -p "$BASE_DIR/cli"
mkdir -p "$BASE_DIR/.vscode"

# 2. Generate Backend Files

# pom.xml
cat <<EOF > "$BASE_DIR/backend/pom.xml"
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
    xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.1.5</version>
        <relativePath/>
    </parent>
    <groupId>com.mdm</groupId>
    <artifactId>android-mdm-backend</artifactId>
    <version>0.0.1-SNAPSHOT</version>
    <name>android-mdm-backend</name>
    <description>Android MDM Backend Service</description>
    <properties>
        <java.version>21</java.version>
    </properties>
    <dependencies>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-web</artifactId>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-data-jpa</artifactId>
        </dependency>
        <dependency>
            <groupId>com.h2database</groupId>
            <artifactId>h2</artifactId>
            <scope>runtime</scope>
        </dependency>
        <dependency>
            <groupId>com.google.apis</groupId>
            <artifactId>google-api-services-androidmanagement</artifactId>
            <version>v1-rev20240924-2.0.0</version>
        </dependency>
        <dependency>
            <groupId>com.google.auth</groupId>
            <artifactId>google-auth-library-oauth2-http</artifactId>
            <version>1.15.0</version>
        </dependency>
        <dependency>
            <groupId>org.projectlombok</groupId>
            <artifactId>lombok</artifactId>
            <optional>true</optional>
        </dependency>
        <dependency>
            <groupId>org.springframework.boot</groupId>
            <artifactId>spring-boot-starter-test</artifactId>
            <scope>test</scope>
        </dependency>
    </dependencies>
    <build>
        <plugins>
            <plugin>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-maven-plugin</artifactId>
                <configuration>
                    <excludes>
                        <exclude>
                            <groupId>org.projectlombok</groupId>
                            <artifactId>lombok</artifactId>
                        </exclude>
                    </excludes>
                </configuration>
            </plugin>
        </plugins>
    </build>
</project>
EOF

# MdmApplication.java
cat <<EOF > "$BASE_DIR/backend/src/main/java/com/mdm/MdmApplication.java"
package com.mdm;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class MdmApplication {
    public static void main(String[] args) {
        SpringApplication.run(MdmApplication.class, args);
    }
}
EOF

# Models
cat <<EOF > "$BASE_DIR/backend/src/main/java/com/mdm/model/Device.java"
package com.mdm.model;

import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import lombok.Data;

@Entity
@Data
public class Device {
    @Id
    private String id;
    private String name;
    private String state;
    private String policyName;
}
EOF

cat <<EOF > "$BASE_DIR/backend/src/main/java/com/mdm/model/Policy.java"
package com.mdm.model;

import lombok.Data;

@Data
public class Policy {
    private String name;
    private String description;
}
EOF

cat <<EOF > "$BASE_DIR/backend/src/main/java/com/mdm/model/EnrollmentToken.java"
package com.mdm.model;

import lombok.Data;

@Data
public class EnrollmentToken {
    private String value;
    private String qrCode;
}
EOF

# DTOs
cat <<EOF > "$BASE_DIR/backend/src/main/java/com/mdm/dto/DeviceRequest.java"
package com.mdm.dto;

import lombok.Data;

@Data
public class DeviceRequest {
    private String policyName;
}
EOF

cat <<EOF > "$BASE_DIR/backend/src/main/java/com/mdm/dto/CommandRequest.java"
package com.mdm.dto;

import lombok.Data;

@Data
public class CommandRequest {
    private String type;
    private String message;
    private String packageName;
}
EOF

# Config
cat <<EOF > "$BASE_DIR/backend/src/main/java/com/mdm/config/GoogleCredentialsConfig.java"
package com.mdm.config;

import com.google.api.client.googleapis.javanet.GoogleNetHttpTransport;
import com.google.api.client.json.gson.GsonFactory;
import com.google.api.services.androidmanagement.v1.AndroidManagement;
import com.google.auth.http.HttpCredentialsAdapter;
import com.google.auth.oauth2.GoogleCredentials;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.io.ClassPathResource;

import java.io.IOException;
import java.security.GeneralSecurityException;
import java.util.Collections;

@Configuration
public class GoogleCredentialsConfig {

    @Value("\${google.enterprise.id}")
    private String enterpriseId;

    @Value("\${google.project.id}")
    private String projectId;

    @Bean
    public AndroidManagement androidManagement() throws IOException, GeneralSecurityException {
        GoogleCredentials credentials = GoogleCredentials.fromStream(
                new ClassPathResource("service-account.json").getInputStream())
                .createScoped(Collections.singleton("https://www.googleapis.com/auth/androidmanagement"));

        return new AndroidManagement.Builder(
                GoogleNetHttpTransport.newTrustedTransport(),
                GsonFactory.getDefaultInstance(),
                new HttpCredentialsAdapter(credentials))
                .setApplicationName("Android MDM")
                .build();
    }
}
EOF

# Services
cat <<EOF > "$BASE_DIR/backend/src/main/java/com/mdm/service/AndroidManagementService.java"
package com.mdm.service;

import com.google.api.services.androidmanagement.v1.AndroidManagement;
import com.google.api.services.androidmanagement.v1.model.Command;
import com.google.api.services.androidmanagement.v1.model.EnrollmentToken;
import com.google.api.services.androidmanagement.v1.model.ListDevicesResponse;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.io.IOException;

@Service
public class AndroidManagementService {

    @Autowired
    private AndroidManagement androidManagement;

    @Value("\${google.enterprise.id}")
    private String enterpriseId;

    public EnrollmentToken createEnrollmentToken(String policyName) throws IOException {
        String parent = "enterprises/" + enterpriseId;
        EnrollmentToken token = new EnrollmentToken().setPolicyName(policyName);
        return androidManagement.enterprises().enrollmentTokens().create(parent, token).execute();
    }

    public ListDevicesResponse listDevices() throws IOException {
        String parent = "enterprises/" + enterpriseId;
        return androidManagement.enterprises().devices().list(parent).execute();
    }

    public void sendCommand(String deviceId, Command command) throws IOException {
        String name = "enterprises/" + enterpriseId + "/devices/" + deviceId;
        androidManagement.enterprises().devices().issueCommand(name, command).execute();
    }
}
EOF

cat <<EOF > "$BASE_DIR/backend/src/main/java/com/mdm/service/DeviceService.java"
package com.mdm.service;

import com.google.api.services.androidmanagement.v1.model.Device;
import com.google.api.services.androidmanagement.v1.model.ListDevicesResponse;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.io.IOException;
import java.util.List;

@Service
public class DeviceService {

    @Autowired
    private AndroidManagementService androidManagementService;

    public List<Device> getAllDevices() throws IOException {
        ListDevicesResponse response = androidManagementService.listDevices();
        return response.getDevices();
    }
}
EOF

# Controllers
cat <<EOF > "$BASE_DIR/backend/src/main/java/com/mdm/controller/DeviceController.java"
package com.mdm.controller;

import com.google.api.services.androidmanagement.v1.model.Device;
import com.google.api.services.androidmanagement.v1.model.EnrollmentToken;
import com.mdm.dto.DeviceRequest;
import com.mdm.service.AndroidManagementService;
import com.mdm.service.DeviceService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.io.IOException;
import java.util.List;

@RestController
@RequestMapping("/devices")
public class DeviceController {

    @Autowired
    private AndroidManagementService androidManagementService;

    @Autowired
    private DeviceService deviceService;

    @PostMapping("/enroll")
    public EnrollmentToken enroll(@RequestBody DeviceRequest request) throws IOException {
        return androidManagementService.createEnrollmentToken(request.getPolicyName());
    }

    @GetMapping
    public List<Device> listDevices() throws IOException {
        return deviceService.getAllDevices();
    }
}
EOF

cat <<EOF > "$BASE_DIR/backend/src/main/java/com/mdm/controller/PolicyController.java"
package com.mdm.controller;

import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/policies")
public class PolicyController {
    // Implement policy management logic here
}
EOF

cat <<EOF > "$BASE_DIR/backend/src/main/java/com/mdm/controller/CommandController.java"
package com.mdm.controller;

import com.google.api.services.androidmanagement.v1.model.Command;
import com.mdm.dto.CommandRequest;
import com.mdm.service.AndroidManagementService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.io.IOException;

@RestController
@RequestMapping("/devices/{id}")
public class CommandController {

    @Autowired
    private AndroidManagementService androidManagementService;

    @PostMapping("/install")
    public void installApp(@PathVariable String id, @RequestBody CommandRequest request) throws IOException {
        Command command = new Command()
                .setType("INSTALL_APP")
                .setUserName(request.getPackageName()); // Simplified for example
        androidManagementService.sendCommand(id, command);
    }

    @PostMapping("/notify")
    public void notifyDevice(@PathVariable String id, @RequestBody CommandRequest request) throws IOException {
        // Notification logic via command or Firebase
    }

    @PostMapping("/reboot")
    public void reboot(@PathVariable String id) throws IOException {
        Command command = new Command().setType("REBOOT");
        androidManagementService.sendCommand(id, command);
    }
}
EOF

# application.properties
cat <<EOF > "$BASE_DIR/backend/src/main/resources/application.properties"
spring.application.name=android-mdm-backend
google.enterprise.id=REPLACE_ME
google.project.id=REPLACE_ME
server.port=8080
spring.h2.console.enabled=true
spring.datasource.url=jdbc:h2:mem:mdm
EOF

# service-account.json (placeholder)
cat <<EOF > "$BASE_DIR/backend/src/main/resources/service-account.json"
{
  "comment": "REPLACE ME WITH REAL GCP SERVICE ACCOUNT JSON",
  "type": "service_account",
  "project_id": "REPLACE_ME"
}
EOF

# 3. Generate CLI Files

# requirements.txt
cat <<EOF > "$BASE_DIR/cli/requirements.txt"
requests
EOF

# mdm_cli.py
cat <<EOF > "$BASE_DIR/cli/mdm_cli.py"
import requests
import sys
import argparse
import json

BASE_URL = "http://localhost:8080"

def enroll_device(policy_name):
    url = f"{BASE_URL}/devices/enroll"
    payload = {"policyName": policy_name}
    response = requests.post(url, json=payload)
    if response.status_code == 200:
        print("Enrollment Token Created:")
        print(json.dumps(response.json(), indent=2))
    else:
        print(f"Error: {response.status_code} - {response.text}")

def list_devices():
    url = f"{BASE_URL}/devices"
    response = requests.get(url)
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
    response = requests.post(url, json=payload)
    if response.status_code == 200:
        print(f"Install command sent to {device_id} for {package_name}")
    else:
        print(f"Error: {response.status_code} - {response.text}")

def notify_device(device_id, message):
    url = f"{BASE_URL}/devices/{device_id}/notify"
    payload = {"message": message}
    response = requests.post(url, json=payload)
    if response.status_code == 200:
        print(f"Notification sent to {device_id}")
    else:
        print(f"Error: {response.status_code} - {response.text}")

def reboot_device(device_id):
    url = f"{BASE_URL}/devices/{device_id}/reboot"
    response = requests.post(url)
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
EOF

# 4. Generate VS Code Configuration

# launch.json
cat <<EOF > "$BASE_DIR/.vscode/launch.json"
{
    "version": "0.2.0",
    "configurations": [
        {
            "type": "java",
            "name": "Spring Boot - MdmApplication",
            "request": "launch",
            "mainClass": "com.mdm.MdmApplication",
            "projectName": "android-mdm-backend",
            "cwd": "\${workspaceFolder}/backend"
        }
    ]
}
EOF

# tasks.json
cat <<EOF > "$BASE_DIR/.vscode/tasks.json"
{
    "version": "2.0.0",
    "tasks": [
        {
            "label": "Run MDM CLI List",
            "type": "shell",
            "command": "python3 cli/mdm_cli.py list",
            "group": "none"
        },
        {
            "label": "Maven Build",
            "type": "shell",
            "command": "mvn clean install",
            "options": {
                "cwd": "\${workspaceFolder}/backend"
            },
            "group": "build"
        }
    ]
}
EOF

# settings.json
cat <<EOF > "$BASE_DIR/.vscode/settings.json"
{
    "java.configuration.updateBuildConfiguration": "interactive",
    "python.defaultInterpreterPath": "cli/venv/bin/python"
}
EOF

# extensions.json
cat <<EOF > "$BASE_DIR/.vscode/extensions.json"
{
    "recommendations": [
        "vscjava.vscode-java-pack",
        "vmware.vscode-spring-boot-dashboard",
        "ms-python.python",
        "humao.rest-client"
    ]
}
EOF

# .code-workspace
cat <<EOF > "$BASE_DIR/android-mdm.code-workspace"
{
	"folders": [
		{
			"path": "."
		}
	],
	"settings": {}
}
EOF

# 5. API Tests and README

# api-tests.http
cat <<EOF > "$BASE_DIR/api-tests.http"
### Enroll Device
POST http://localhost:8080/devices/enroll
Content-Type: application/json

{
  "policyName": "default-policy"
}

### List Devices
GET http://localhost:8080/devices

### Reboot Device
POST http://localhost:8080/devices/device123/reboot

### Install App
POST http://localhost:8080/devices/device123/install
Content-Type: application/json

{
  "packageName": "com.google.android.apps.maps"
}
EOF

# README.md
cat <<EOF > "$BASE_DIR/README.md"
# Android MDM System

This project is a scaffold for an Android Mobile Device Management (MDM) system using the Google Android Management API.

## Components

- **Backend**: Spring Boot application in Java.
- **CLI**: Python command-line interface for interacting with the backend.

## Setup Instructions

1. **Google Cloud Platform Configuration**:
   - Create a project on GCP.
   - Enable the **Android Management API**.
   - Create a **Service Account** and download the JSON key.
   - Place the key in \`backend/src/main/resources/service-account.json\`.
   - Update \`google.enterprise.id\` and \`google.project.id\` in \`backend/src/main/resources/application.properties\`.

2. **Backend Setup**:
   - Navigate to \`backend/\`.
   - Run \`mvn clean install\` to build the project.
   - Run the application: \`mvn spring-boot:run\`.

3. **CLI Setup**:
   - Navigate to \`cli/\`.
   - Create a virtual environment: \`python3 -m venv venv\`.
   - Activate it: \`source venv/bin/python\` (or appropriate for your OS).
   - Install dependencies: \`pip install -r requirements.txt\`.

## Usage

Use the CLI to interact with the system:
\`\`\`bash
python cli/mdm_cli.py list
python cli/mdm_cli.py enroll default-policy
\`\`\`

## VS Code
Open the \`android-mdm.code-workspace\` file to get started with the recommended configuration.
EOF

# 6. Finalize Setup

echo "📦 Setting up Python virtual environment..."
cd "$BASE_DIR/cli"
python3 -m venv venv
./venv/bin/pip install -r requirements.txt
cd "$BASE_DIR"

echo "🔨 Attempting Maven build (requires 'mvn' in PATH)..."
if command -v mvn &> /dev/null
then
    cd "$BASE_DIR/backend"
    mvn clean install -DskipTests
    cd "$BASE_DIR"
else
    echo "⚠️  Maven ('mvn') not found. Skipping build. Please install Maven and run 'mvn clean install' manually in the backend folder."
fi

echo "✅ Scaffold generation complete!"
echo "📍 Project located at: $BASE_DIR"
echo "👉 Run 'cd $PROJECT_NAME' to start."
