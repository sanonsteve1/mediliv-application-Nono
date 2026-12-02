package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;

@Entity
@Access(AccessType.FIELD)
@Table(name = "ligne_commande")
public class LigneCommande {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_ligne_commande")
    private UUID idLigneCommande;

    @Column(name = "id_commande", nullable = false)
    private UUID idCommande;

    @Column(name = "id_produit", nullable = false)
    private UUID idProduit;

    @Column(name = "designation_produit", nullable = false)
    private String designationProduit;

    @Column(name = "quantite", nullable = false)
    private Integer quantite;

    @Column(name = "prix_unitaire", nullable = false)
    private Long prixUnitaire;

    @Column(name = "montant_ligne", nullable = false)
    private Long montantLigne;

    public LigneCommande() {
    }

    public UUID getIdLigneCommande() {
        return idLigneCommande;
    }

    public void setIdLigneCommande(UUID idLigneCommande) {
        this.idLigneCommande = idLigneCommande;
    }

    public UUID getIdCommande() {
        return idCommande;
    }

    public void setIdCommande(UUID idCommande) {
        this.idCommande = idCommande;
    }

    public UUID getIdProduit() {
        return idProduit;
    }

    public void setIdProduit(UUID idProduit) {
        this.idProduit = idProduit;
    }

    public String getDesignationProduit() {
        return designationProduit;
    }

    public void setDesignationProduit(String designationProduit) {
        this.designationProduit = designationProduit;
    }

    public Integer getQuantite() {
        return quantite;
    }

    public void setQuantite(Integer quantite) {
        this.quantite = quantite;
    }

    public Long getPrixUnitaire() {
        return prixUnitaire;
    }

    public void setPrixUnitaire(Long prixUnitaire) {
        this.prixUnitaire = prixUnitaire;
    }

    public Long getMontantLigne() {
        return montantLigne;
    }

    public void setMontantLigne(Long montantLigne) {
        this.montantLigne = montantLigne;
    }

}
