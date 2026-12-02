package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.UtilisateurRole;
import java.util.UUID;
import java.time.OffsetDateTime;

public class UtilisateurRoleDto {

    private UUID idUtilisateur;
    private UUID idRole;
    private OffsetDateTime dateAttribution;

    public UtilisateurRoleDto() {
    }

    public UtilisateurRoleDto(UtilisateurRole entity) {
        this.idUtilisateur = entity.getIdUtilisateur();
        this.idRole = entity.getIdRole();
        this.dateAttribution = entity.getDateAttribution();
    }

    public UUID getIdUtilisateur() { return idUtilisateur; }
    public void setIdUtilisateur(UUID idUtilisateur) { this.idUtilisateur = idUtilisateur; }

    public UUID getIdRole() { return idRole; }
    public void setIdRole(UUID idRole) { this.idRole = idRole; }

    public OffsetDateTime getDateAttribution() { return dateAttribution; }
    public void setDateAttribution(OffsetDateTime dateAttribution) { this.dateAttribution = dateAttribution; }

}
