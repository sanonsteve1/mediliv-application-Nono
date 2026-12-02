package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@Table(name = "point_vente")
public class PointVente {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_point_vente")
    private UUID idPointVente;

    @Column(name = "id_pharmacie", nullable = false)
    private UUID idPharmacie;

    @Column(name = "nom", nullable = false)
    private String nom;

    @Column(name = "adresse")
    private String adresse;

    // Sans cette conversion, PostgreSQL refuse le texte (même nul) dans une colonne geography.
    @Column(name = "coordonnees", columnDefinition = "geography(Point,4326)")
    @org.hibernate.annotations.ColumnTransformer(write = "?::geography")
    private String coordonnees;

    @Column(name = "telephone")
    private String telephone;

    @Column(name = "est_actif", nullable = false)
    private Boolean estActif;

    @Column(name = "date_creation", nullable = false)
    private OffsetDateTime dateCreation;

    public PointVente() {
    }

    public UUID getIdPointVente() {
        return idPointVente;
    }

    public void setIdPointVente(UUID idPointVente) {
        this.idPointVente = idPointVente;
    }

    public UUID getIdPharmacie() {
        return idPharmacie;
    }

    public void setIdPharmacie(UUID idPharmacie) {
        this.idPharmacie = idPharmacie;
    }

    public String getNom() {
        return nom;
    }

    public void setNom(String nom) {
        this.nom = nom;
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

    public String getTelephone() {
        return telephone;
    }

    public void setTelephone(String telephone) {
        this.telephone = telephone;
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

}
