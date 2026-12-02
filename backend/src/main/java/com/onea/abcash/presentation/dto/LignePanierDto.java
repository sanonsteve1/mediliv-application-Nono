package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.LignePanier;
import java.util.UUID;

public class LignePanierDto {

    private UUID idLignePanier;
    private UUID idPanier;
    private UUID idProduit;
    private Integer quantite;
    private Long prixUnitaire;

    public LignePanierDto() {
    }

    public LignePanierDto(LignePanier entity) {
        this.idLignePanier = entity.getIdLignePanier();
        this.idPanier = entity.getIdPanier();
        this.idProduit = entity.getIdProduit();
        this.quantite = entity.getQuantite();
        this.prixUnitaire = entity.getPrixUnitaire();
    }

    public UUID getIdLignePanier() { return idLignePanier; }
    public void setIdLignePanier(UUID idLignePanier) { this.idLignePanier = idLignePanier; }

    public UUID getIdPanier() { return idPanier; }
    public void setIdPanier(UUID idPanier) { this.idPanier = idPanier; }

    public UUID getIdProduit() { return idProduit; }
    public void setIdProduit(UUID idProduit) { this.idProduit = idProduit; }

    public Integer getQuantite() { return quantite; }
    public void setQuantite(Integer quantite) { this.quantite = quantite; }

    public Long getPrixUnitaire() { return prixUnitaire; }
    public void setPrixUnitaire(Long prixUnitaire) { this.prixUnitaire = prixUnitaire; }

}
