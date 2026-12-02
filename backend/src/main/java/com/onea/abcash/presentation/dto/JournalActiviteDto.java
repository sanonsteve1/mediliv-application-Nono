package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.JournalActivite;
import java.util.UUID;
import java.time.OffsetDateTime;

public class JournalActiviteDto {

    private UUID idJournal;
    private UUID idUtilisateur;
    private String action;
    private String entite;
    private UUID identifiantEntite;
    private String anciennesValeurs;
    private String nouvellesValeurs;
    private String adresseIp;
    private OffsetDateTime dateAction;

    public JournalActiviteDto() {
    }

    public JournalActiviteDto(JournalActivite entity) {
        this.idJournal = entity.getIdJournal();
        this.idUtilisateur = entity.getIdUtilisateur();
        this.action = entity.getAction();
        this.entite = entity.getEntite();
        this.identifiantEntite = entity.getIdentifiantEntite();
        this.anciennesValeurs = entity.getAnciennesValeurs();
        this.nouvellesValeurs = entity.getNouvellesValeurs();
        this.adresseIp = entity.getAdresseIp();
        this.dateAction = entity.getDateAction();
    }

    public UUID getIdJournal() { return idJournal; }
    public void setIdJournal(UUID idJournal) { this.idJournal = idJournal; }

    public UUID getIdUtilisateur() { return idUtilisateur; }
    public void setIdUtilisateur(UUID idUtilisateur) { this.idUtilisateur = idUtilisateur; }

    public String getAction() { return action; }
    public void setAction(String action) { this.action = action; }

    public String getEntite() { return entite; }
    public void setEntite(String entite) { this.entite = entite; }

    public UUID getIdentifiantEntite() { return identifiantEntite; }
    public void setIdentifiantEntite(UUID identifiantEntite) { this.identifiantEntite = identifiantEntite; }

    public String getAnciennesValeurs() { return anciennesValeurs; }
    public void setAnciennesValeurs(String anciennesValeurs) { this.anciennesValeurs = anciennesValeurs; }

    public String getNouvellesValeurs() { return nouvellesValeurs; }
    public void setNouvellesValeurs(String nouvellesValeurs) { this.nouvellesValeurs = nouvellesValeurs; }

    public String getAdresseIp() { return adresseIp; }
    public void setAdresseIp(String adresseIp) { this.adresseIp = adresseIp; }

    public OffsetDateTime getDateAction() { return dateAction; }
    public void setDateAction(OffsetDateTime dateAction) { this.dateAction = dateAction; }

}
