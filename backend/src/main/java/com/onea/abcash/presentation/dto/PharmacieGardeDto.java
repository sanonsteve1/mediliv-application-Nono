package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.PharmacieGarde;
import java.util.UUID;
import java.time.OffsetDateTime;

public class PharmacieGardeDto {

    private UUID idGarde;
    private UUID idPharmacie;
    private OffsetDateTime dateDebut;
    private OffsetDateTime dateFin;
    private String sourceInformation;
    private OffsetDateTime dateVerification;
    private String statutValidation;
    private String commentaire;
    private OffsetDateTime dateCreation;

    public PharmacieGardeDto() {
    }

    public PharmacieGardeDto(PharmacieGarde entity) {
        this.idGarde = entity.getIdGarde();
        this.idPharmacie = entity.getIdPharmacie();
        this.dateDebut = entity.getDateDebut();
        this.dateFin = entity.getDateFin();
        this.sourceInformation = entity.getSourceInformation();
        this.dateVerification = entity.getDateVerification();
        this.statutValidation = entity.getStatutValidation();
        this.commentaire = entity.getCommentaire();
        this.dateCreation = entity.getDateCreation();
    }

    public UUID getIdGarde() { return idGarde; }
    public void setIdGarde(UUID idGarde) { this.idGarde = idGarde; }

    public UUID getIdPharmacie() { return idPharmacie; }
    public void setIdPharmacie(UUID idPharmacie) { this.idPharmacie = idPharmacie; }

    public OffsetDateTime getDateDebut() { return dateDebut; }
    public void setDateDebut(OffsetDateTime dateDebut) { this.dateDebut = dateDebut; }

    public OffsetDateTime getDateFin() { return dateFin; }
    public void setDateFin(OffsetDateTime dateFin) { this.dateFin = dateFin; }

    public String getSourceInformation() { return sourceInformation; }
    public void setSourceInformation(String sourceInformation) { this.sourceInformation = sourceInformation; }

    public OffsetDateTime getDateVerification() { return dateVerification; }
    public void setDateVerification(OffsetDateTime dateVerification) { this.dateVerification = dateVerification; }

    public String getStatutValidation() { return statutValidation; }
    public void setStatutValidation(String statutValidation) { this.statutValidation = statutValidation; }

    public String getCommentaire() { return commentaire; }
    public void setCommentaire(String commentaire) { this.commentaire = commentaire; }

    public OffsetDateTime getDateCreation() { return dateCreation; }
    public void setDateCreation(OffsetDateTime dateCreation) { this.dateCreation = dateCreation; }

}
