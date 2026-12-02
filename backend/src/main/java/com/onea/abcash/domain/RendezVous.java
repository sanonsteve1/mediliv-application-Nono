package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@Table(name = "rendez_vous")
public class RendezVous {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_rendez_vous")
    private UUID idRendezVous;

    @Column(name = "numero_rendez_vous", nullable = false)
    private String numeroRendezVous;

    @Column(name = "id_utilisateur", nullable = false)
    private UUID idUtilisateur;

    @Column(name = "id_specialiste", nullable = false)
    private UUID idSpecialiste;

    @Column(name = "date_rendez_vous", nullable = false)
    private LocalDate dateRendezVous;

    @Column(name = "heure_debut", nullable = false)
    private LocalTime heureDebut;

    @Column(name = "heure_fin", nullable = false)
    private LocalTime heureFin;

    @Column(name = "motif")
    private String motif;

    @Column(name = "mode_consultation", nullable = false)
    private String modeConsultation;

    @Column(name = "statut", nullable = false)
    private String statut;

    @Column(name = "montant")
    private Long montant;

    @Column(name = "date_creation", nullable = false)
    private OffsetDateTime dateCreation;

    @Column(name = "date_modification", nullable = false)
    private OffsetDateTime dateModification;

    public RendezVous() {
    }

    public UUID getIdRendezVous() {
        return idRendezVous;
    }

    public void setIdRendezVous(UUID idRendezVous) {
        this.idRendezVous = idRendezVous;
    }

    public String getNumeroRendezVous() {
        return numeroRendezVous;
    }

    public void setNumeroRendezVous(String numeroRendezVous) {
        this.numeroRendezVous = numeroRendezVous;
    }

    public UUID getIdUtilisateur() {
        return idUtilisateur;
    }

    public void setIdUtilisateur(UUID idUtilisateur) {
        this.idUtilisateur = idUtilisateur;
    }

    public UUID getIdSpecialiste() {
        return idSpecialiste;
    }

    public void setIdSpecialiste(UUID idSpecialiste) {
        this.idSpecialiste = idSpecialiste;
    }

    public LocalDate getDateRendezVous() {
        return dateRendezVous;
    }

    public void setDateRendezVous(LocalDate dateRendezVous) {
        this.dateRendezVous = dateRendezVous;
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

    public String getMotif() {
        return motif;
    }

    public void setMotif(String motif) {
        this.motif = motif;
    }

    public String getModeConsultation() {
        return modeConsultation;
    }

    public void setModeConsultation(String modeConsultation) {
        this.modeConsultation = modeConsultation;
    }

    public String getStatut() {
        return statut;
    }

    public void setStatut(String statut) {
        this.statut = statut;
    }

    public Long getMontant() {
        return montant;
    }

    public void setMontant(Long montant) {
        this.montant = montant;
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
