package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.LigneCommande;
import java.util.UUID;

public class LigneCommandeDto {

    private UUID idLigneCommande;
    private UUID idCommande;
    private UUID idProduit;
    private String designationProduit;
    private Integer quantite;
    private Long prixUnitaire;
    private Long montantLigne;

    public LigneCommandeDto() {
    }

    public LigneCommandeDto(LigneCommande entity) {
        this.idLigneCommande = entity.getIdLigneCommande();
        this.idCommande = entity.getIdCommande();
        this.idProduit = entity.getIdProduit();
        this.designationProduit = entity.getDesignationProduit();
        this.quantite = entity.getQuantite();
        this.prixUnitaire = entity.getPrixUnitaire();
        this.montantLigne = entity.getMontantLigne();
    }

    public UUID getIdLigneCommande() { return idLigneCommande; }
    public void setIdLigneCommande(UUID idLigneCommande) { this.idLigneCommande = idLigneCommande; }

    public UUID getIdCommande() { return idCommande; }
    public void setIdCommande(UUID idCommande) { this.idCommande = idCommande; }

    public UUID getIdProduit() { return idProduit; }
    public void setIdProduit(UUID idProduit) { this.idProduit = idProduit; }

    public String getDesignationProduit() { return designationProduit; }
    public void setDesignationProduit(String designationProduit) { this.designationProduit = designationProduit; }

    public Integer getQuantite() { return quantite; }
    public void setQuantite(Integer quantite) { this.quantite = quantite; }

    public Long getPrixUnitaire() { return prixUnitaire; }
    public void setPrixUnitaire(Long prixUnitaire) { this.prixUnitaire = prixUnitaire; }

    public Long getMontantLigne() { return montantLigne; }
    public void setMontantLigne(Long montantLigne) { this.montantLigne = montantLigne; }

}
