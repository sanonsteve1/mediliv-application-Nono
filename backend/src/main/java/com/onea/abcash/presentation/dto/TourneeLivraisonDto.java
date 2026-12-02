package com.onea.abcash.presentation.dto;

import java.util.UUID;

public class TourneeLivraisonDto {

    private UUID idLivraison;
    private UUID idCommande;
    private String numeroCommande;
    private String clientNom;
    private String clientTelephone;
    private String adresse;
    private String quartier;
    private Double latitude;
    private Double longitude;
    private Long montantTotal;
    private boolean paiementALaLivraison;
    private boolean paiementRegle;
    private String statutLivraison;
    private boolean mienne;
    private boolean historique;

    public UUID getIdLivraison() { return idLivraison; }
    public void setIdLivraison(UUID idLivraison) { this.idLivraison = idLivraison; }

    public UUID getIdCommande() { return idCommande; }
    public void setIdCommande(UUID idCommande) { this.idCommande = idCommande; }

    public String getNumeroCommande() { return numeroCommande; }
    public void setNumeroCommande(String numeroCommande) { this.numeroCommande = numeroCommande; }

    public String getClientNom() { return clientNom; }
    public void setClientNom(String clientNom) { this.clientNom = clientNom; }

    public String getClientTelephone() { return clientTelephone; }
    public void setClientTelephone(String clientTelephone) { this.clientTelephone = clientTelephone; }

    public String getAdresse() { return adresse; }
    public void setAdresse(String adresse) { this.adresse = adresse; }

    public String getQuartier() { return quartier; }
    public void setQuartier(String quartier) { this.quartier = quartier; }

    public Double getLatitude() { return latitude; }
    public void setLatitude(Double latitude) { this.latitude = latitude; }

    public Double getLongitude() { return longitude; }
    public void setLongitude(Double longitude) { this.longitude = longitude; }

    public Long getMontantTotal() { return montantTotal; }
    public void setMontantTotal(Long montantTotal) { this.montantTotal = montantTotal; }

    public boolean isPaiementALaLivraison() { return paiementALaLivraison; }
    public void setPaiementALaLivraison(boolean paiementALaLivraison) { this.paiementALaLivraison = paiementALaLivraison; }

    public boolean isPaiementRegle() { return paiementRegle; }
    public void setPaiementRegle(boolean paiementRegle) { this.paiementRegle = paiementRegle; }

    public String getStatutLivraison() { return statutLivraison; }
    public void setStatutLivraison(String statutLivraison) { this.statutLivraison = statutLivraison; }

    public boolean isMienne() { return mienne; }
    public void setMienne(boolean mienne) { this.mienne = mienne; }

    public boolean isHistorique() { return historique; }
    public void setHistorique(boolean historique) { this.historique = historique; }
}
