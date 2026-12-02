package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@Table(name = "appareil_utilisateur")
public class AppareilUtilisateur {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_appareil")
    private UUID idAppareil;

    @Column(name = "id_utilisateur", nullable = false)
    private UUID idUtilisateur;

    @Column(name = "jeton_notification", nullable = false)
    private String jetonNotification;

    @Column(name = "type_appareil", nullable = false)
    private String typeAppareil;

    @Column(name = "est_actif", nullable = false)
    private Boolean estActif;

    @Column(name = "date_enregistrement", nullable = false)
    private OffsetDateTime dateEnregistrement;

    public AppareilUtilisateur() {
    }

    public UUID getIdAppareil() {
        return idAppareil;
    }

    public void setIdAppareil(UUID idAppareil) {
        this.idAppareil = idAppareil;
    }

    public UUID getIdUtilisateur() {
        return idUtilisateur;
    }

    public void setIdUtilisateur(UUID idUtilisateur) {
        this.idUtilisateur = idUtilisateur;
    }

    public String getJetonNotification() {
        return jetonNotification;
    }

    public void setJetonNotification(String jetonNotification) {
        this.jetonNotification = jetonNotification;
    }

    public String getTypeAppareil() {
        return typeAppareil;
    }

    public void setTypeAppareil(String typeAppareil) {
        this.typeAppareil = typeAppareil;
    }

    public Boolean getEstActif() {
        return estActif;
    }

    public void setEstActif(Boolean estActif) {
        this.estActif = estActif;
    }

    public OffsetDateTime getDateEnregistrement() {
        return dateEnregistrement;
    }

    public void setDateEnregistrement(OffsetDateTime dateEnregistrement) {
        this.dateEnregistrement = dateEnregistrement;
    }

}
