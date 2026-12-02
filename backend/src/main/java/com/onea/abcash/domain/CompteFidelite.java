package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@Table(name = "compte_fidelite")
public class CompteFidelite {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_compte_fidelite")
    private UUID idCompteFidelite;

    @Column(name = "id_utilisateur", nullable = false)
    private UUID idUtilisateur;

    @Column(name = "id_programme_fidelite", nullable = false)
    private UUID idProgrammeFidelite;

    @Column(name = "id_niveau_fidelite")
    private UUID idNiveauFidelite;

    @Column(name = "numero_membre", nullable = false)
    private String numeroMembre;

    @Column(name = "solde_points", nullable = false)
    private Integer soldePoints;

    @Column(name = "points_en_attente", nullable = false)
    private Integer pointsEnAttente;

    @Column(name = "total_points_gagnes", nullable = false)
    private Integer totalPointsGagnes;

    @Column(name = "total_points_utilises", nullable = false)
    private Integer totalPointsUtilises;

    @Column(name = "date_creation", nullable = false)
    private OffsetDateTime dateCreation;

    @Column(name = "date_modification", nullable = false)
    private OffsetDateTime dateModification;

    public CompteFidelite() {
    }

    public UUID getIdCompteFidelite() {
        return idCompteFidelite;
    }

    public void setIdCompteFidelite(UUID idCompteFidelite) {
        this.idCompteFidelite = idCompteFidelite;
    }

    public UUID getIdUtilisateur() {
        return idUtilisateur;
    }

    public void setIdUtilisateur(UUID idUtilisateur) {
        this.idUtilisateur = idUtilisateur;
    }

    public UUID getIdProgrammeFidelite() {
        return idProgrammeFidelite;
    }

    public void setIdProgrammeFidelite(UUID idProgrammeFidelite) {
        this.idProgrammeFidelite = idProgrammeFidelite;
    }

    public UUID getIdNiveauFidelite() {
        return idNiveauFidelite;
    }

    public void setIdNiveauFidelite(UUID idNiveauFidelite) {
        this.idNiveauFidelite = idNiveauFidelite;
    }

    public String getNumeroMembre() {
        return numeroMembre;
    }

    public void setNumeroMembre(String numeroMembre) {
        this.numeroMembre = numeroMembre;
    }

    public Integer getSoldePoints() {
        return soldePoints;
    }

    public void setSoldePoints(Integer soldePoints) {
        this.soldePoints = soldePoints;
    }

    public Integer getPointsEnAttente() {
        return pointsEnAttente;
    }

    public void setPointsEnAttente(Integer pointsEnAttente) {
        this.pointsEnAttente = pointsEnAttente;
    }

    public Integer getTotalPointsGagnes() {
        return totalPointsGagnes;
    }

    public void setTotalPointsGagnes(Integer totalPointsGagnes) {
        this.totalPointsGagnes = totalPointsGagnes;
    }

    public Integer getTotalPointsUtilises() {
        return totalPointsUtilises;
    }

    public void setTotalPointsUtilises(Integer totalPointsUtilises) {
        this.totalPointsUtilises = totalPointsUtilises;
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
