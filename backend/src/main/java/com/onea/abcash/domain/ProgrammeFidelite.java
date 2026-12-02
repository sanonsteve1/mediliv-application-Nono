package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@Table(name = "programme_fidelite")
public class ProgrammeFidelite {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_programme_fidelite")
    private UUID idProgrammeFidelite;

    @Column(name = "nom", nullable = false)
    private String nom;

    @Column(name = "description")
    private String description;

    @Column(name = "est_actif", nullable = false)
    private Boolean estActif;

    @Column(name = "date_creation", nullable = false)
    private OffsetDateTime dateCreation;

    @Column(name = "date_modification", nullable = false)
    private OffsetDateTime dateModification;

    public ProgrammeFidelite() {
    }

    public UUID getIdProgrammeFidelite() {
        return idProgrammeFidelite;
    }

    public void setIdProgrammeFidelite(UUID idProgrammeFidelite) {
        this.idProgrammeFidelite = idProgrammeFidelite;
    }

    public String getNom() {
        return nom;
    }

    public void setNom(String nom) {
        this.nom = nom;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public Boolean getEstActif() {
        return estActif;
    }

    public void setEstActif(Boolean estActif) {
        this.estActif = estActif;
    }

    public OffsetDateTime getDateCreation() {
        return dateCreation;
    }

    public void setDateCreation(OffsetDateTime dateCreation) {
        this.dateCreation = dateCreation;
    }

    public OffsetDateTime getDateModification() {
        return dateModification;
    }

    public void setDateModification(OffsetDateTime dateModification) {
        this.dateModification = dateModification;
    }

}
