package com.onea.abcash.domain;

import jakarta.persistence.*;
import org.hibernate.annotations.DynamicInsert;
import org.hibernate.annotations.DynamicUpdate;
import java.util.UUID;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@DynamicInsert
@DynamicUpdate
@Table(name = "livraison")
public class Livraison {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_livraison")
    private UUID idLivraison;

    @Column(name = "id_commande", nullable = false)
    private UUID idCommande;

    @Column(name = "nom_livreur")
    private String nomLivreur;

    @Column(name = "telephone_livreur")
    private String telephoneLivreur;

    @Column(name = "adresse_livraison", nullable = false)
    private String adresseLivraison;

    // Sans cette conversion, PostgreSQL refuse le texte (même nul) dans une colonne geography.
    @Column(name = "coordonnees_destination", columnDefinition = "geography(Point,4326)")
    @org.hibernate.annotations.ColumnTransformer(write = "?::geography")
    private String coordonneesDestination;

    @Column(name = "frais", nullable = false)
    private Long frais;

    @Column(name = "statut_livraison", nullable = false)
    private String statutLivraison;

    @Column(name = "date_prise_en_charge")
    private OffsetDateTime datePriseEnCharge;

    @Column(name = "date_livraison")
    private OffsetDateTime dateLivraison;

    @Column(name = "date_creation", nullable = false)
    private OffsetDateTime dateCreation;

    public Livraison() {
    }

    public UUID getIdLivraison() {
        return idLivraison;
    }

    public void setIdLivraison(UUID idLivraison) {
        this.idLivraison = idLivraison;
    }

    public UUID getIdCommande() {
        return idCommande;
    }

    public void setIdCommande(UUID idCommande) {
        this.idCommande = idCommande;
    }

    public String getNomLivreur() {
        return nomLivreur;
    }

    public void setNomLivreur(String nomLivreur) {
        this.nomLivreur = nomLivreur;
    }

    public String getTelephoneLivreur() {
        return telephoneLivreur;
    }

    public void setTelephoneLivreur(String telephoneLivreur) {
        this.telephoneLivreur = telephoneLivreur;
    }

    public String getAdresseLivraison() {
        return adresseLivraison;
    }

    public void setAdresseLivraison(String adresseLivraison) {
        this.adresseLivraison = adresseLivraison;
    }

    public String getCoordonneesDestination() {
        return coordonneesDestination;
    }

    public void setCoordonneesDestination(String coordonneesDestination) {
        this.coordonneesDestination = coordonneesDestination;
    }

    public Long getFrais() {
        return frais;
    }

    public void setFrais(Long frais) {
        this.frais = frais;
    }

    public String getStatutLivraison() {
        return statutLivraison;
    }

    public void setStatutLivraison(String statutLivraison) {
        this.statutLivraison = statutLivraison;
    }

    public OffsetDateTime getDatePriseEnCharge() {
        return datePriseEnCharge;
    }

    public void setDatePriseEnCharge(OffsetDateTime datePriseEnCharge) {
        this.datePriseEnCharge = datePriseEnCharge;
    }

    public OffsetDateTime getDateLivraison() {
        return dateLivraison;
    }

    public void setDateLivraison(OffsetDateTime dateLivraison) {
        this.dateLivraison = dateLivraison;
    }

    public OffsetDateTime getDateCreation() {
        return dateCreation;
    }

    public void setDateCreation(OffsetDateTime dateCreation) {
        this.dateCreation = dateCreation;
    }

}
