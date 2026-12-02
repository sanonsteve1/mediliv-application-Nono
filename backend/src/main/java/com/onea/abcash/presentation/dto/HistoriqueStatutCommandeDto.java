package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.HistoriqueStatutCommande;
import java.util.UUID;
import java.time.OffsetDateTime;

public class HistoriqueStatutCommandeDto {

    private UUID idHistorique;
    private UUID idCommande;
    private String ancienStatut;
    private String nouveauStatut;
    private String commentaire;
    private UUID idUtilisateur;
    private OffsetDateTime dateChangement;

    public HistoriqueStatutCommandeDto() {
    }

    public HistoriqueStatutCommandeDto(HistoriqueStatutCommande entity) {
        this.idHistorique = entity.getIdHistorique();
        this.idCommande = entity.getIdCommande();
        this.ancienStatut = entity.getAncienStatut();
        this.nouveauStatut = entity.getNouveauStatut();
        this.commentaire = entity.getCommentaire();
        this.idUtilisateur = entity.getIdUtilisateur();
        this.dateChangement = entity.getDateChangement();
    }

    public UUID getIdHistorique() { return idHistorique; }
    public void setIdHistorique(UUID idHistorique) { this.idHistorique = idHistorique; }

    public UUID getIdCommande() { return idCommande; }
    public void setIdCommande(UUID idCommande) { this.idCommande = idCommande; }

    public String getAncienStatut() { return ancienStatut; }
    public void setAncienStatut(String ancienStatut) { this.ancienStatut = ancienStatut; }

    public String getNouveauStatut() { return nouveauStatut; }
    public void setNouveauStatut(String nouveauStatut) { this.nouveauStatut = nouveauStatut; }

    public String getCommentaire() { return commentaire; }
    public void setCommentaire(String commentaire) { this.commentaire = commentaire; }

    public UUID getIdUtilisateur() { return idUtilisateur; }
    public void setIdUtilisateur(UUID idUtilisateur) { this.idUtilisateur = idUtilisateur; }

    public OffsetDateTime getDateChangement() { return dateChangement; }
    public void setDateChangement(OffsetDateTime dateChangement) { this.dateChangement = dateChangement; }

}
