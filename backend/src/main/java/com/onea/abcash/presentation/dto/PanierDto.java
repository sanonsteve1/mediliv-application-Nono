package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.Panier;
import java.util.UUID;
import java.time.OffsetDateTime;

public class PanierDto {

    private UUID idPanier;
    private UUID idUtilisateur;
    private String statut;
    private OffsetDateTime dateCreation;
    private OffsetDateTime dateModification;

    public PanierDto() {
    }

    public PanierDto(Panier entity) {
        this.idPanier = entity.getIdPanier();
        this.idUtilisateur = entity.getIdUtilisateur();
        this.statut = entity.getStatut();
        this.dateCreation = entity.getDateCreation();
        this.dateModification = entity.getDateModification();
    }

    public UUID getIdPanier() { return idPanier; }
    public void setIdPanier(UUID idPanier) { this.idPanier = idPanier; }

    public UUID getIdUtilisateur() { return idUtilisateur; }
    public void setIdUtilisateur(UUID idUtilisateur) { this.idUtilisateur = idUtilisateur; }

    public String getStatut() { return statut; }
    public void setStatut(String statut) { this.statut = statut; }

    public OffsetDateTime getDateCreation() { return dateCreation; }
    public void setDateCreation(OffsetDateTime dateCreation) { this.dateCreation = dateCreation; }

    public OffsetDateTime getDateModification() { return dateModification; }
    public void setDateModification(OffsetDateTime dateModification) { this.dateModification = dateModification; }

}
