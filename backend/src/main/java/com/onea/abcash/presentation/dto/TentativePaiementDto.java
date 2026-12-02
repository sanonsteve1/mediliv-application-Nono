package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.TentativePaiement;
import java.util.UUID;
import java.time.OffsetDateTime;

public class TentativePaiementDto {

    private UUID idTentative;
    private UUID idPaiement;
    private Integer numeroTentative;
    private String reponsePrestataire;
    private String statut;
    private OffsetDateTime dateTentative;

    public TentativePaiementDto() {
    }

    public TentativePaiementDto(TentativePaiement entity) {
        this.idTentative = entity.getIdTentative();
        this.idPaiement = entity.getIdPaiement();
        this.numeroTentative = entity.getNumeroTentative();
        this.reponsePrestataire = entity.getReponsePrestataire();
        this.statut = entity.getStatut();
        this.dateTentative = entity.getDateTentative();
    }

    public UUID getIdTentative() { return idTentative; }
    public void setIdTentative(UUID idTentative) { this.idTentative = idTentative; }

    public UUID getIdPaiement() { return idPaiement; }
    public void setIdPaiement(UUID idPaiement) { this.idPaiement = idPaiement; }

    public Integer getNumeroTentative() { return numeroTentative; }
    public void setNumeroTentative(Integer numeroTentative) { this.numeroTentative = numeroTentative; }

    public String getReponsePrestataire() { return reponsePrestataire; }
    public void setReponsePrestataire(String reponsePrestataire) { this.reponsePrestataire = reponsePrestataire; }

    public String getStatut() { return statut; }
    public void setStatut(String statut) { this.statut = statut; }

    public OffsetDateTime getDateTentative() { return dateTentative; }
    public void setDateTentative(OffsetDateTime dateTentative) { this.dateTentative = dateTentative; }

}
