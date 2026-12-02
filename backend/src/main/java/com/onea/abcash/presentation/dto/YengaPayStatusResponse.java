package com.onea.abcash.presentation.dto;

import java.util.UUID;

public class YengaPayStatusResponse {

    private UUID paiementId;
    private UUID idCommande;
    private String statut;
    private String reference;
    private String transactionId;

    public YengaPayStatusResponse() {
    }

    public YengaPayStatusResponse(UUID paiementId, UUID idCommande, String statut, String reference, String transactionId) {
        this.paiementId = paiementId;
        this.idCommande = idCommande;
        this.statut = statut;
        this.reference = reference;
        this.transactionId = transactionId;
    }

    public UUID getPaiementId() {
        return paiementId;
    }

    public void setPaiementId(UUID paiementId) {
        this.paiementId = paiementId;
    }

    public UUID getIdCommande() {
        return idCommande;
    }

    public void setIdCommande(UUID idCommande) {
        this.idCommande = idCommande;
    }

    public String getStatut() {
        return statut;
    }

    public void setStatut(String statut) {
        this.statut = statut;
    }

    public String getReference() {
        return reference;
    }

    public void setReference(String reference) {
        this.reference = reference;
    }

    public String getTransactionId() {
        return transactionId;
    }

    public void setTransactionId(String transactionId) {
        this.transactionId = transactionId;
    }
}
