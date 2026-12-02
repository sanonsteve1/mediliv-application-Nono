package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.SpecialisteSpecialite;
import java.util.UUID;

public class SpecialisteSpecialiteDto {

    private UUID idSpecialiste;
    private UUID idSpecialite;

    public SpecialisteSpecialiteDto() {
    }

    public SpecialisteSpecialiteDto(SpecialisteSpecialite entity) {
        this.idSpecialiste = entity.getIdSpecialiste();
        this.idSpecialite = entity.getIdSpecialite();
    }

    public UUID getIdSpecialiste() { return idSpecialiste; }
    public void setIdSpecialiste(UUID idSpecialiste) { this.idSpecialiste = idSpecialiste; }

    public UUID getIdSpecialite() { return idSpecialite; }
    public void setIdSpecialite(UUID idSpecialite) { this.idSpecialite = idSpecialite; }

}
