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
