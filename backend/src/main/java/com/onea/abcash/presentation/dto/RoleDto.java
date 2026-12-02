package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.Role;
import java.util.UUID;

public class RoleDto {

    private UUID idRole;
    private String nomRole;
    private String description;

    public RoleDto() {
    }

    public RoleDto(Role entity) {
        this.idRole = entity.getIdRole();
        this.nomRole = entity.getNomRole();
        this.description = entity.getDescription();
    }

    public UUID getIdRole() { return idRole; }
    public void setIdRole(UUID idRole) { this.idRole = idRole; }

    public String getNomRole() { return nomRole; }
    public void setNomRole(String nomRole) { this.nomRole = nomRole; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

}
