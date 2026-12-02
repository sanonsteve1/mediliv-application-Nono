package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.AdresseUtilisateur;
import java.util.UUID;
import java.time.OffsetDateTime;

public class AdresseUtilisateurDto {

    private UUID idAdresse;
    private UUID idUtilisateur;
    private String libelle;
    private String nomDestinataire;
    private String telephone;
    private String pays;
    private String ville;
    private String commune;
    private String quartier;
    private String rue;
    private String indication;
    private String coordonnees;
    private Boolean estAdressePrincipale;
    private OffsetDateTime dateCreation;
    private OffsetDateTime dateModification;

    public AdresseUtilisateurDto() {
    }

    public AdresseUtilisateurDto(AdresseUtilisateur entity) {
        this.idAdresse = entity.getIdAdresse();
        this.idUtilisateur = entity.getIdUtilisateur();
        this.libelle = entity.getLibelle();
        this.nomDestinataire = entity.getNomDestinataire();
        this.telephone = entity.getTelephone();
        this.pays = entity.getPays();
        this.ville = entity.getVille();
        this.commune = entity.getCommune();
        this.quartier = entity.getQuartier();
        this.rue = entity.getRue();
        this.indication = entity.getIndication();
        this.coordonnees = entity.getCoordonnees();
        this.estAdressePrincipale = entity.getEstAdressePrincipale();
        this.dateCreation = entity.getDateCreation();
        this.dateModification = entity.getDateModification();
    }

    public UUID getIdAdresse() { return idAdresse; }
    public void setIdAdresse(UUID idAdresse) { this.idAdresse = idAdresse; }

    public UUID getIdUtilisateur() { return idUtilisateur; }
    public void setIdUtilisateur(UUID idUtilisateur) { this.idUtilisateur = idUtilisateur; }

    public String getLibelle() { return libelle; }
    public void setLibelle(String libelle) { this.libelle = libelle; }

    public String getNomDestinataire() { return nomDestinataire; }
    public void setNomDestinataire(String nomDestinataire) { this.nomDestinataire = nomDestinataire; }

    public String getTelephone() { return telephone; }
    public void setTelephone(String telephone) { this.telephone = telephone; }

    public String getPays() { return pays; }
    public void setPays(String pays) { this.pays = pays; }

    public String getVille() { return ville; }
    public void setVille(String ville) { this.ville = ville; }

    public String getCommune() { return commune; }
    public void setCommune(String commune) { this.commune = commune; }

    public String getQuartier() { return quartier; }
    public void setQuartier(String quartier) { this.quartier = quartier; }

    public String getRue() { return rue; }
    public void setRue(String rue) { this.rue = rue; }

    public String getIndication() { return indication; }
    public void setIndication(String indication) { this.indication = indication; }

    public String getCoordonnees() { return coordonnees; }
    public void setCoordonnees(String coordonnees) { this.coordonnees = coordonnees; }

    public Boolean getEstAdressePrincipale() { return estAdressePrincipale; }
    public void setEstAdressePrincipale(Boolean estAdressePrincipale) { this.estAdressePrincipale = estAdressePrincipale; }

    public OffsetDateTime getDateCreation() { return dateCreation; }
    public void setDateCreation(OffsetDateTime dateCreation) { this.dateCreation = dateCreation; }

    public OffsetDateTime getDateModification() { return dateModification; }
    public void setDateModification(OffsetDateTime dateModification) { this.dateModification = dateModification; }

}
