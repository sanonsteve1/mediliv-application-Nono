package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@Table(name = "recompense")
public class Recompense {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_recompense")
    private UUID idRecompense;

    @Column(name = "id_programme_fidelite", nullable = false)
    private UUID idProgrammeFidelite;

    @Column(name = "nom", nullable = false)
    private String nom;

    @Column(name = "description")
    private String description;

    @Column(name = "points_requis", nullable = false)
    private Integer pointsRequis;

    @Column(name = "type_recompense", nullable = false)
    private String typeRecompense;

    @Column(name = "valeur", nullable = false)
    private Long valeur;

    @Column(name = "date_debut", nullable = false)
    private OffsetDateTime dateDebut;

    @Column(name = "date_fin")
    private OffsetDateTime dateFin;

    @Column(name = "est_active", nullable = false)
    private Boolean estActive;

    @Column(name = "conditions_utilisation")
    private String conditionsUtilisation;

    @Column(name = "id_niveau_minimum")
    private UUID idNiveauMinimum;

    @Column(name = "date_creation", nullable = false)
    private OffsetDateTime dateCreation;

    public Recompense() {
    }

    public UUID getIdRecompense() {
        return idRecompense;
    }

    public void setIdRecompense(UUID idRecompense) {
        this.idRecompense = idRecompense;
    }

    public UUID getIdProgrammeFidelite() {
        return idProgrammeFidelite;
    }

    public void setIdProgrammeFidelite(UUID idProgrammeFidelite) {
        this.idProgrammeFidelite = idProgrammeFidelite;
    }

    public String getNom() {
        return nom;
    }

    public void setNom(String nom) {
        this.nom = nom;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public Integer getPointsRequis() {
        return pointsRequis;
    }

    public void setPointsRequis(Integer pointsRequis) {
        this.pointsRequis = pointsRequis;
    }

    public String getTypeRecompense() {
        return typeRecompense;
    }

    public void setTypeRecompense(String typeRecompense) {
        this.typeRecompense = typeRecompense;
    }

    public Long getValeur() {
        return valeur;
    }

    public void setValeur(Long valeur) {
        this.valeur = valeur;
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

    public Boolean getEstActive() {
        return estActive;
    }

    public void setEstActive(Boolean estActive) {
        this.estActive = estActive;
    }

    public String getConditionsUtilisation() {
        return conditionsUtilisation;
    }

    public void setConditionsUtilisation(String conditionsUtilisation) {
        this.conditionsUtilisation = conditionsUtilisation;
    }

    public UUID getIdNiveauMinimum() {
        return idNiveauMinimum;
    }

    public void setIdNiveauMinimum(UUID idNiveauMinimum) {
        this.idNiveauMinimum = idNiveauMinimum;
    }

    public OffsetDateTime getDateCreation() {
        return dateCreation;
    }

    public void setDateCreation(OffsetDateTime dateCreation) {
        this.dateCreation = dateCreation;
    }

}
