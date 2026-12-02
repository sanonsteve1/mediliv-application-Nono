package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@Table(name = "etablissement_sante")
public class EtablissementSante {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_etablissement")
    private UUID idEtablissement;

    @Column(name = "id_type", nullable = false)
    private UUID idType;

    @Column(name = "nom", nullable = false)
    private String nom;

    @Column(name = "telephone")
    private String telephone;

    @Column(name = "courriel")
    private String courriel;

    @Column(name = "adresse")
    private String adresse;

    @Column(name = "ville", nullable = false)
    private String ville;

    @Column(name = "commune")
    private String commune;

    @Column(name = "coordonnees", columnDefinition = "geography(Point,4326)")
    @org.hibernate.annotations.ColumnTransformer(
            read = "ST_AsEWKT(coordonnees)",
            write = "ST_GeogFromText(?)"
    )
    private String coordonnees;

    @Column(name = "horaires", columnDefinition = "jsonb")
    @org.hibernate.annotations.ColumnTransformer(write = "?::jsonb")
    private String horaires;

    @Column(name = "services", columnDefinition = "jsonb")
    @org.hibernate.annotations.ColumnTransformer(write = "?::jsonb")
    private String services;

    @Column(name = "statut_validation", nullable = false)
    private String statutValidation;

    @Column(name = "date_verification")
    private OffsetDateTime dateVerification;

    @Column(name = "date_creation", nullable = false)
    private OffsetDateTime dateCreation;

    public EtablissementSante() {
    }

    public UUID getIdEtablissement() {
        return idEtablissement;
    }

    public void setIdEtablissement(UUID idEtablissement) {
        this.idEtablissement = idEtablissement;
    }

    public UUID getIdType() {
        return idType;
    }

    public void setIdType(UUID idType) {
        this.idType = idType;
    }

    public String getNom() {
        return nom;
    }

    public void setNom(String nom) {
        this.nom = nom;
    }

    public String getTelephone() {
        return telephone;
    }

    public void setTelephone(String telephone) {
        this.telephone = telephone;
    }

    public String getCourriel() {
        return courriel;
    }

    public void setCourriel(String courriel) {
        this.courriel = courriel;
    }

    public String getAdresse() {
        return adresse;
    }

    public void setAdresse(String adresse) {
        this.adresse = adresse;
    }

    public String getVille() {
        return ville;
    }

    public void setVille(String ville) {
        this.ville = ville;
    }

    public String getCommune() {
        return commune;
    }

    public void setCommune(String commune) {
        this.commune = commune;
    }

    public String getCoordonnees() {
        return coordonnees;
    }

    public void setCoordonnees(String coordonnees) {
        this.coordonnees = coordonnees;
    }

    public String getHoraires() {
        return horaires;
    }

    public void setHoraires(String horaires) {
        this.horaires = horaires;
    }

    public String getServices() {
        return services;
    }

    public void setServices(String services) {
        this.services = services;
    }

    public String getStatutValidation() {
        return statutValidation;
    }

    public void setStatutValidation(String statutValidation) {
        this.statutValidation = statutValidation;
    }

    public OffsetDateTime getDateVerification() {
        return dateVerification;
    }

    public void setDateVerification(OffsetDateTime dateVerification) {
        this.dateVerification = dateVerification;
    }

    public OffsetDateTime getDateCreation() {
        return dateCreation;
    }

    public void setDateCreation(OffsetDateTime dateCreation) {
        this.dateCreation = dateCreation;
    }

}
