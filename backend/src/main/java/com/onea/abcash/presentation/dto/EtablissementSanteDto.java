package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.EtablissementSante;
import java.util.UUID;
import java.time.OffsetDateTime;

public class EtablissementSanteDto {

    private UUID idEtablissement;
    private UUID idType;
    private String nom;
    private String telephone;
    private String courriel;
    private String adresse;
    private String ville;
    private String commune;
    private String coordonnees;
    private String horaires;
    private String services;
    private String statutValidation;
    private OffsetDateTime dateVerification;
    private OffsetDateTime dateCreation;

    public EtablissementSanteDto() {
    }

    public EtablissementSanteDto(EtablissementSante entity) {
        this.idEtablissement = entity.getIdEtablissement();
        this.idType = entity.getIdType();
        this.nom = entity.getNom();
        this.telephone = entity.getTelephone();
        this.courriel = entity.getCourriel();
        this.adresse = entity.getAdresse();
        this.ville = entity.getVille();
        this.commune = entity.getCommune();
        this.coordonnees = entity.getCoordonnees();
        this.horaires = entity.getHoraires();
        this.services = entity.getServices();
        this.statutValidation = entity.getStatutValidation();
        this.dateVerification = entity.getDateVerification();
        this.dateCreation = entity.getDateCreation();
    }

    public UUID getIdEtablissement() { return idEtablissement; }
    public void setIdEtablissement(UUID idEtablissement) { this.idEtablissement = idEtablissement; }

    public UUID getIdType() { return idType; }
    public void setIdType(UUID idType) { this.idType = idType; }

    public String getNom() { return nom; }
    public void setNom(String nom) { this.nom = nom; }

    public String getTelephone() { return telephone; }
    public void setTelephone(String telephone) { this.telephone = telephone; }

    public String getCourriel() { return courriel; }
    public void setCourriel(String courriel) { this.courriel = courriel; }

    public String getAdresse() { return adresse; }
    public void setAdresse(String adresse) { this.adresse = adresse; }

    public String getVille() { return ville; }
    public void setVille(String ville) { this.ville = ville; }

    public String getCommune() { return commune; }
    public void setCommune(String commune) { this.commune = commune; }

    public String getCoordonnees() { return coordonnees; }
    public void setCoordonnees(String coordonnees) { this.coordonnees = coordonnees; }

    public String getHoraires() { return horaires; }
    public void setHoraires(String horaires) { this.horaires = horaires; }

    public String getServices() { return services; }
    public void setServices(String services) { this.services = services; }

    public String getStatutValidation() { return statutValidation; }
    public void setStatutValidation(String statutValidation) { this.statutValidation = statutValidation; }

    public OffsetDateTime getDateVerification() { return dateVerification; }
    public void setDateVerification(OffsetDateTime dateVerification) { this.dateVerification = dateVerification; }

    public OffsetDateTime getDateCreation() { return dateCreation; }
    public void setDateCreation(OffsetDateTime dateCreation) { this.dateCreation = dateCreation; }

}
