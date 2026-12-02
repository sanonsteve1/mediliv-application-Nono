package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;

@Entity
@Access(AccessType.FIELD)
@Table(name = "specialiste_specialite")
@IdClass(SpecialisteSpecialiteId.class)
public class SpecialisteSpecialite {

    @Id
    @Column(name = "id_specialiste")
    private UUID idSpecialiste;

    @Id
    @Column(name = "id_specialite")
    private UUID idSpecialite;

    public SpecialisteSpecialite() {
    }

    public UUID getIdSpecialiste() {
        return idSpecialiste;
    }

    public void setIdSpecialiste(UUID idSpecialiste) {
        this.idSpecialiste = idSpecialiste;
    }

    public UUID getIdSpecialite() {
        return idSpecialite;
    }

    public void setIdSpecialite(UUID idSpecialite) {
        this.idSpecialite = idSpecialite;
    }

}
