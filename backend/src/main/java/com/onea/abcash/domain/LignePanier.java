package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;

@Entity
@Access(AccessType.FIELD)
@Table(name = "ligne_panier")
public class LignePanier {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_ligne_panier")
    private UUID idLignePanier;

    @Column(name = "id_panier", nullable = false)
    private UUID idPanier;

    @Column(name = "id_produit", nullable = false)
    private UUID idProduit;

    @Column(name = "quantite", nullable = false)
    private Integer quantite;

    @Column(name = "prix_unitaire", nullable = false)
    private Long prixUnitaire;

    public LignePanier() {
    }

    public UUID getIdLignePanier() {
        return idLignePanier;
    }

    public void setIdLignePanier(UUID idLignePanier) {
        this.idLignePanier = idLignePanier;
    }

    public UUID getIdPanier() {
        return idPanier;
    }

    public void setIdPanier(UUID idPanier) {
        this.idPanier = idPanier;
    }

    public UUID getIdProduit() {
        return idProduit;
    }

    public void setIdProduit(UUID idProduit) {
        this.idProduit = idProduit;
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

}
