package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.EchangeRecompense;
import java.util.UUID;
import java.time.OffsetDateTime;

public class EchangeRecompenseDto {

    private UUID idEchangeRecompense;
    private UUID idCompteFidelite;
    private UUID idRecompense;
    private UUID idTransactionFidelite;
    private Integer pointsUtilises;
    private String codeEchange;
    private String statut;
    private OffsetDateTime dateCreation;
    private OffsetDateTime dateExpiration;
    private OffsetDateTime dateUtilisation;

    public EchangeRecompenseDto() {
    }

    public EchangeRecompenseDto(EchangeRecompense entity) {
        this.idEchangeRecompense = entity.getIdEchangeRecompense();
        this.idCompteFidelite = entity.getIdCompteFidelite();
        this.idRecompense = entity.getIdRecompense();
        this.idTransactionFidelite = entity.getIdTransactionFidelite();
        this.pointsUtilises = entity.getPointsUtilises();
        this.codeEchange = entity.getCodeEchange();
        this.statut = entity.getStatut();
        this.dateCreation = entity.getDateCreation();
        this.dateExpiration = entity.getDateExpiration();
        this.dateUtilisation = entity.getDateUtilisation();
    }

    public UUID getIdEchangeRecompense() { return idEchangeRecompense; }
    public void setIdEchangeRecompense(UUID idEchangeRecompense) { this.idEchangeRecompense = idEchangeRecompense; }

    public UUID getIdCompteFidelite() { return idCompteFidelite; }
    public void setIdCompteFidelite(UUID idCompteFidelite) { this.idCompteFidelite = idCompteFidelite; }

    public UUID getIdRecompense() { return idRecompense; }
    public void setIdRecompense(UUID idRecompense) { this.idRecompense = idRecompense; }

    public UUID getIdTransactionFidelite() { return idTransactionFidelite; }
    public void setIdTransactionFidelite(UUID idTransactionFidelite) { this.idTransactionFidelite = idTransactionFidelite; }

    public Integer getPointsUtilises() { return pointsUtilises; }
    public void setPointsUtilises(Integer pointsUtilises) { this.pointsUtilises = pointsUtilises; }

    public String getCodeEchange() { return codeEchange; }
    public void setCodeEchange(String codeEchange) { this.codeEchange = codeEchange; }

    public String getStatut() { return statut; }
    public void setStatut(String statut) { this.statut = statut; }

    public OffsetDateTime getDateCreation() { return dateCreation; }
    public void setDateCreation(OffsetDateTime dateCreation) { this.dateCreation = dateCreation; }

    public OffsetDateTime getDateExpiration() { return dateExpiration; }
    public void setDateExpiration(OffsetDateTime dateExpiration) { this.dateExpiration = dateExpiration; }

    public OffsetDateTime getDateUtilisation() { return dateUtilisation; }
    public void setDateUtilisation(OffsetDateTime dateUtilisation) { this.dateUtilisation = dateUtilisation; }

}
