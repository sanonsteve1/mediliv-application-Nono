package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@Table(name = "regle_fidelite")
public class RegleFidelite {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_regle_fidelite")
    private UUID idRegleFidelite;

    @Column(name = "id_programme_fidelite", nullable = false)
    private UUID idProgrammeFidelite;

    @Column(name = "montant_par_unite", nullable = false)
    private Long montantParUnite;

    @Column(name = "points_par_unite", nullable = false)
    private Integer pointsParUnite;

    @Column(name = "seuil_echange_minimum", nullable = false)
    private Integer seuilEchangeMinimum;

    @Column(name = "duree_validite_jours", nullable = false)
    private Integer dureeValiditeJours;

    @Column(name = "montant_commande_minimum", nullable = false)
    private Long montantCommandeMinimum;

    @Column(name = "est_active", nullable = false)
    private Boolean estActive;

    @Column(name = "date_debut", nullable = false)
    private OffsetDateTime dateDebut;

    @Column(name = "date_fin")
    private OffsetDateTime dateFin;

    @Column(name = "date_creation", nullable = false)
    private OffsetDateTime dateCreation;

    public RegleFidelite() {
    }

    public UUID getIdRegleFidelite() {
        return idRegleFidelite;
    }

    public void setIdRegleFidelite(UUID idRegleFidelite) {
        this.idRegleFidelite = idRegleFidelite;
    }

    public UUID getIdProgrammeFidelite() {
        return idProgrammeFidelite;
    }

    public void setIdProgrammeFidelite(UUID idProgrammeFidelite) {
        this.idProgrammeFidelite = idProgrammeFidelite;
    }

    public Long getMontantParUnite() {
        return montantParUnite;
    }

    public void setMontantParUnite(Long montantParUnite) {
        this.montantParUnite = montantParUnite;
    }

    public Integer getPointsParUnite() {
        return pointsParUnite;
    }

    public void setPointsParUnite(Integer pointsParUnite) {
        this.pointsParUnite = pointsParUnite;
    }

    public Integer getSeuilEchangeMinimum() {
        return seuilEchangeMinimum;
    }

    public void setSeuilEchangeMinimum(Integer seuilEchangeMinimum) {
        this.seuilEchangeMinimum = seuilEchangeMinimum;
    }

    public Integer getDureeValiditeJours() {
        return dureeValiditeJours;
    }

    public void setDureeValiditeJours(Integer dureeValiditeJours) {
        this.dureeValiditeJours = dureeValiditeJours;
    }

    public Long getMontantCommandeMinimum() {
        return montantCommandeMinimum;
    }

    public void setMontantCommandeMinimum(Long montantCommandeMinimum) {
        this.montantCommandeMinimum = montantCommandeMinimum;
    }

    public Boolean getEstActive() {
        return estActive;
    }

    public void setEstActive(Boolean estActive) {
        this.estActive = estActive;
    }

    public OffsetDateTime getDateDebut() {
        return dateDebut;
    }

    public void setDateDebut(OffsetDateTime dateDebut) {
        this.dateDebut = dateDebut;
    }

    public OffsetDateTime getDateFin() {
        return dateFin;
    }

    public void setDateFin(OffsetDateTime dateFin) {
        this.dateFin = dateFin;
    }

    public OffsetDateTime getDateCreation() {
        return dateCreation;
    }

    public void setDateCreation(OffsetDateTime dateCreation) {
        this.dateCreation = dateCreation;
    }

}
