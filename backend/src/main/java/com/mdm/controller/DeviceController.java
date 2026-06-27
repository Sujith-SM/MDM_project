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
