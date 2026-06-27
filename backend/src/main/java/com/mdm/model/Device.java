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
