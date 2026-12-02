package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.LotPoints;
import java.util.UUID;
import java.time.OffsetDateTime;

public class LotPointsDto {

    private UUID idLotPoints;
    private UUID idCompteFidelite;
    private UUID idTransactionOrigine;
    private Integer pointsInitiaux;
    private Integer pointsRestants;
    private OffsetDateTime dateExpiration;
    private String statut;
    private OffsetDateTime dateCreation;

    public LotPointsDto() {
    }

    public LotPointsDto(LotPoints entity) {
        this.idLotPoints = entity.getIdLotPoints();
        this.idCompteFidelite = entity.getIdCompteFidelite();
        this.idTransactionOrigine = entity.getIdTransactionOrigine();
        this.pointsInitiaux = entity.getPointsInitiaux();
        this.pointsRestants = entity.getPointsRestants();
        this.dateExpiration = entity.getDateExpiration();
        this.statut = entity.getStatut();
        this.dateCreation = entity.getDateCreation();
    }

    public UUID getIdLotPoints() { return idLotPoints; }
    public void setIdLotPoints(UUID idLotPoints) { this.idLotPoints = idLotPoints; }

    public UUID getIdCompteFidelite() { return idCompteFidelite; }
    public void setIdCompteFidelite(UUID idCompteFidelite) { this.idCompteFidelite = idCompteFidelite; }

    public UUID getIdTransactionOrigine() { return idTransactionOrigine; }
    public void setIdTransactionOrigine(UUID idTransactionOrigine) { this.idTransactionOrigine = idTransactionOrigine; }

    public Integer getPointsInitiaux() { return pointsInitiaux; }
    public void setPointsInitiaux(Integer pointsInitiaux) { this.pointsInitiaux = pointsInitiaux; }

    public Integer getPointsRestants() { return pointsRestants; }
    public void setPointsRestants(Integer pointsRestants) { this.pointsRestants = pointsRestants; }

    public OffsetDateTime getDateExpiration() { return dateExpiration; }
    public void setDateExpiration(OffsetDateTime dateExpiration) { this.dateExpiration = dateExpiration; }

    public String getStatut() { return statut; }
    public void setStatut(String statut) { this.statut = statut; }

    public OffsetDateTime getDateCreation() { return dateCreation; }
    public void setDateCreation(OffsetDateTime dateCreation) { this.dateCreation = dateCreation; }

}
