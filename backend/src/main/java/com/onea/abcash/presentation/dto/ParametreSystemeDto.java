package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.ParametreSysteme;
import java.util.UUID;
import java.time.OffsetDateTime;

public class ParametreSystemeDto {

    private UUID idParametre;
    private String cle;
    private String valeur;
    private String description;
    private OffsetDateTime dateModification;

    public ParametreSystemeDto() {
    }

    public ParametreSystemeDto(ParametreSysteme entity) {
        this.idParametre = entity.getIdParametre();
        this.cle = entity.getCle();
        this.valeur = entity.getValeur();
        this.description = entity.getDescription();
        this.dateModification = entity.getDateModification();
    }

    public UUID getIdParametre() { return idParametre; }
    public void setIdParametre(UUID idParametre) { this.idParametre = idParametre; }

    public String getCle() { return cle; }
    public void setCle(String cle) { this.cle = cle; }

    public String getValeur() { return valeur; }
    public void setValeur(String valeur) { this.valeur = valeur; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public OffsetDateTime getDateModification() { return dateModification; }
    public void setDateModification(OffsetDateTime dateModification) { this.dateModification = dateModification; }

}
