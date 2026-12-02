package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.SuiviLivraison;
import java.util.UUID;
import java.time.OffsetDateTime;

public class SuiviLivraisonDto {

    private UUID idSuivi;
    private UUID idLivraison;
    private String statut;
    private String coordonnees;
    private String commentaire;
    private OffsetDateTime dateSuivi;

    public SuiviLivraisonDto() {
    }

    public SuiviLivraisonDto(SuiviLivraison entity) {
        this.idSuivi = entity.getIdSuivi();
        this.idLivraison = entity.getIdLivraison();
        this.statut = entity.getStatut();
        this.coordonnees = entity.getCoordonnees();
        this.commentaire = entity.getCommentaire();
        this.dateSuivi = entity.getDateSuivi();
    }

    public UUID getIdSuivi() { return idSuivi; }
    public void setIdSuivi(UUID idSuivi) { this.idSuivi = idSuivi; }

    public UUID getIdLivraison() { return idLivraison; }
    public void setIdLivraison(UUID idLivraison) { this.idLivraison = idLivraison; }

    public String getStatut() { return statut; }
    public void setStatut(String statut) { this.statut = statut; }

    public String getCoordonnees() { return coordonnees; }
    public void setCoordonnees(String coordonnees) { this.coordonnees = coordonnees; }

    public String getCommentaire() { return commentaire; }
    public void setCommentaire(String commentaire) { this.commentaire = commentaire; }

    public OffsetDateTime getDateSuivi() { return dateSuivi; }
    public void setDateSuivi(OffsetDateTime dateSuivi) { this.dateSuivi = dateSuivi; }

}
