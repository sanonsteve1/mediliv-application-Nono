package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;

@Entity
@Access(AccessType.FIELD)
@Table(name = "niveau_fidelite")
public class NiveauFidelite {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_niveau_fidelite")
    private UUID idNiveauFidelite;

    @Column(name = "id_programme_fidelite", nullable = false)
    private UUID idProgrammeFidelite;

    @Column(name = "nom", nullable = false)
    private String nom;

    @Column(name = "seuil_minimum", nullable = false)
    private Integer seuilMinimum;

    @Column(name = "avantages", columnDefinition = "jsonb")
    private String avantages;

    @Column(name = "taux_bonus", nullable = false)
    private String tauxBonus;

    @Column(name = "ordre_affichage", nullable = false)
    private Integer ordreAffichage;

    @Column(name = "est_actif", nullable = false)
    private Boolean estActif;

    public NiveauFidelite() {
    }

    public UUID getIdNiveauFidelite() {
        return idNiveauFidelite;
    }

    public void setIdNiveauFidelite(UUID idNiveauFidelite) {
        this.idNiveauFidelite = idNiveauFidelite;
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

    public Integer getSeuilMinimum() {
        return seuilMinimum;
    }

    public void setSeuilMinimum(Integer seuilMinimum) {
        this.seuilMinimum = seuilMinimum;
    }

    public String getAvantages() {
        return avantages;
    }

    public void setAvantages(String avantages) {
        this.avantages = avantages;
    }

    public String getTauxBonus() {
        return tauxBonus;
    }

    public void setTauxBonus(String tauxBonus) {
        this.tauxBonus = tauxBonus;
    }

    public Integer getOrdreAffichage() {
        return ordreAffichage;
    }

    public void setOrdreAffichage(Integer ordreAffichage) {
        this.ordreAffichage = ordreAffichage;
    }

    public Boolean getEstActif() {
        return estActif;
    }

    public void setEstActif(Boolean estActif) {
        this.estActif = estActif;
    }

}
