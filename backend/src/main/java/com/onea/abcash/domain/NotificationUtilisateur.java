package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@Table(name = "notification_utilisateur")
public class NotificationUtilisateur {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_notification_utilisateur")
    private UUID idNotificationUtilisateur;

    @Column(name = "id_notification", nullable = false)
    private UUID idNotification;

    @Column(name = "id_utilisateur", nullable = false)
    private UUID idUtilisateur;

    @Column(name = "est_lue", nullable = false)
    private Boolean estLue;

    @Column(name = "date_lecture")
    private OffsetDateTime dateLecture;

    @Column(name = "est_envoyee", nullable = false)
    private Boolean estEnvoyee;

    public NotificationUtilisateur() {
    }

    public UUID getIdNotificationUtilisateur() {
        return idNotificationUtilisateur;
    }

    public void setIdNotificationUtilisateur(UUID idNotificationUtilisateur) {
        this.idNotificationUtilisateur = idNotificationUtilisateur;
    }

    public UUID getIdNotification() {
        return idNotification;
    }

    public void setIdNotification(UUID idNotification) {
        this.idNotification = idNotification;
    }

    public UUID getIdUtilisateur() {
        return idUtilisateur;
    }

    public void setIdUtilisateur(UUID idUtilisateur) {
        this.idUtilisateur = idUtilisateur;
    }

    public Boolean getEstLue() {
        return estLue;
    }

    public void setEstLue(Boolean estLue) {
        this.estLue = estLue;
    }

    public OffsetDateTime getDateLecture() {
        return dateLecture;
    }

    public void setDateLecture(OffsetDateTime dateLecture) {
        this.dateLecture = dateLecture;
    }

    public Boolean getEstEnvoyee() {
        return estEnvoyee;
    }

    public void setEstEnvoyee(Boolean estEnvoyee) {
        this.estEnvoyee = estEnvoyee;
    }

}
