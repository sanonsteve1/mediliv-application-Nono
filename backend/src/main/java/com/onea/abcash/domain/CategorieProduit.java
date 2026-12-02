package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@Table(name = "categorie_produit")
public class CategorieProduit {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_categorie")
    private UUID idCategorie;

    @Column(name = "id_categorie_parent")
    private UUID idCategorieParent;

    @Column(name = "nom", nullable = false)
    private String nom;

    @Column(name = "description")
    private String description;

    @Column(name = "image")
    private String image;

    @Column(name = "est_active", nullable = false)
    private Boolean estActive;

    @Column(name = "date_creation", nullable = false)
    private OffsetDateTime dateCreation;

    public CategorieProduit() {
    }

    public UUID getIdCategorie() {
        return idCategorie;
    }

    public void setIdCategorie(UUID idCategorie) {
        this.idCategorie = idCategorie;
    }

    public UUID getIdCategorieParent() {
        return idCategorieParent;
    }

    public void setIdCategorieParent(UUID idCategorieParent) {
        this.idCategorieParent = idCategorieParent;
    }

    public String getNom() {
        return nom;
    }

    public void setNom(String nom) {
        this.nom = nom;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getImage() {
        return image;
    }

    public void setImage(String image) {
        this.image = image;
    }

    public Boolean getEstActive() {
        return estActive;
    }

    public void setEstActive(Boolean estActive) {
        this.estActive = estActive;
    }

    public OffsetDateTime getDateCreation() {
        return dateCreation;
    }

    public void setDateCreation(OffsetDateTime dateCreation) {
        this.dateCreation = dateCreation;
    }

}
