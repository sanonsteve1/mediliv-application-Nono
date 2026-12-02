package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.NotificationUtilisateur;
import java.util.UUID;
import java.time.OffsetDateTime;

public class NotificationUtilisateurDto {

    private UUID idNotificationUtilisateur;
    private UUID idNotification;
    private UUID idUtilisateur;
    private Boolean estLue;
    private OffsetDateTime dateLecture;
    private Boolean estEnvoyee;

    public NotificationUtilisateurDto() {
    }

    public NotificationUtilisateurDto(NotificationUtilisateur entity) {
        this.idNotificationUtilisateur = entity.getIdNotificationUtilisateur();
        this.idNotification = entity.getIdNotification();
        this.idUtilisateur = entity.getIdUtilisateur();
        this.estLue = entity.getEstLue();
        this.dateLecture = entity.getDateLecture();
        this.estEnvoyee = entity.getEstEnvoyee();
    }

    public UUID getIdNotificationUtilisateur() { return idNotificationUtilisateur; }
    public void setIdNotificationUtilisateur(UUID idNotificationUtilisateur) { this.idNotificationUtilisateur = idNotificationUtilisateur; }

    public UUID getIdNotification() { return idNotification; }
    public void setIdNotification(UUID idNotification) { this.idNotification = idNotification; }

    public UUID getIdUtilisateur() { return idUtilisateur; }
    public void setIdUtilisateur(UUID idUtilisateur) { this.idUtilisateur = idUtilisateur; }

    public Boolean getEstLue() { return estLue; }
    public void setEstLue(Boolean estLue) { this.estLue = estLue; }

    public OffsetDateTime getDateLecture() { return dateLecture; }
    public void setDateLecture(OffsetDateTime dateLecture) { this.dateLecture = dateLecture; }

    public Boolean getEstEnvoyee() { return estEnvoyee; }
    public void setEstEnvoyee(Boolean estEnvoyee) { this.estEnvoyee = estEnvoyee; }

}
