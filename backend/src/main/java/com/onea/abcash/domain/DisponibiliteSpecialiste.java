package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;
import java.time.LocalTime;

@Entity
@Access(AccessType.FIELD)
@Table(name = "disponibilite_specialiste")
public class DisponibiliteSpecialiste {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_disponibilite")
    private UUID idDisponibilite;

    @Column(name = "id_specialiste", nullable = false)
    private UUID idSpecialiste;

    @Column(name = "jour_semaine", nullable = false)
    private Integer jourSemaine;

    @Column(name = "heure_debut", nullable = false)
    private LocalTime heureDebut;

    @Column(name = "heure_fin", nullable = false)
    private LocalTime heureFin;

    @Column(name = "duree_creneau", nullable = false)
    private Integer dureeCreneau;

    @Column(name = "est_active", nullable = false)
    private Boolean estActive;

    public DisponibiliteSpecialiste() {
    }

    public UUID getIdDisponibilite() {
        return idDisponibilite;
    }

    public void setIdDisponibilite(UUID idDisponibilite) {
        this.idDisponibilite = idDisponibilite;
    }

    public UUID getIdSpecialiste() {
        return idSpecialiste;
    }

    public void setIdSpecialiste(UUID idSpecialiste) {
        this.idSpecialiste = idSpecialiste;
    }

    public Integer getJourSemaine() {
        return jourSemaine;
    }

    public void setJourSemaine(Integer jourSemaine) {
        this.jourSemaine = jourSemaine;
    }

    public LocalTime getHeureDebut() {
        return heureDebut;
    }

    public void setHeureDebut(LocalTime heureDebut) {
        this.heureDebut = heureDebut;
    }

    public LocalTime getHeureFin() {
        return heureFin;
    }

    public void setHeureFin(LocalTime heureFin) {
        this.heureFin = heureFin;
    }

    public Integer getDureeCreneau() {
        return dureeCreneau;
    }

    public void setDureeCreneau(Integer dureeCreneau) {
        this.dureeCreneau = dureeCreneau;
    }

    public Boolean getEstActive() {
        return estActive;
    }

    public void setEstActive(Boolean estActive) {
        this.estActive = estActive;
    }

}
