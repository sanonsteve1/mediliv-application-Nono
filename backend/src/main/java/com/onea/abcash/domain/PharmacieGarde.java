package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@Table(name = "pharmacie_garde")
public class PharmacieGarde {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_garde")
    private UUID idGarde;

    @Column(name = "id_pharmacie", nullable = false)
    private UUID idPharmacie;

    @Column(name = "date_debut", nullable = false)
    private OffsetDateTime dateDebut;

    @Column(name = "date_fin", nullable = false)
    private OffsetDateTime dateFin;

    @Column(name = "source_information")
    private String sourceInformation;

    @Column(name = "date_verification")
    private OffsetDateTime dateVerification;

    @Column(name = "statut_validation", nullable = false)
    private String statutValidation;

    @Column(name = "commentaire")
    private String commentaire;

    @Column(name = "date_creation", nullable = false)
    private OffsetDateTime dateCreation;

    public PharmacieGarde() {
    }

    public UUID getIdGarde() {
        return idGarde;
    }

    public void setIdGarde(UUID idGarde) {
        this.idGarde = idGarde;
    }

    public UUID getIdPharmacie() {
        return idPharmacie;
    }

    public void setIdPharmacie(UUID idPharmacie) {
        this.idPharmacie = idPharmacie;
    }

    public OffsetDateTime getDateDebut() {
        return dateDebut;
    }

    public void setDateDebut(OffsetDateTime dateDebut) {
        this.dateDebut = dateDebut;
    }

    public OffsetDateTime getDateFin() {
        return dateFin;
    }

    public void setDateFin(OffsetDateTime dateFin) {
        this.dateFin = dateFin;
    }

    public String getSourceInformation() {
        return sourceInformation;
    }

    public void setSourceInformation(String sourceInformation) {
        this.sourceInformation = sourceInformation;
    }

    public OffsetDateTime getDateVerification() {
        return dateVerification;
    }

    public void setDateVerification(OffsetDateTime dateVerification) {
        this.dateVerification = dateVerification;
    }

    public String getStatutValidation() {
        return statutValidation;
    }

    public void setStatutValidation(String statutValidation) {
        this.statutValidation = statutValidation;
    }

    public String getCommentaire() {
        return commentaire;
    }

    public void setCommentaire(String commentaire) {
        this.commentaire = commentaire;
    }

    public OffsetDateTime getDateCreation() {
        return dateCreation;
    }

    public void setDateCreation(OffsetDateTime dateCreation) {
        this.dateCreation = dateCreation;
    }

}
