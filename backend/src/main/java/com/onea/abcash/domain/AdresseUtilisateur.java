package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@Table(name = "adresse_utilisateur")
public class AdresseUtilisateur {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_adresse")
    private UUID idAdresse;

    @Column(name = "id_utilisateur", nullable = false)
    private UUID idUtilisateur;

    @Column(name = "libelle", nullable = false)
    private String libelle;

    @Column(name = "nom_destinataire")
    private String nomDestinataire;

    @Column(name = "telephone")
    private String telephone;

    @Column(name = "pays", nullable = false)
    private String pays;

    @Column(name = "ville", nullable = false)
    private String ville;

    @Column(name = "commune")
    private String commune;

    @Column(name = "quartier")
    private String quartier;

    @Column(name = "rue")
    private String rue;

    @Column(name = "indication")
    private String indication;

    // Sans cette conversion, PostgreSQL refuse le texte (même nul) dans une colonne geography.
    @Column(name = "coordonnees", columnDefinition = "geography(Point,4326)")
    @org.hibernate.annotations.ColumnTransformer(write = "?::geography")
    private String coordonnees;

    @Column(name = "est_adresse_principale", nullable = false)
    private Boolean estAdressePrincipale;

    @Column(name = "date_creation", nullable = false)
    private OffsetDateTime dateCreation;

    @Column(name = "date_modification", nullable = false)
    private OffsetDateTime dateModification;

    public AdresseUtilisateur() {
    }

    public UUID getIdAdresse() {
        return idAdresse;
    }

    public void setIdAdresse(UUID idAdresse) {
        this.idAdresse = idAdresse;
    }

    public UUID getIdUtilisateur() {
        return idUtilisateur;
    }

    public void setIdUtilisateur(UUID idUtilisateur) {
        this.idUtilisateur = idUtilisateur;
    }

    public String getLibelle() {
        return libelle;
    }

    public void setLibelle(String libelle) {
        this.libelle = libelle;
    }

    public String getNomDestinataire() {
        return nomDestinataire;
    }

    public void setNomDestinataire(String nomDestinataire) {
        this.nomDestinataire = nomDestinataire;
    }

    public String getTelephone() {
        return telephone;
    }

    public void setTelephone(String telephone) {
        this.telephone = telephone;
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

    public String getRue() {
        return rue;
    }

    public void setRue(String rue) {
        this.rue = rue;
    }

    public String getIndication() {
        return indication;
    }

    public void setIndication(String indication) {
        this.indication = indication;
    }

    public String getCoordonnees() {
        return coordonnees;
    }

    public void setCoordonnees(String coordonnees) {
        this.coordonnees = coordonnees;
    }

    public Boolean getEstAdressePrincipale() {
        return estAdressePrincipale;
    }

    public void setEstAdressePrincipale(Boolean estAdressePrincipale) {
        this.estAdressePrincipale = estAdressePrincipale;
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
