package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@Table(name = "affectation_points")
public class AffectationPoints {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_affectation_points")
    private UUID idAffectationPoints;

    @Column(name = "id_lot_points", nullable = false)
    private UUID idLotPoints;

    @Column(name = "id_transaction_debit", nullable = false)
    private UUID idTransactionDebit;

    @Column(name = "points_affectes", nullable = false)
    private Integer pointsAffectes;

    @Column(name = "date_affectation", nullable = false)
    private OffsetDateTime dateAffectation;

    public AffectationPoints() {
    }

    public UUID getIdAffectationPoints() {
        return idAffectationPoints;
    }

    public void setIdAffectationPoints(UUID idAffectationPoints) {
        this.idAffectationPoints = idAffectationPoints;
    }

    public UUID getIdLotPoints() {
        return idLotPoints;
    }

    public void setIdLotPoints(UUID idLotPoints) {
        this.idLotPoints = idLotPoints;
    }

    public UUID getIdTransactionDebit() {
        return idTransactionDebit;
    }

    public void setIdTransactionDebit(UUID idTransactionDebit) {
        this.idTransactionDebit = idTransactionDebit;
    }

    public Integer getPointsAffectes() {
        return pointsAffectes;
    }

    public void setPointsAffectes(Integer pointsAffectes) {
        this.pointsAffectes = pointsAffectes;
    }

    public OffsetDateTime getDateAffectation() {
        return dateAffectation;
    }

    public void setDateAffectation(OffsetDateTime dateAffectation) {
        this.dateAffectation = dateAffectation;
    }

}
