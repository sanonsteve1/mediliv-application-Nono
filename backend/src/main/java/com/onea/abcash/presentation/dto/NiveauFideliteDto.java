package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.NiveauFidelite;
import java.util.UUID;

public class NiveauFideliteDto {

    private UUID idNiveauFidelite;
    private UUID idProgrammeFidelite;
    private String nom;
    private Integer seuilMinimum;
    private String avantages;
    private String tauxBonus;
    private Integer ordreAffichage;
    private Boolean estActif;

    public NiveauFideliteDto() {
    }

    public NiveauFideliteDto(NiveauFidelite entity) {
        this.idNiveauFidelite = entity.getIdNiveauFidelite();
        this.idProgrammeFidelite = entity.getIdProgrammeFidelite();
        this.nom = entity.getNom();
        this.seuilMinimum = entity.getSeuilMinimum();
        this.avantages = entity.getAvantages();
        this.tauxBonus = entity.getTauxBonus();
        this.ordreAffichage = entity.getOrdreAffichage();
        this.estActif = entity.getEstActif();
    }

    public UUID getIdNiveauFidelite() { return idNiveauFidelite; }
    public void setIdNiveauFidelite(UUID idNiveauFidelite) { this.idNiveauFidelite = idNiveauFidelite; }

    public UUID getIdProgrammeFidelite() { return idProgrammeFidelite; }
    public void setIdProgrammeFidelite(UUID idProgrammeFidelite) { this.idProgrammeFidelite = idProgrammeFidelite; }

    public String getNom() { return nom; }
    public void setNom(String nom) { this.nom = nom; }

    public Integer getSeuilMinimum() { return seuilMinimum; }
    public void setSeuilMinimum(Integer seuilMinimum) { this.seuilMinimum = seuilMinimum; }

    public String getAvantages() { return avantages; }
    public void setAvantages(String avantages) { this.avantages = avantages; }

    public String getTauxBonus() { return tauxBonus; }
    public void setTauxBonus(String tauxBonus) { this.tauxBonus = tauxBonus; }

    public Integer getOrdreAffichage() { return ordreAffichage; }
    public void setOrdreAffichage(Integer ordreAffichage) { this.ordreAffichage = ordreAffichage; }

    public Boolean getEstActif() { return estActif; }
    public void setEstActif(Boolean estActif) { this.estActif = estActif; }

}
