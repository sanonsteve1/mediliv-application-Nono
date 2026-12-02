package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.Livraison;
import java.util.UUID;
import java.time.OffsetDateTime;

public class LivraisonDto {

    private UUID idLivraison;
    private UUID idCommande;
    private String nomLivreur;
    private String telephoneLivreur;
    private String adresseLivraison;
    private String coordonneesDestination;
    private Long frais;
    private String statutLivraison;
    private OffsetDateTime datePriseEnCharge;
    private OffsetDateTime dateLivraison;
    private OffsetDateTime dateCreation;

    public LivraisonDto() {
    }

    public LivraisonDto(Livraison entity) {
        this.idLivraison = entity.getIdLivraison();
        this.idCommande = entity.getIdCommande();
        this.nomLivreur = entity.getNomLivreur();
        this.telephoneLivreur = entity.getTelephoneLivreur();
        this.adresseLivraison = entity.getAdresseLivraison();
        this.coordonneesDestination = entity.getCoordonneesDestination();
        this.frais = entity.getFrais();
        this.statutLivraison = entity.getStatutLivraison();
        this.datePriseEnCharge = entity.getDatePriseEnCharge();
        this.dateLivraison = entity.getDateLivraison();
        this.dateCreation = entity.getDateCreation();
    }

    public UUID getIdLivraison() { return idLivraison; }
    public void setIdLivraison(UUID idLivraison) { this.idLivraison = idLivraison; }

    public UUID getIdCommande() { return idCommande; }
    public void setIdCommande(UUID idCommande) { this.idCommande = idCommande; }

    public String getNomLivreur() { return nomLivreur; }
    public void setNomLivreur(String nomLivreur) { this.nomLivreur = nomLivreur; }

    public String getTelephoneLivreur() { return telephoneLivreur; }
    public void setTelephoneLivreur(String telephoneLivreur) { this.telephoneLivreur = telephoneLivreur; }

    public String getAdresseLivraison() { return adresseLivraison; }
    public void setAdresseLivraison(String adresseLivraison) { this.adresseLivraison = adresseLivraison; }

    public String getCoordonneesDestination() { return coordonneesDestination; }
    public void setCoordonneesDestination(String coordonneesDestination) { this.coordonneesDestination = coordonneesDestination; }

    public Long getFrais() { return frais; }
    public void setFrais(Long frais) { this.frais = frais; }

    public String getStatutLivraison() { return statutLivraison; }
    public void setStatutLivraison(String statutLivraison) { this.statutLivraison = statutLivraison; }

    public OffsetDateTime getDatePriseEnCharge() { return datePriseEnCharge; }
    public void setDatePriseEnCharge(OffsetDateTime datePriseEnCharge) { this.datePriseEnCharge = datePriseEnCharge; }

    public OffsetDateTime getDateLivraison() { return dateLivraison; }
    public void setDateLivraison(OffsetDateTime dateLivraison) { this.dateLivraison = dateLivraison; }

    public OffsetDateTime getDateCreation() { return dateCreation; }
    public void setDateCreation(OffsetDateTime dateCreation) { this.dateCreation = dateCreation; }

}
