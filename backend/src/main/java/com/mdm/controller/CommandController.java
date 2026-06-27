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
                .setType("INSTALL_APPLICATION")
                .set("packageName", request.getPackageName());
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
