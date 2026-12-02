package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@Table(name = "parametre_systeme")
public class ParametreSysteme {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_parametre")
    private UUID idParametre;

    @Column(name = "cle", nullable = false)
    private String cle;

    @Column(name = "valeur", nullable = false)
    private String valeur;

    @Column(name = "description")
    private String description;

    @Column(name = "date_modification", nullable = false)
    private OffsetDateTime dateModification;

    public ParametreSysteme() {
    }

    public UUID getIdParametre() {
        return idParametre;
    }

    public void setIdParametre(UUID idParametre) {
        this.idParametre = idParametre;
    }

    public String getCle() {
        return cle;
    }

    public void setCle(String cle) {
        this.cle = cle;
    }

    public String getValeur() {
        return valeur;
    }

    public void setValeur(String valeur) {
        this.valeur = valeur;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public OffsetDateTime getDateModification() {
        return dateModification;
    }

    public void setDateModification(OffsetDateTime dateModification) {
        this.dateModification = dateModification;
    }

}
