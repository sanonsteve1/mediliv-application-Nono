package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@Table(name = "specialiste")
public class Specialiste {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_specialiste")
    private UUID idSpecialiste;

    @Column(name = "id_utilisateur", nullable = false)
    private UUID idUtilisateur;

    @Column(name = "numero_ordre")
    private String numeroOrdre;

    @Column(name = "biographie")
    private String biographie;

    @Column(name = "experience")
    private Integer experience;

    @Column(name = "tarif_consultation")
    private Long tarifConsultation;

    @Column(name = "photo")
    private String photo;

    @Column(name = "statut_validation", nullable = false)
    private String statutValidation;

    @Column(name = "est_actif", nullable = false)
    private Boolean estActif;

    @Column(name = "date_creation", nullable = false)
    private OffsetDateTime dateCreation;

    @Column(name = "date_modification", nullable = false)
    private OffsetDateTime dateModification;

    public Specialiste() {
    }

    public UUID getIdSpecialiste() {
        return idSpecialiste;
    }

    public void setIdSpecialiste(UUID idSpecialiste) {
        this.idSpecialiste = idSpecialiste;
    }

    public UUID getIdUtilisateur() {
        return idUtilisateur;
    }

    public void setIdUtilisateur(UUID idUtilisateur) {
        this.idUtilisateur = idUtilisateur;
    }

    public String getNumeroOrdre() {
        return numeroOrdre;
    }

    public void setNumeroOrdre(String numeroOrdre) {
        this.numeroOrdre = numeroOrdre;
    }

    public String getBiographie() {
        return biographie;
    }

    public void setBiographie(String biographie) {
        this.biographie = biographie;
    }

    public Integer getExperience() {
        return experience;
    }

    public void setExperience(Integer experience) {
        this.experience = experience;
    }

    public Long getTarifConsultation() {
        return tarifConsultation;
    }

    public void setTarifConsultation(Long tarifConsultation) {
        this.tarifConsultation = tarifConsultation;
    }

    public String getPhoto() {
        return photo;
    }

    public void setPhoto(String photo) {
        this.photo = photo;
    }

    public String getStatutValidation() {
        return statutValidation;
    }

    public void setStatutValidation(String statutValidation) {
        this.statutValidation = statutValidation;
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
