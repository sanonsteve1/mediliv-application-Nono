package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@Table(name = "lot_points")
public class LotPoints {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_lot_points")
    private UUID idLotPoints;

    @Column(name = "id_compte_fidelite", nullable = false)
    private UUID idCompteFidelite;

    @Column(name = "id_transaction_origine", nullable = false)
    private UUID idTransactionOrigine;

    @Column(name = "points_initiaux", nullable = false)
    private Integer pointsInitiaux;

    @Column(name = "points_restants", nullable = false)
    private Integer pointsRestants;

    @Column(name = "date_expiration")
    private OffsetDateTime dateExpiration;

    @Column(name = "statut", nullable = false)
    private String statut;

    @Column(name = "date_creation", nullable = false)
    private OffsetDateTime dateCreation;

    public LotPoints() {
    }

    public UUID getIdLotPoints() {
        return idLotPoints;
    }

    public void setIdLotPoints(UUID idLotPoints) {
        this.idLotPoints = idLotPoints;
    }

    public UUID getIdCompteFidelite() {
        return idCompteFidelite;
    }

    public void setIdCompteFidelite(UUID idCompteFidelite) {
        this.idCompteFidelite = idCompteFidelite;
    }

    public UUID getIdTransactionOrigine() {
        return idTransactionOrigine;
    }

    public void setIdTransactionOrigine(UUID idTransactionOrigine) {
        this.idTransactionOrigine = idTransactionOrigine;
    }

    public Integer getPointsInitiaux() {
        return pointsInitiaux;
    }

    public void setPointsInitiaux(Integer pointsInitiaux) {
        this.pointsInitiaux = pointsInitiaux;
    }

    public Integer getPointsRestants() {
        return pointsRestants;
    }

    public void setPointsRestants(Integer pointsRestants) {
        this.pointsRestants = pointsRestants;
    }

    public OffsetDateTime getDateExpiration() {
        return dateExpiration;
    }

    public void setDateExpiration(OffsetDateTime dateExpiration) {
        this.dateExpiration = dateExpiration;
    }

    public String getStatut() {
        return statut;
    }

    public void setStatut(String statut) {
        this.statut = statut;
    }

    public OffsetDateTime getDateCreation() {
        return dateCreation;
    }

    public void setDateCreation(OffsetDateTime dateCreation) {
        this.dateCreation = dateCreation;
    }

}
