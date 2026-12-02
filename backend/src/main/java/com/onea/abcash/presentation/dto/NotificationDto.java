package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.Notification;
import java.util.UUID;
import java.time.OffsetDateTime;

public class NotificationDto {

    private UUID idNotification;
    private String titre;
    private String contenu;
    private String typeNotification;
    private String referenceType;
    private UUID referenceId;
    private OffsetDateTime dateCreation;

    public NotificationDto() {
    }

    public NotificationDto(Notification entity) {
        this.idNotification = entity.getIdNotification();
        this.titre = entity.getTitre();
        this.contenu = entity.getContenu();
        this.typeNotification = entity.getTypeNotification();
        this.referenceType = entity.getReferenceType();
        this.referenceId = entity.getReferenceId();
        this.dateCreation = entity.getDateCreation();
    }

    public UUID getIdNotification() { return idNotification; }
    public void setIdNotification(UUID idNotification) { this.idNotification = idNotification; }

    public String getTitre() { return titre; }
    public void setTitre(String titre) { this.titre = titre; }

    public String getContenu() { return contenu; }
    public void setContenu(String contenu) { this.contenu = contenu; }

    public String getTypeNotification() { return typeNotification; }
    public void setTypeNotification(String typeNotification) { this.typeNotification = typeNotification; }

    public String getReferenceType() { return referenceType; }
    public void setReferenceType(String referenceType) { this.referenceType = referenceType; }

    public UUID getReferenceId() { return referenceId; }
    public void setReferenceId(UUID referenceId) { this.referenceId = referenceId; }

    public OffsetDateTime getDateCreation() { return dateCreation; }
    public void setDateCreation(OffsetDateTime dateCreation) { this.dateCreation = dateCreation; }

}
