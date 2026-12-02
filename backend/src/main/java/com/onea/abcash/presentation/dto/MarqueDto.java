package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.Marque;
import java.util.UUID;
import java.time.OffsetDateTime;

public class MarqueDto {

    private UUID idMarque;
    private String nom;
    private String description;
    private String logo;
    private OffsetDateTime dateCreation;

    public MarqueDto() {
    }

    public MarqueDto(Marque entity) {
        this.idMarque = entity.getIdMarque();
        this.nom = entity.getNom();
        this.description = entity.getDescription();
        this.logo = entity.getLogo();
        this.dateCreation = entity.getDateCreation();
    }

    public UUID getIdMarque() { return idMarque; }
    public void setIdMarque(UUID idMarque) { this.idMarque = idMarque; }

    public String getNom() { return nom; }
    public void setNom(String nom) { this.nom = nom; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public String getLogo() { return logo; }
    public void setLogo(String logo) { this.logo = logo; }

    public OffsetDateTime getDateCreation() { return dateCreation; }
    public void setDateCreation(OffsetDateTime dateCreation) { this.dateCreation = dateCreation; }

}
