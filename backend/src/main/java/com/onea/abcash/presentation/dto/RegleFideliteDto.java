package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.RegleFidelite;
import java.util.UUID;
import java.time.OffsetDateTime;

public class RegleFideliteDto {

    private UUID idRegleFidelite;
    private UUID idProgrammeFidelite;
    private Long montantParUnite;
    private Integer pointsParUnite;
    private Integer seuilEchangeMinimum;
    private Integer dureeValiditeJours;
    private Long montantCommandeMinimum;
    private Boolean estActive;
    private OffsetDateTime dateDebut;
    private OffsetDateTime dateFin;
    private OffsetDateTime dateCreation;

    public RegleFideliteDto() {
    }

    public RegleFideliteDto(RegleFidelite entity) {
        this.idRegleFidelite = entity.getIdRegleFidelite();
        this.idProgrammeFidelite = entity.getIdProgrammeFidelite();
        this.montantParUnite = entity.getMontantParUnite();
        this.pointsParUnite = entity.getPointsParUnite();
        this.seuilEchangeMinimum = entity.getSeuilEchangeMinimum();
        this.dureeValiditeJours = entity.getDureeValiditeJours();
        this.montantCommandeMinimum = entity.getMontantCommandeMinimum();
        this.estActive = entity.getEstActive();
        this.dateDebut = entity.getDateDebut();
        this.dateFin = entity.getDateFin();
        this.dateCreation = entity.getDateCreation();
    }

    public UUID getIdRegleFidelite() { return idRegleFidelite; }
    public void setIdRegleFidelite(UUID idRegleFidelite) { this.idRegleFidelite = idRegleFidelite; }

    public UUID getIdProgrammeFidelite() { return idProgrammeFidelite; }
    public void setIdProgrammeFidelite(UUID idProgrammeFidelite) { this.idProgrammeFidelite = idProgrammeFidelite; }

    public Long getMontantParUnite() { return montantParUnite; }
    public void setMontantParUnite(Long montantParUnite) { this.montantParUnite = montantParUnite; }

    public Integer getPointsParUnite() { return pointsParUnite; }
    public void setPointsParUnite(Integer pointsParUnite) { this.pointsParUnite = pointsParUnite; }

    public Integer getSeuilEchangeMinimum() { return seuilEchangeMinimum; }
    public void setSeuilEchangeMinimum(Integer seuilEchangeMinimum) { this.seuilEchangeMinimum = seuilEchangeMinimum; }

    public Integer getDureeValiditeJours() { return dureeValiditeJours; }
    public void setDureeValiditeJours(Integer dureeValiditeJours) { this.dureeValiditeJours = dureeValiditeJours; }

    public Long getMontantCommandeMinimum() { return montantCommandeMinimum; }
    public void setMontantCommandeMinimum(Long montantCommandeMinimum) { this.montantCommandeMinimum = montantCommandeMinimum; }

    public Boolean getEstActive() { return estActive; }
    public void setEstActive(Boolean estActive) { this.estActive = estActive; }

    public OffsetDateTime getDateDebut() { return dateDebut; }
    public void setDateDebut(OffsetDateTime dateDebut) { this.dateDebut = dateDebut; }

    public OffsetDateTime getDateFin() { return dateFin; }
    public void setDateFin(OffsetDateTime dateFin) { this.dateFin = dateFin; }

    public OffsetDateTime getDateCreation() { return dateCreation; }
    public void setDateCreation(OffsetDateTime dateCreation) { this.dateCreation = dateCreation; }

}
