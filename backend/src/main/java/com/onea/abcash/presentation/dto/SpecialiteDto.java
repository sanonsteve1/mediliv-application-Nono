package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.Specialite;
import java.util.UUID;

public class SpecialiteDto {

    private UUID idSpecialite;
    private String nom;
    private String description;
    private Boolean estActive;

    public SpecialiteDto() {
    }

    public SpecialiteDto(Specialite entity) {
        this.idSpecialite = entity.getIdSpecialite();
        this.nom = entity.getNom();
        this.description = entity.getDescription();
        this.estActive = entity.getEstActive();
    }

    public UUID getIdSpecialite() { return idSpecialite; }
    public void setIdSpecialite(UUID idSpecialite) { this.idSpecialite = idSpecialite; }

    public String getNom() { return nom; }
    public void setNom(String nom) { this.nom = nom; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public Boolean getEstActive() { return estActive; }
    public void setEstActive(Boolean estActive) { this.estActive = estActive; }

}
