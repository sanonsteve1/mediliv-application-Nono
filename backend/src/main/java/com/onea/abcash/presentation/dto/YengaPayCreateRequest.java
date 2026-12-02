package com.onea.abcash.presentation.dto;

import java.util.UUID;

public class YengaPayCreateRequest {

    private UUID idCommande;
    private String modePaiement;

    public UUID getIdCommande() {
        return idCommande;
    }

    public void setIdCommande(UUID idCommande) {
        this.idCommande = idCommande;
    }

    public String getModePaiement() {
        return modePaiement;
    }

    public void setModePaiement(String modePaiement) {
        this.modePaiement = modePaiement;
    }
}
