package com.onea.abcash.domain;

import jakarta.persistence.*;
import org.hibernate.annotations.DynamicInsert;
import org.hibernate.annotations.DynamicUpdate;
import java.util.UUID;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@DynamicInsert
@DynamicUpdate
@Table(name = "suivi_livraison")
public class SuiviLivraison {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_suivi")
    private UUID idSuivi;

    @Column(name = "id_livraison", nullable = false)
    private UUID idLivraison;

    @Column(name = "statut", nullable = false)
    private String statut;

    // Sans cette conversion, PostgreSQL refuse le texte (même nul) dans une colonne geography.
    @Column(name = "coordonnees", columnDefinition = "geography(Point,4326)")
    @org.hibernate.annotations.ColumnTransformer(write = "?::geography")
    private String coordonnees;

    @Column(name = "commentaire")
    private String commentaire;

    @Column(name = "date_suivi", nullable = false)
    private OffsetDateTime dateSuivi;

    public SuiviLivraison() {
    }

    public UUID getIdSuivi() {
        return idSuivi;
    }

    public void setIdSuivi(UUID idSuivi) {
        this.idSuivi = idSuivi;
    }

    public UUID getIdLivraison() {
        return idLivraison;
    }

    public void setIdLivraison(UUID idLivraison) {
        this.idLivraison = idLivraison;
    }

    public String getStatut() {
        return statut;
    }

    public void setStatut(String statut) {
        this.statut = statut;
    }

    public String getCoordonnees() {
        return coordonnees;
    }

    public void setCoordonnees(String coordonnees) {
        this.coordonnees = coordonnees;
    }

    public String getCommentaire() {
        return commentaire;
    }

    public void setCommentaire(String commentaire) {
        this.commentaire = commentaire;
    }

    public OffsetDateTime getDateSuivi() {
        return dateSuivi;
    }

    public void setDateSuivi(OffsetDateTime dateSuivi) {
        this.dateSuivi = dateSuivi;
    }

}
