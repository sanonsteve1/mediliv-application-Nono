package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@Table(name = "transaction_fidelite")
public class TransactionFidelite {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_transaction_fidelite")
    private UUID idTransactionFidelite;

    @Column(name = "id_compte_fidelite", nullable = false)
    private UUID idCompteFidelite;

    @Column(name = "type_transaction", nullable = false)
    private String typeTransaction;

    @Column(name = "points", nullable = false)
    private Integer points;

    @Column(name = "description", nullable = false)
    private String description;

    @Column(name = "reference")
    private String reference;

    @Column(name = "statut", nullable = false)
    private String statut;

    @Column(name = "date_expiration")
    private OffsetDateTime dateExpiration;

    @Column(name = "cle_idempotence", nullable = false)
    private String cleIdempotence;

    @Column(name = "date_creation", nullable = false)
    private OffsetDateTime dateCreation;

    public TransactionFidelite() {
    }

    public UUID getIdTransactionFidelite() {
        return idTransactionFidelite;
    }

    public void setIdTransactionFidelite(UUID idTransactionFidelite) {
        this.idTransactionFidelite = idTransactionFidelite;
    }

    public UUID getIdCompteFidelite() {
        return idCompteFidelite;
    }

    public void setIdCompteFidelite(UUID idCompteFidelite) {
        this.idCompteFidelite = idCompteFidelite;
    }

    public String getTypeTransaction() {
        return typeTransaction;
    }

    public void setTypeTransaction(String typeTransaction) {
        this.typeTransaction = typeTransaction;
    }

    public Integer getPoints() {
        return points;
    }

    public void setPoints(Integer points) {
        this.points = points;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public String getReference() {
        return reference;
    }

    public void setReference(String reference) {
        this.reference = reference;
    }

    public String getStatut() {
        return statut;
    }

    public void setStatut(String statut) {
        this.statut = statut;
    }

    public OffsetDateTime getDateExpiration() {
        return dateExpiration;
    }

    public void setDateExpiration(OffsetDateTime dateExpiration) {
        this.dateExpiration = dateExpiration;
    }

    public String getCleIdempotence() {
        return cleIdempotence;
    }

    public void setCleIdempotence(String cleIdempotence) {
        this.cleIdempotence = cleIdempotence;
    }

    public OffsetDateTime getDateCreation() {
        return dateCreation;
    }

    public void setDateCreation(OffsetDateTime dateCreation) {
        this.dateCreation = dateCreation;
    }

}
