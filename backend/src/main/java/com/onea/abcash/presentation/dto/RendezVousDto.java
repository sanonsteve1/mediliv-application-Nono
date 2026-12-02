package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.RendezVous;
import java.util.UUID;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.OffsetDateTime;

public class RendezVousDto {

    private UUID idRendezVous;
    private String numeroRendezVous;
    private UUID idUtilisateur;
    private UUID idSpecialiste;
    private LocalDate dateRendezVous;
    private LocalTime heureDebut;
    private LocalTime heureFin;
    private String motif;
    private String modeConsultation;
    private String statut;
    private Long montant;
    private OffsetDateTime dateCreation;
    private OffsetDateTime dateModification;

    public RendezVousDto() {
    }

    public RendezVousDto(RendezVous entity) {
        this.idRendezVous = entity.getIdRendezVous();
        this.numeroRendezVous = entity.getNumeroRendezVous();
        this.idUtilisateur = entity.getIdUtilisateur();
        this.idSpecialiste = entity.getIdSpecialiste();
        this.dateRendezVous = entity.getDateRendezVous();
        this.heureDebut = entity.getHeureDebut();
        this.heureFin = entity.getHeureFin();
        this.motif = entity.getMotif();
        this.modeConsultation = entity.getModeConsultation();
        this.statut = entity.getStatut();
        this.montant = entity.getMontant();
        this.dateCreation = entity.getDateCreation();
        this.dateModification = entity.getDateModification();
    }

    public UUID getIdRendezVous() { return idRendezVous; }
    public void setIdRendezVous(UUID idRendezVous) { this.idRendezVous = idRendezVous; }

    public String getNumeroRendezVous() { return numeroRendezVous; }
    public void setNumeroRendezVous(String numeroRendezVous) { this.numeroRendezVous = numeroRendezVous; }

    public UUID getIdUtilisateur() { return idUtilisateur; }
    public void setIdUtilisateur(UUID idUtilisateur) { this.idUtilisateur = idUtilisateur; }

    public UUID getIdSpecialiste() { return idSpecialiste; }
    public void setIdSpecialiste(UUID idSpecialiste) { this.idSpecialiste = idSpecialiste; }

    public LocalDate getDateRendezVous() { return dateRendezVous; }
    public void setDateRendezVous(LocalDate dateRendezVous) { this.dateRendezVous = dateRendezVous; }

    public LocalTime getHeureDebut() { return heureDebut; }
    public void setHeureDebut(LocalTime heureDebut) { this.heureDebut = heureDebut; }

    public LocalTime getHeureFin() { return heureFin; }
    public void setHeureFin(LocalTime heureFin) { this.heureFin = heureFin; }

    public String getMotif() { return motif; }
    public void setMotif(String motif) { this.motif = motif; }

    public String getModeConsultation() { return modeConsultation; }
    public void setModeConsultation(String modeConsultation) { this.modeConsultation = modeConsultation; }

    public String getStatut() { return statut; }
    public void setStatut(String statut) { this.statut = statut; }

    public Long getMontant() { return montant; }
    public void setMontant(Long montant) { this.montant = montant; }

    public OffsetDateTime getDateCreation() { return dateCreation; }
    public void setDateCreation(OffsetDateTime dateCreation) { this.dateCreation = dateCreation; }

    public OffsetDateTime getDateModification() { return dateModification; }
    public void setDateModification(OffsetDateTime dateModification) { this.dateModification = dateModification; }

}
