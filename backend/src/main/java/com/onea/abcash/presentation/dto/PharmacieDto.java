package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.Pharmacie;
import java.util.UUID;
import java.time.OffsetDateTime;

public class PharmacieDto {

    private UUID idPharmacie;
    private String nomPharmacie;
    private String numeroAgrement;
    private String telephone;
    private String courriel;
    private String pays;
    private String ville;
    private String commune;
    private String quartier;
    private String adresse;
    private String coordonnees;
    private String horaires;
    private String statut;
    private OffsetDateTime dateCreation;

    public PharmacieDto() {
    }

    public PharmacieDto(Pharmacie entity) {
        this.idPharmacie = entity.getIdPharmacie();
        this.nomPharmacie = entity.getNomPharmacie();
        this.numeroAgrement = entity.getNumeroAgrement();
        this.telephone = entity.getTelephone();
        this.courriel = entity.getCourriel();
        this.pays = entity.getPays();
        this.ville = entity.getVille();
        this.commune = entity.getCommune();
        this.quartier = entity.getQuartier();
        this.adresse = entity.getAdresse();
        this.coordonnees = entity.getCoordonnees();
        this.horaires = entity.getHoraires();
        this.statut = entity.getStatut();
        this.dateCreation = entity.getDateCreation();
    }

    public UUID getIdPharmacie() { return idPharmacie; }
    public void setIdPharmacie(UUID idPharmacie) { this.idPharmacie = idPharmacie; }

    public String getNomPharmacie() { return nomPharmacie; }
    public void setNomPharmacie(String nomPharmacie) { this.nomPharmacie = nomPharmacie; }

    public String getNumeroAgrement() { return numeroAgrement; }
    public void setNumeroAgrement(String numeroAgrement) { this.numeroAgrement = numeroAgrement; }

    public String getTelephone() { return telephone; }
    public void setTelephone(String telephone) { this.telephone = telephone; }

    public String getCourriel() { return courriel; }
    public void setCourriel(String courriel) { this.courriel = courriel; }

    public String getPays() { return pays; }
    public void setPays(String pays) { this.pays = pays; }

    public String getVille() { return ville; }
    public void setVille(String ville) { this.ville = ville; }

    public String getCommune() { return commune; }
    public void setCommune(String commune) { this.commune = commune; }

    public String getQuartier() { return quartier; }
    public void setQuartier(String quartier) { this.quartier = quartier; }

    public String getAdresse() { return adresse; }
    public void setAdresse(String adresse) { this.adresse = adresse; }

    public String getCoordonnees() { return coordonnees; }
    public void setCoordonnees(String coordonnees) { this.coordonnees = coordonnees; }

    public String getHoraires() { return horaires; }
    public void setHoraires(String horaires) { this.horaires = horaires; }

    public String getStatut() { return statut; }
    public void setStatut(String statut) { this.statut = statut; }

    public OffsetDateTime getDateCreation() { return dateCreation; }
    public void setDateCreation(OffsetDateTime dateCreation) { this.dateCreation = dateCreation; }

}
