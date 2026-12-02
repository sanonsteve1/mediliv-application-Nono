package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.AffectationPoints;
import java.util.UUID;
import java.time.OffsetDateTime;

public class AffectationPointsDto {

    private UUID idAffectationPoints;
    private UUID idLotPoints;
    private UUID idTransactionDebit;
    private Integer pointsAffectes;
    private OffsetDateTime dateAffectation;

    public AffectationPointsDto() {
    }

    public AffectationPointsDto(AffectationPoints entity) {
        this.idAffectationPoints = entity.getIdAffectationPoints();
        this.idLotPoints = entity.getIdLotPoints();
        this.idTransactionDebit = entity.getIdTransactionDebit();
        this.pointsAffectes = entity.getPointsAffectes();
        this.dateAffectation = entity.getDateAffectation();
    }

    public UUID getIdAffectationPoints() { return idAffectationPoints; }
    public void setIdAffectationPoints(UUID idAffectationPoints) { this.idAffectationPoints = idAffectationPoints; }

    public UUID getIdLotPoints() { return idLotPoints; }
    public void setIdLotPoints(UUID idLotPoints) { this.idLotPoints = idLotPoints; }

    public UUID getIdTransactionDebit() { return idTransactionDebit; }
    public void setIdTransactionDebit(UUID idTransactionDebit) { this.idTransactionDebit = idTransactionDebit; }

    public Integer getPointsAffectes() { return pointsAffectes; }
    public void setPointsAffectes(Integer pointsAffectes) { this.pointsAffectes = pointsAffectes; }

    public OffsetDateTime getDateAffectation() { return dateAffectation; }
    public void setDateAffectation(OffsetDateTime dateAffectation) { this.dateAffectation = dateAffectation; }

}
