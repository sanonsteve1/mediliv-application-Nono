package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.Produit;
import java.util.UUID;
import java.time.OffsetDateTime;

public class ProduitDto {

    private UUID idProduit;
    private UUID idCategorie;
    private UUID idMarque;
    private String reference;
    private String codeBarres;
    private String nom;
    private String description;
    private String composition;
    private String conseilsUtilisation;
    private Long prixVente;
    private String unite;
    private String imagePrincipale;
    private Boolean estActif;
    private OffsetDateTime dateCreation;
    private OffsetDateTime dateModification;

    public ProduitDto() {
    }

    public ProduitDto(Produit entity) {
        this.idProduit = entity.getIdProduit();
        this.idCategorie = entity.getIdCategorie();
        this.idMarque = entity.getIdMarque();
        this.reference = entity.getReference();
        this.codeBarres = entity.getCodeBarres();
        this.nom = entity.getNom();
        this.description = entity.getDescription();
        this.composition = entity.getComposition();
        this.conseilsUtilisation = entity.getConseilsUtilisation();
        this.prixVente = entity.getPrixVente();
        this.unite = entity.getUnite();
        this.imagePrincipale = entity.getImagePrincipale();
        this.estActif = entity.getEstActif();
        this.dateCreation = entity.getDateCreation();
        this.dateModification = entity.getDateModification();
    }

    public UUID getIdProduit() { return idProduit; }
    public void setIdProduit(UUID idProduit) { this.idProduit = idProduit; }

    public UUID getIdCategorie() { return idCategorie; }
    public void setIdCategorie(UUID idCategorie) { this.idCategorie = idCategorie; }

    public UUID getIdMarque() { return idMarque; }
    public void setIdMarque(UUID idMarque) { this.idMarque = idMarque; }

    public String getReference() { return reference; }
    public void setReference(String reference) { this.reference = reference; }

    public String getCodeBarres() { return codeBarres; }
    public void setCodeBarres(String codeBarres) { this.codeBarres = codeBarres; }

    public String getNom() { return nom; }
    public void setNom(String nom) { this.nom = nom; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public String getComposition() { return composition; }
    public void setComposition(String composition) { this.composition = composition; }

    public String getConseilsUtilisation() { return conseilsUtilisation; }
    public void setConseilsUtilisation(String conseilsUtilisation) { this.conseilsUtilisation = conseilsUtilisation; }

    public Long getPrixVente() { return prixVente; }
    public void setPrixVente(Long prixVente) { this.prixVente = prixVente; }

    public String getUnite() { return unite; }
    public void setUnite(String unite) { this.unite = unite; }

    public String getImagePrincipale() { return imagePrincipale; }
    public void setImagePrincipale(String imagePrincipale) { this.imagePrincipale = imagePrincipale; }

    public Boolean getEstActif() { return estActif; }
    public void setEstActif(Boolean estActif) { this.estActif = estActif; }

    public OffsetDateTime getDateCreation() { return dateCreation; }
    public void setDateCreation(OffsetDateTime dateCreation) { this.dateCreation = dateCreation; }

    public OffsetDateTime getDateModification() { return dateModification; }
    public void setDateModification(OffsetDateTime dateModification) { this.dateModification = dateModification; }

}
