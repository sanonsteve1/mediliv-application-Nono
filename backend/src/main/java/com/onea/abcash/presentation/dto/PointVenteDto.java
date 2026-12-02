package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.PointVente;
import java.util.UUID;
import java.time.OffsetDateTime;

public class PointVenteDto {

    private UUID idPointVente;
    private UUID idPharmacie;
    private String nom;
    private String adresse;
    private String coordonnees;
    private String telephone;
    private Boolean estActif;
    private OffsetDateTime dateCreation;

    public PointVenteDto() {
    }

    public PointVenteDto(PointVente entity) {
        this.idPointVente = entity.getIdPointVente();
        this.idPharmacie = entity.getIdPharmacie();
        this.nom = entity.getNom();
        this.adresse = entity.getAdresse();
        this.coordonnees = entity.getCoordonnees();
        this.telephone = entity.getTelephone();
        this.estActif = entity.getEstActif();
        this.dateCreation = entity.getDateCreation();
    }

    public UUID getIdPointVente() { return idPointVente; }
    public void setIdPointVente(UUID idPointVente) { this.idPointVente = idPointVente; }

    public UUID getIdPharmacie() { return idPharmacie; }
    public void setIdPharmacie(UUID idPharmacie) { this.idPharmacie = idPharmacie; }

    public String getNom() { return nom; }
    public void setNom(String nom) { this.nom = nom; }

    public String getAdresse() { return adresse; }
    public void setAdresse(String adresse) { this.adresse = adresse; }

    public String getCoordonnees() { return coordonnees; }
    public void setCoordonnees(String coordonnees) { this.coordonnees = coordonnees; }

    public String getTelephone() { return telephone; }
    public void setTelephone(String telephone) { this.telephone = telephone; }

    public Boolean getEstActif() { return estActif; }
    public void setEstActif(Boolean estActif) { this.estActif = estActif; }

    public OffsetDateTime getDateCreation() { return dateCreation; }
    public void setDateCreation(OffsetDateTime dateCreation) { this.dateCreation = dateCreation; }

}
