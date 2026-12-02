package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.CompteFidelite;
import java.util.UUID;
import java.time.OffsetDateTime;

public class CompteFideliteDto {

    private UUID idCompteFidelite;
    private UUID idUtilisateur;
    private UUID idProgrammeFidelite;
    private UUID idNiveauFidelite;
    private String numeroMembre;
    private Integer soldePoints;
    private Integer pointsEnAttente;
    private Integer totalPointsGagnes;
    private Integer totalPointsUtilises;
    private OffsetDateTime dateCreation;
    private OffsetDateTime dateModification;

    public CompteFideliteDto() {
    }

    public CompteFideliteDto(CompteFidelite entity) {
        this.idCompteFidelite = entity.getIdCompteFidelite();
        this.idUtilisateur = entity.getIdUtilisateur();
        this.idProgrammeFidelite = entity.getIdProgrammeFidelite();
        this.idNiveauFidelite = entity.getIdNiveauFidelite();
        this.numeroMembre = entity.getNumeroMembre();
        this.soldePoints = entity.getSoldePoints();
        this.pointsEnAttente = entity.getPointsEnAttente();
        this.totalPointsGagnes = entity.getTotalPointsGagnes();
        this.totalPointsUtilises = entity.getTotalPointsUtilises();
        this.dateCreation = entity.getDateCreation();
        this.dateModification = entity.getDateModification();
    }

    public UUID getIdCompteFidelite() { return idCompteFidelite; }
    public void setIdCompteFidelite(UUID idCompteFidelite) { this.idCompteFidelite = idCompteFidelite; }

    public UUID getIdUtilisateur() { return idUtilisateur; }
    public void setIdUtilisateur(UUID idUtilisateur) { this.idUtilisateur = idUtilisateur; }

    public UUID getIdProgrammeFidelite() { return idProgrammeFidelite; }
    public void setIdProgrammeFidelite(UUID idProgrammeFidelite) { this.idProgrammeFidelite = idProgrammeFidelite; }

    public UUID getIdNiveauFidelite() { return idNiveauFidelite; }
    public void setIdNiveauFidelite(UUID idNiveauFidelite) { this.idNiveauFidelite = idNiveauFidelite; }

    public String getNumeroMembre() { return numeroMembre; }
    public void setNumeroMembre(String numeroMembre) { this.numeroMembre = numeroMembre; }

    public Integer getSoldePoints() { return soldePoints; }
    public void setSoldePoints(Integer soldePoints) { this.soldePoints = soldePoints; }

    public Integer getPointsEnAttente() { return pointsEnAttente; }
    public void setPointsEnAttente(Integer pointsEnAttente) { this.pointsEnAttente = pointsEnAttente; }

    public Integer getTotalPointsGagnes() { return totalPointsGagnes; }
    public void setTotalPointsGagnes(Integer totalPointsGagnes) { this.totalPointsGagnes = totalPointsGagnes; }

    public Integer getTotalPointsUtilises() { return totalPointsUtilises; }
    public void setTotalPointsUtilises(Integer totalPointsUtilises) { this.totalPointsUtilises = totalPointsUtilises; }

    public OffsetDateTime getDateCreation() { return dateCreation; }
    public void setDateCreation(OffsetDateTime dateCreation) { this.dateCreation = dateCreation; }

    public OffsetDateTime getDateModification() { return dateModification; }
    public void setDateModification(OffsetDateTime dateModification) { this.dateModification = dateModification; }

}
