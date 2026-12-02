package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@Table(name = "journal_activite")
public class JournalActivite {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_journal")
    private UUID idJournal;

    @Column(name = "id_utilisateur")
    private UUID idUtilisateur;

    @Column(name = "action", nullable = false)
    private String action;

    @Column(name = "entite", nullable = false)
    private String entite;

    @Column(name = "identifiant_entite")
    private UUID identifiantEntite;

    @Column(name = "anciennes_valeurs", columnDefinition = "jsonb")
    private String anciennesValeurs;

    @Column(name = "nouvelles_valeurs", columnDefinition = "jsonb")
    private String nouvellesValeurs;

    @Column(name = "adresse_ip")
    private String adresseIp;

    @Column(name = "date_action", nullable = false)
    private OffsetDateTime dateAction;

    public JournalActivite() {
    }

    public UUID getIdJournal() {
        return idJournal;
    }

    public void setIdJournal(UUID idJournal) {
        this.idJournal = idJournal;
    }

    public UUID getIdUtilisateur() {
        return idUtilisateur;
    }

    public void setIdUtilisateur(UUID idUtilisateur) {
        this.idUtilisateur = idUtilisateur;
    }

    public String getAction() {
        return action;
    }

    public void setAction(String action) {
        this.action = action;
    }

    public String getEntite() {
        return entite;
    }

    public void setEntite(String entite) {
        this.entite = entite;
    }

    public UUID getIdentifiantEntite() {
        return identifiantEntite;
    }

    public void setIdentifiantEntite(UUID identifiantEntite) {
        this.identifiantEntite = identifiantEntite;
    }

    public String getAnciennesValeurs() {
        return anciennesValeurs;
    }

    public void setAnciennesValeurs(String anciennesValeurs) {
        this.anciennesValeurs = anciennesValeurs;
    }

    public String getNouvellesValeurs() {
        return nouvellesValeurs;
    }

    public void setNouvellesValeurs(String nouvellesValeurs) {
        this.nouvellesValeurs = nouvellesValeurs;
    }

    public String getAdresseIp() {
        return adresseIp;
    }

    public void setAdresseIp(String adresseIp) {
        this.adresseIp = adresseIp;
    }

    public OffsetDateTime getDateAction() {
        return dateAction;
    }

    public void setDateAction(OffsetDateTime dateAction) {
        this.dateAction = dateAction;
    }

}
