package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@Table(name = "echange_recompense")
public class EchangeRecompense {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_echange_recompense")
    private UUID idEchangeRecompense;

    @Column(name = "id_compte_fidelite", nullable = false)
    private UUID idCompteFidelite;

    @Column(name = "id_recompense", nullable = false)
    private UUID idRecompense;

    @Column(name = "id_transaction_fidelite")
    private UUID idTransactionFidelite;

    @Column(name = "points_utilises", nullable = false)
    private Integer pointsUtilises;

    @Column(name = "code_echange", nullable = false)
    private String codeEchange;

    @Column(name = "statut", nullable = false)
    private String statut;

    @Column(name = "date_creation", nullable = false)
    private OffsetDateTime dateCreation;

    @Column(name = "date_expiration")
    private OffsetDateTime dateExpiration;

    @Column(name = "date_utilisation")
    private OffsetDateTime dateUtilisation;

    public EchangeRecompense() {
    }

    public UUID getIdEchangeRecompense() {
        return idEchangeRecompense;
    }

    public void setIdEchangeRecompense(UUID idEchangeRecompense) {
        this.idEchangeRecompense = idEchangeRecompense;
    }

    public UUID getIdCompteFidelite() {
        return idCompteFidelite;
    }

    public void setIdCompteFidelite(UUID idCompteFidelite) {
        this.idCompteFidelite = idCompteFidelite;
    }

    public UUID getIdRecompense() {
        return idRecompense;
    }

    public void setIdRecompense(UUID idRecompense) {
        this.idRecompense = idRecompense;
    }

    public UUID getIdTransactionFidelite() {
        return idTransactionFidelite;
    }

    public void setIdTransactionFidelite(UUID idTransactionFidelite) {
        this.idTransactionFidelite = idTransactionFidelite;
    }

    public Integer getPointsUtilises() {
        return pointsUtilises;
    }

    public void setPointsUtilises(Integer pointsUtilises) {
        this.pointsUtilises = pointsUtilises;
    }

    public String getCodeEchange() {
        return codeEchange;
    }

    public void setCodeEchange(String codeEchange) {
        this.codeEchange = codeEchange;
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

    public OffsetDateTime getDateExpiration() {
        return dateExpiration;
    }

    public void setDateExpiration(OffsetDateTime dateExpiration) {
        this.dateExpiration = dateExpiration;
    }

    public OffsetDateTime getDateUtilisation() {
        return dateUtilisation;
    }

    public void setDateUtilisation(OffsetDateTime dateUtilisation) {
        this.dateUtilisation = dateUtilisation;
    }

}
