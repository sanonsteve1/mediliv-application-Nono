package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.DisponibiliteSpecialiste;
import java.util.UUID;
import java.time.LocalTime;

public class DisponibiliteSpecialisteDto {

    private UUID idDisponibilite;
    private UUID idSpecialiste;
    private Integer jourSemaine;
    private LocalTime heureDebut;
    private LocalTime heureFin;
    private Integer dureeCreneau;
    private Boolean estActive;

    public DisponibiliteSpecialisteDto() {
    }

    public DisponibiliteSpecialisteDto(DisponibiliteSpecialiste entity) {
        this.idDisponibilite = entity.getIdDisponibilite();
        this.idSpecialiste = entity.getIdSpecialiste();
        this.jourSemaine = entity.getJourSemaine();
        this.heureDebut = entity.getHeureDebut();
        this.heureFin = entity.getHeureFin();
        this.dureeCreneau = entity.getDureeCreneau();
        this.estActive = entity.getEstActive();
    }

    public UUID getIdDisponibilite() { return idDisponibilite; }
    public void setIdDisponibilite(UUID idDisponibilite) { this.idDisponibilite = idDisponibilite; }

    public UUID getIdSpecialiste() { return idSpecialiste; }
    public void setIdSpecialiste(UUID idSpecialiste) { this.idSpecialiste = idSpecialiste; }

    public Integer getJourSemaine() { return jourSemaine; }
    public void setJourSemaine(Integer jourSemaine) { this.jourSemaine = jourSemaine; }

    public LocalTime getHeureDebut() { return heureDebut; }
    public void setHeureDebut(LocalTime heureDebut) { this.heureDebut = heureDebut; }

    public LocalTime getHeureFin() { return heureFin; }
    public void setHeureFin(LocalTime heureFin) { this.heureFin = heureFin; }

    public Integer getDureeCreneau() { return dureeCreneau; }
    public void setDureeCreneau(Integer dureeCreneau) { this.dureeCreneau = dureeCreneau; }

    public Boolean getEstActive() { return estActive; }
    public void setEstActive(Boolean estActive) { this.estActive = estActive; }

}
