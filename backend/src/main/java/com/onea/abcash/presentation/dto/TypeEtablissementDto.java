package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.TypeEtablissement;
import java.util.UUID;

public class TypeEtablissementDto {

    private UUID idType;
    private String nom;
    private String description;

    public TypeEtablissementDto() {
    }

    public TypeEtablissementDto(TypeEtablissement entity) {
        this.idType = entity.getIdType();
        this.nom = entity.getNom();
        this.description = entity.getDescription();
    }

    public UUID getIdType() { return idType; }
    public void setIdType(UUID idType) { this.idType = idType; }

    public String getNom() { return nom; }
    public void setNom(String nom) { this.nom = nom; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

}
