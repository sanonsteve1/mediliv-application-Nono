package com.onea.abcash.domain;

import jakarta.persistence.*;
import org.hibernate.annotations.ColumnTransformer;
import java.util.UUID;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@Table(name = "pharmacie")
public class Pharmacie {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_pharmacie")
    private UUID idPharmacie;

    @Column(name = "nom_pharmacie", nullable = false)
    private String nomPharmacie;

    @Column(name = "numero_agrement")
    private String numeroAgrement;

    @Column(name = "telephone")
    private String telephone;

    @Column(name = "courriel")
    private String courriel;

    @Column(name = "pays", nullable = false)
    private String pays;

    @Column(name = "ville", nullable = false)
    private String ville;

    @Column(name = "commune")
    private String commune;

    @Column(name = "quartier")
    private String quartier;

    @Column(name = "adresse")
    private String adresse;

    @Column(name = "coordonnees", columnDefinition = "geography(Point,4326)")
    @ColumnTransformer(read = "ST_AsText(coordonnees)", write = "ST_GeogFromText(?)")
    private String coordonnees;

    @Column(name = "horaires", columnDefinition = "jsonb")
    @ColumnTransformer(write = "?::jsonb")
    private String horaires;

    @Column(name = "statut", nullable = false)
    private String statut;

    @Column(name = "date_creation", nullable = false)
    private OffsetDateTime dateCreation;

    public Pharmacie() {
    }

    public UUID getIdPharmacie() {
        return idPharmacie;
    }

    public void setIdPharmacie(UUID idPharmacie) {
        this.idPharmacie = idPharmacie;
    }

    public String getNomPharmacie() {
        return nomPharmacie;
    }

    public void setNomPharmacie(String nomPharmacie) {
        this.nomPharmacie = nomPharmacie;
    }

    public String getNumeroAgrement() {
        return numeroAgrement;
    }

    public void setNumeroAgrement(String numeroAgrement) {
        this.numeroAgrement = numeroAgrement;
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

    public String getPays() {
        return pays;
    }

    public void setPays(String pays) {
        this.pays = pays;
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

    public String getQuartier() {
        return quartier;
    }

    public void setQuartier(String quartier) {
        this.quartier = quartier;
    }

    public String getAdresse() {
        return adresse;
    }

    public void setAdresse(String adresse) {
        this.adresse = adresse;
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

}
