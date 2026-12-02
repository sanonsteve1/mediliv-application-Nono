package com.onea.abcash.presentation.dto;

public class LivraisonStatutRequest {

    private String statut;
    private Double latitude;
    private Double longitude;
    private String commentaire;
    private Boolean paiementEncaisse;

    public String getStatut() { return statut; }
    public void setStatut(String statut) { this.statut = statut; }

    public Double getLatitude() { return latitude; }
    public void setLatitude(Double latitude) { this.latitude = latitude; }

    public Double getLongitude() { return longitude; }
    public void setLongitude(Double longitude) { this.longitude = longitude; }

    public String getCommentaire() { return commentaire; }
    public void setCommentaire(String commentaire) { this.commentaire = commentaire; }

    public Boolean getPaiementEncaisse() { return paiementEncaisse; }
    public void setPaiementEncaisse(Boolean paiementEncaisse) { this.paiementEncaisse = paiementEncaisse; }
}
