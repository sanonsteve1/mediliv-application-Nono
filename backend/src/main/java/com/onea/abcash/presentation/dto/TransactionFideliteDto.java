package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.TransactionFidelite;
import java.util.UUID;
import java.time.OffsetDateTime;

public class TransactionFideliteDto {

    private UUID idTransactionFidelite;
    private UUID idCompteFidelite;
    private String typeTransaction;
    private Integer points;
    private String description;
    private String reference;
    private String statut;
    private OffsetDateTime dateExpiration;
    private String cleIdempotence;
    private OffsetDateTime dateCreation;

    public TransactionFideliteDto() {
    }

    public TransactionFideliteDto(TransactionFidelite entity) {
        this.idTransactionFidelite = entity.getIdTransactionFidelite();
        this.idCompteFidelite = entity.getIdCompteFidelite();
        this.typeTransaction = entity.getTypeTransaction();
        this.points = entity.getPoints();
        this.description = entity.getDescription();
        this.reference = entity.getReference();
        this.statut = entity.getStatut();
        this.dateExpiration = entity.getDateExpiration();
        this.cleIdempotence = entity.getCleIdempotence();
        this.dateCreation = entity.getDateCreation();
    }

    public UUID getIdTransactionFidelite() { return idTransactionFidelite; }
    public void setIdTransactionFidelite(UUID idTransactionFidelite) { this.idTransactionFidelite = idTransactionFidelite; }

    public UUID getIdCompteFidelite() { return idCompteFidelite; }
    public void setIdCompteFidelite(UUID idCompteFidelite) { this.idCompteFidelite = idCompteFidelite; }

    public String getTypeTransaction() { return typeTransaction; }
    public void setTypeTransaction(String typeTransaction) { this.typeTransaction = typeTransaction; }

    public Integer getPoints() { return points; }
    public void setPoints(Integer points) { this.points = points; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public String getReference() { return reference; }
    public void setReference(String reference) { this.reference = reference; }

    public String getStatut() { return statut; }
    public void setStatut(String statut) { this.statut = statut; }

    public OffsetDateTime getDateExpiration() { return dateExpiration; }
    public void setDateExpiration(OffsetDateTime dateExpiration) { this.dateExpiration = dateExpiration; }

    public String getCleIdempotence() { return cleIdempotence; }
    public void setCleIdempotence(String cleIdempotence) { this.cleIdempotence = cleIdempotence; }

    public OffsetDateTime getDateCreation() { return dateCreation; }
    public void setDateCreation(OffsetDateTime dateCreation) { this.dateCreation = dateCreation; }

}
