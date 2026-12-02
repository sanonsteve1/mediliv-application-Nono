package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.AppareilUtilisateur;
import java.util.UUID;
import java.time.OffsetDateTime;

public class AppareilUtilisateurDto {

    private UUID idAppareil;
    private UUID idUtilisateur;
    private String jetonNotification;
    private String typeAppareil;
    private Boolean estActif;
    private OffsetDateTime dateEnregistrement;

    public AppareilUtilisateurDto() {
    }

    public AppareilUtilisateurDto(AppareilUtilisateur entity) {
        this.idAppareil = entity.getIdAppareil();
        this.idUtilisateur = entity.getIdUtilisateur();
        this.jetonNotification = entity.getJetonNotification();
        this.typeAppareil = entity.getTypeAppareil();
        this.estActif = entity.getEstActif();
        this.dateEnregistrement = entity.getDateEnregistrement();
    }

    public UUID getIdAppareil() { return idAppareil; }
    public void setIdAppareil(UUID idAppareil) { this.idAppareil = idAppareil; }

    public UUID getIdUtilisateur() { return idUtilisateur; }
    public void setIdUtilisateur(UUID idUtilisateur) { this.idUtilisateur = idUtilisateur; }

    public String getJetonNotification() { return jetonNotification; }
    public void setJetonNotification(String jetonNotification) { this.jetonNotification = jetonNotification; }

    public String getTypeAppareil() { return typeAppareil; }
    public void setTypeAppareil(String typeAppareil) { this.typeAppareil = typeAppareil; }

    public Boolean getEstActif() { return estActif; }
    public void setEstActif(Boolean estActif) { this.estActif = estActif; }

    public OffsetDateTime getDateEnregistrement() { return dateEnregistrement; }
    public void setDateEnregistrement(OffsetDateTime dateEnregistrement) { this.dateEnregistrement = dateEnregistrement; }

}
