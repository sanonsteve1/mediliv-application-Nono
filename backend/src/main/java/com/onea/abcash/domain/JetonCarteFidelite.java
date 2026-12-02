package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@Table(name = "jeton_carte_fidelite")
public class JetonCarteFidelite {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_jeton_carte_fidelite")
    private UUID idJetonCarteFidelite;

    @Column(name = "id_compte_fidelite", nullable = false)
    private UUID idCompteFidelite;

    @Column(name = "empreinte_jeton", nullable = false)
    private String empreinteJeton;

    @Column(name = "date_emission", nullable = false)
    private OffsetDateTime dateEmission;

    @Column(name = "date_expiration", nullable = false)
    private OffsetDateTime dateExpiration;

    @Column(name = "date_revocation")
    private OffsetDateTime dateRevocation;

    @Column(name = "statut", nullable = false)
    private String statut;

    public JetonCarteFidelite() {
    }

    public UUID getIdJetonCarteFidelite() {
        return idJetonCarteFidelite;
    }

    public void setIdJetonCarteFidelite(UUID idJetonCarteFidelite) {
        this.idJetonCarteFidelite = idJetonCarteFidelite;
    }

    public UUID getIdCompteFidelite() {
        return idCompteFidelite;
    }

    public void setIdCompteFidelite(UUID idCompteFidelite) {
        this.idCompteFidelite = idCompteFidelite;
    }

    public String getEmpreinteJeton() {
        return empreinteJeton;
    }

    public void setEmpreinteJeton(String empreinteJeton) {
        this.empreinteJeton = empreinteJeton;
    }

    public OffsetDateTime getDateEmission() {
        return dateEmission;
    }

    public void setDateEmission(OffsetDateTime dateEmission) {
        this.dateEmission = dateEmission;
    }

    public OffsetDateTime getDateExpiration() {
        return dateExpiration;
    }

    public void setDateExpiration(OffsetDateTime dateExpiration) {
        this.dateExpiration = dateExpiration;
    }

    public OffsetDateTime getDateRevocation() {
        return dateRevocation;
    }

    public void setDateRevocation(OffsetDateTime dateRevocation) {
        this.dateRevocation = dateRevocation;
    }

    public String getStatut() {
        return statut;
    }

    public void setStatut(String statut) {
        this.statut = statut;
    }

}
