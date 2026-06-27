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

    @Value("${google.enterprise.id}")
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
