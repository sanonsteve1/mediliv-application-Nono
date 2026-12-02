package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@Table(name = "historique_statut_commande")
public class HistoriqueStatutCommande {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_historique")
    private UUID idHistorique;

    @Column(name = "id_commande", nullable = false)
    private UUID idCommande;

    @Column(name = "ancien_statut")
    private String ancienStatut;

    @Column(name = "nouveau_statut", nullable = false)
    private String nouveauStatut;

    @Column(name = "commentaire")
    private String commentaire;

    @Column(name = "id_utilisateur")
    private UUID idUtilisateur;

    @Column(name = "date_changement", nullable = false)
    private OffsetDateTime dateChangement;

    public HistoriqueStatutCommande() {
    }

    public UUID getIdHistorique() {
        return idHistorique;
    }

    public void setIdHistorique(UUID idHistorique) {
        this.idHistorique = idHistorique;
    }

    public UUID getIdCommande() {
        return idCommande;
    }

    public void setIdCommande(UUID idCommande) {
        this.idCommande = idCommande;
    }

    public String getAncienStatut() {
        return ancienStatut;
    }

    public void setAncienStatut(String ancienStatut) {
        this.ancienStatut = ancienStatut;
    }

    public String getNouveauStatut() {
        return nouveauStatut;
    }

    public void setNouveauStatut(String nouveauStatut) {
        this.nouveauStatut = nouveauStatut;
    }

    public String getCommentaire() {
        return commentaire;
    }

    public void setCommentaire(String commentaire) {
        this.commentaire = commentaire;
    }

    public UUID getIdUtilisateur() {
        return idUtilisateur;
    }

    public void setIdUtilisateur(UUID idUtilisateur) {
        this.idUtilisateur = idUtilisateur;
    }

    public OffsetDateTime getDateChangement() {
        return dateChangement;
    }

    public void setDateChangement(OffsetDateTime dateChangement) {
        this.dateChangement = dateChangement;
    }

}
