package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.CategorieProduit;
import java.util.UUID;
import java.time.OffsetDateTime;

public class CategorieProduitDto {

    private UUID idCategorie;
    private UUID idCategorieParent;
    private String nom;
    private String description;
    private String image;
    private Boolean estActive;
    private OffsetDateTime dateCreation;

    public CategorieProduitDto() {
    }

    public CategorieProduitDto(CategorieProduit entity) {
        this.idCategorie = entity.getIdCategorie();
        this.idCategorieParent = entity.getIdCategorieParent();
        this.nom = entity.getNom();
        this.description = entity.getDescription();
        this.image = entity.getImage();
        this.estActive = entity.getEstActive();
        this.dateCreation = entity.getDateCreation();
    }

    public UUID getIdCategorie() { return idCategorie; }
    public void setIdCategorie(UUID idCategorie) { this.idCategorie = idCategorie; }

    public UUID getIdCategorieParent() { return idCategorieParent; }
    public void setIdCategorieParent(UUID idCategorieParent) { this.idCategorieParent = idCategorieParent; }

    public String getNom() { return nom; }
    public void setNom(String nom) { this.nom = nom; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public String getImage() { return image; }
    public void setImage(String image) { this.image = image; }

    public Boolean getEstActive() { return estActive; }
    public void setEstActive(Boolean estActive) { this.estActive = estActive; }

    public OffsetDateTime getDateCreation() { return dateCreation; }
    public void setDateCreation(OffsetDateTime dateCreation) { this.dateCreation = dateCreation; }

}
