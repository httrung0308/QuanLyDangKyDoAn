package com.doan.backend.common.enums;

import jakarta.persistence.AttributeConverter;
import jakarta.persistence.Converter;

/**
 * Maps Role enum ↔ lowercase DB string to match CHECK constraint
 * defined in V1__init_users.sql (role IN ('student','lecturer','admin')).
 */
@Converter(autoApply = true)
public class RoleConverter implements AttributeConverter<Role, String> {

    @Override
    public String convertToDatabaseColumn(Role role) {
        return role == null ? null : role.claimValue();
    }

    @Override
    public Role convertToEntityAttribute(String dbValue) {
        return dbValue == null ? null : Role.fromClaim(dbValue);
    }
}
