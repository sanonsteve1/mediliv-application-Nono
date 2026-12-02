package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@Table(name = "tentative_paiement")
public class TentativePaiement {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_tentative")
    private UUID idTentative;

    @Column(name = "id_paiement", nullable = false)
    private UUID idPaiement;

    @Column(name = "numero_tentative", nullable = false)
    private Integer numeroTentative;

    @Column(name = "reponse_prestataire", columnDefinition = "jsonb")
    private String reponsePrestataire;

    @Column(name = "statut", nullable = false)
    private String statut;

    @Column(name = "date_tentative", nullable = false)
    private OffsetDateTime dateTentative;

    public TentativePaiement() {
    }

    public UUID getIdTentative() {
        return idTentative;
    }

    public void setIdTentative(UUID idTentative) {
        this.idTentative = idTentative;
    }

    public UUID getIdPaiement() {
        return idPaiement;
    }

    public void setIdPaiement(UUID idPaiement) {
        this.idPaiement = idPaiement;
    }

    public Integer getNumeroTentative() {
        return numeroTentative;
    }

    public void setNumeroTentative(Integer numeroTentative) {
        this.numeroTentative = numeroTentative;
    }

    public String getReponsePrestataire() {
        return reponsePrestataire;
    }

    public void setReponsePrestataire(String reponsePrestataire) {
        this.reponsePrestataire = reponsePrestataire;
    }

    public String getStatut() {
        return statut;
    }

    public void setStatut(String statut) {
        this.statut = statut;
    }

    public OffsetDateTime getDateTentative() {
        return dateTentative;
    }

    public void setDateTentative(OffsetDateTime dateTentative) {
        this.dateTentative = dateTentative;
    }

}
