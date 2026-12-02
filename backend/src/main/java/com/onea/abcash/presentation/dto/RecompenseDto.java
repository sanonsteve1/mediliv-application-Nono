package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.Recompense;
import java.util.UUID;
import java.time.OffsetDateTime;

public class RecompenseDto {

    private UUID idRecompense;
    private UUID idProgrammeFidelite;
    private String nom;
    private String description;
    private Integer pointsRequis;
    private String typeRecompense;
    private Long valeur;
    private OffsetDateTime dateDebut;
    private OffsetDateTime dateFin;
    private Boolean estActive;
    private String conditionsUtilisation;
    private UUID idNiveauMinimum;
    private OffsetDateTime dateCreation;

    public RecompenseDto() {
    }

    public RecompenseDto(Recompense entity) {
        this.idRecompense = entity.getIdRecompense();
        this.idProgrammeFidelite = entity.getIdProgrammeFidelite();
        this.nom = entity.getNom();
        this.description = entity.getDescription();
        this.pointsRequis = entity.getPointsRequis();
        this.typeRecompense = entity.getTypeRecompense();
        this.valeur = entity.getValeur();
        this.dateDebut = entity.getDateDebut();
        this.dateFin = entity.getDateFin();
        this.estActive = entity.getEstActive();
        this.conditionsUtilisation = entity.getConditionsUtilisation();
        this.idNiveauMinimum = entity.getIdNiveauMinimum();
        this.dateCreation = entity.getDateCreation();
    }

    public UUID getIdRecompense() { return idRecompense; }
    public void setIdRecompense(UUID idRecompense) { this.idRecompense = idRecompense; }

    public UUID getIdProgrammeFidelite() { return idProgrammeFidelite; }
    public void setIdProgrammeFidelite(UUID idProgrammeFidelite) { this.idProgrammeFidelite = idProgrammeFidelite; }

    public String getNom() { return nom; }
    public void setNom(String nom) { this.nom = nom; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public Integer getPointsRequis() { return pointsRequis; }
    public void setPointsRequis(Integer pointsRequis) { this.pointsRequis = pointsRequis; }

    public String getTypeRecompense() { return typeRecompense; }
    public void setTypeRecompense(String typeRecompense) { this.typeRecompense = typeRecompense; }

    public Long getValeur() { return valeur; }
    public void setValeur(Long valeur) { this.valeur = valeur; }

    public OffsetDateTime getDateDebut() { return dateDebut; }
    public void setDateDebut(OffsetDateTime dateDebut) { this.dateDebut = dateDebut; }

    public OffsetDateTime getDateFin() { return dateFin; }
    public void setDateFin(OffsetDateTime dateFin) { this.dateFin = dateFin; }

    public Boolean getEstActive() { return estActive; }
    public void setEstActive(Boolean estActive) { this.estActive = estActive; }

    public String getConditionsUtilisation() { return conditionsUtilisation; }
    public void setConditionsUtilisation(String conditionsUtilisation) { this.conditionsUtilisation = conditionsUtilisation; }

    public UUID getIdNiveauMinimum() { return idNiveauMinimum; }
    public void setIdNiveauMinimum(UUID idNiveauMinimum) { this.idNiveauMinimum = idNiveauMinimum; }

    public OffsetDateTime getDateCreation() { return dateCreation; }
    public void setDateCreation(OffsetDateTime dateCreation) { this.dateCreation = dateCreation; }

}
