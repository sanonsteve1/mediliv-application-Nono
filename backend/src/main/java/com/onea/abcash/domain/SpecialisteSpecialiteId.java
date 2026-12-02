package com.onea.abcash.domain;

import java.io.Serializable;
import java.util.Objects;
import java.util.UUID;

public class SpecialisteSpecialiteId implements Serializable {

    private static final long serialVersionUID = 1L;

    private UUID idSpecialiste;
    private UUID idSpecialite;

    public SpecialisteSpecialiteId() {
    }

    public SpecialisteSpecialiteId(UUID idSpecialiste, UUID idSpecialite) {
        this.idSpecialiste = idSpecialiste;
        this.idSpecialite = idSpecialite;
    }

    public UUID getIdSpecialiste() { return idSpecialiste; }
    public void setIdSpecialiste(UUID idSpecialiste) { this.idSpecialiste = idSpecialiste; }

    public UUID getIdSpecialite() { return idSpecialite; }
    public void setIdSpecialite(UUID idSpecialite) { this.idSpecialite = idSpecialite; }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof SpecialisteSpecialiteId that)) return false;
        return Objects.equals(idSpecialiste, that.idSpecialiste) && Objects.equals(idSpecialite, that.idSpecialite);
    }

    @Override
    public int hashCode() {
        return Objects.hash(idSpecialiste, idSpecialite);
    }
}
