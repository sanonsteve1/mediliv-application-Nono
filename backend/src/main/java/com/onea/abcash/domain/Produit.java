package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@Table(name = "produit")
public class Produit {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_produit")
    private UUID idProduit;

    @Column(name = "id_categorie", nullable = false)
    private UUID idCategorie;

    @Column(name = "id_marque")
    private UUID idMarque;

    @Column(name = "reference", nullable = false)
    private String reference;

    @Column(name = "code_barres")
    private String codeBarres;

    @Column(name = "nom", nullable = false)
    private String nom;

    @Column(name = "description")
    private String description;

    @Column(name = "composition")
    private String composition;

    @Column(name = "conseils_utilisation")
    private String conseilsUtilisation;

    @Column(name = "prix_vente", nullable = false)
    private Long prixVente;

    @Column(name = "unite")
    private String unite;

    @Column(name = "image_principale")
    private String imagePrincipale;

    @Column(name = "est_actif", nullable = false)
    private Boolean estActif;

    @Column(name = "date_creation", nullable = false)
    private OffsetDateTime dateCreation;

    @Column(name = "date_modification", nullable = false)
    private OffsetDateTime dateModification;

    public Produit() {
    }

    public UUID getIdProduit() {
        return idProduit;
    }

    public void setIdProduit(UUID idProduit) {
        this.idProduit = idProduit;
    }

    public UUID getIdCategorie() {
        return idCategorie;
    }

    public void setIdCategorie(UUID idCategorie) {
        this.idCategorie = idCategorie;
    }

    public UUID getIdMarque() {
        return idMarque;
    }

    public void setIdMarque(UUID idMarque) {
        this.idMarque = idMarque;
    }

    public String getReference() {
        return reference;
    }

    public void setReference(String reference) {
        this.reference = reference;
    }

    public String getCodeBarres() {
        return codeBarres;
    }

    public void setCodeBarres(String codeBarres) {
        this.codeBarres = codeBarres;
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

    public String getComposition() {
        return composition;
    }

    public void setComposition(String composition) {
        this.composition = composition;
    }

    public String getConseilsUtilisation() {
        return conseilsUtilisation;
    }

    public void setConseilsUtilisation(String conseilsUtilisation) {
        this.conseilsUtilisation = conseilsUtilisation;
    }

    public Long getPrixVente() {
        return prixVente;
    }

    public void setPrixVente(Long prixVente) {
        this.prixVente = prixVente;
    }

    public String getUnite() {
        return unite;
    }

    public void setUnite(String unite) {
        this.unite = unite;
    }

    public String getImagePrincipale() {
        return imagePrincipale;
    }

    public void setImagePrincipale(String imagePrincipale) {
        this.imagePrincipale = imagePrincipale;
    }

    public Boolean getEstActif() {
        return estActif;
    }

    public void setEstActif(Boolean estActif) {
        this.estActif = estActif;
    }

    public OffsetDateTime getDateCreation() {
        return dateCreation;
    }

    public void setDateCreation(OffsetDateTime dateCreation) {
        this.dateCreation = dateCreation;
    }

    public OffsetDateTime getDateModification() {
        return dateModification;
    }

    public void setDateModification(OffsetDateTime dateModification) {
        this.dateModification = dateModification;
    }

}
