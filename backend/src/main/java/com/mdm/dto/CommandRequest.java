package com.mdm.dto;

import lombok.Data;

@Data
public class CommandRequest {
    private String type;
    private String message;
    private String packageName;
}
