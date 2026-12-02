package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.ProgrammeFidelite;
import java.util.UUID;
import java.time.OffsetDateTime;

public class ProgrammeFideliteDto {

    private UUID idProgrammeFidelite;
    private String nom;
    private String description;
    private Boolean estActif;
    private OffsetDateTime dateCreation;
    private OffsetDateTime dateModification;

    public ProgrammeFideliteDto() {
    }

    public ProgrammeFideliteDto(ProgrammeFidelite entity) {
        this.idProgrammeFidelite = entity.getIdProgrammeFidelite();
        this.nom = entity.getNom();
        this.description = entity.getDescription();
        this.estActif = entity.getEstActif();
        this.dateCreation = entity.getDateCreation();
        this.dateModification = entity.getDateModification();
    }

    public UUID getIdProgrammeFidelite() { return idProgrammeFidelite; }
    public void setIdProgrammeFidelite(UUID idProgrammeFidelite) { this.idProgrammeFidelite = idProgrammeFidelite; }

    public String getNom() { return nom; }
    public void setNom(String nom) { this.nom = nom; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public Boolean getEstActif() { return estActif; }
    public void setEstActif(Boolean estActif) { this.estActif = estActif; }

    public OffsetDateTime getDateCreation() { return dateCreation; }
    public void setDateCreation(OffsetDateTime dateCreation) { this.dateCreation = dateCreation; }

    public OffsetDateTime getDateModification() { return dateModification; }
    public void setDateModification(OffsetDateTime dateModification) { this.dateModification = dateModification; }

}
