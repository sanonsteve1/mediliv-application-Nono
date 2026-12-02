package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.PersonnelPharmacie;
import java.util.UUID;
import java.time.OffsetDateTime;

public class PersonnelPharmacieDto {

    private UUID idPersonnel;
    private UUID idUtilisateur;
    private UUID idPharmacie;
    private UUID idPointVente;
    private String fonction;
    private String statut;
    private OffsetDateTime dateCreation;

    public PersonnelPharmacieDto() {
    }

    public PersonnelPharmacieDto(PersonnelPharmacie entity) {
        this.idPersonnel = entity.getIdPersonnel();
        this.idUtilisateur = entity.getIdUtilisateur();
        this.idPharmacie = entity.getIdPharmacie();
        this.idPointVente = entity.getIdPointVente();
        this.fonction = entity.getFonction();
        this.statut = entity.getStatut();
        this.dateCreation = entity.getDateCreation();
    }

    public UUID getIdPersonnel() { return idPersonnel; }
    public void setIdPersonnel(UUID idPersonnel) { this.idPersonnel = idPersonnel; }

    public UUID getIdUtilisateur() { return idUtilisateur; }
    public void setIdUtilisateur(UUID idUtilisateur) { this.idUtilisateur = idUtilisateur; }

    public UUID getIdPharmacie() { return idPharmacie; }
    public void setIdPharmacie(UUID idPharmacie) { this.idPharmacie = idPharmacie; }

    public UUID getIdPointVente() { return idPointVente; }
    public void setIdPointVente(UUID idPointVente) { this.idPointVente = idPointVente; }

    public String getFonction() { return fonction; }
    public void setFonction(String fonction) { this.fonction = fonction; }

    public String getStatut() { return statut; }
    public void setStatut(String statut) { this.statut = statut; }

    public OffsetDateTime getDateCreation() { return dateCreation; }
    public void setDateCreation(OffsetDateTime dateCreation) { this.dateCreation = dateCreation; }

}
