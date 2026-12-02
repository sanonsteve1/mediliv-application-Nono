package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.JetonCarteFidelite;
import java.util.UUID;
import java.time.OffsetDateTime;

public class JetonCarteFideliteDto {

    private UUID idJetonCarteFidelite;
    private UUID idCompteFidelite;
    private String empreinteJeton;
    private OffsetDateTime dateEmission;
    private OffsetDateTime dateExpiration;
    private OffsetDateTime dateRevocation;
    private String statut;

    public JetonCarteFideliteDto() {
    }

    public JetonCarteFideliteDto(JetonCarteFidelite entity) {
        this.idJetonCarteFidelite = entity.getIdJetonCarteFidelite();
        this.idCompteFidelite = entity.getIdCompteFidelite();
        this.empreinteJeton = entity.getEmpreinteJeton();
        this.dateEmission = entity.getDateEmission();
        this.dateExpiration = entity.getDateExpiration();
        this.dateRevocation = entity.getDateRevocation();
        this.statut = entity.getStatut();
    }

    public UUID getIdJetonCarteFidelite() { return idJetonCarteFidelite; }
    public void setIdJetonCarteFidelite(UUID idJetonCarteFidelite) { this.idJetonCarteFidelite = idJetonCarteFidelite; }

    public UUID getIdCompteFidelite() { return idCompteFidelite; }
    public void setIdCompteFidelite(UUID idCompteFidelite) { this.idCompteFidelite = idCompteFidelite; }

    public String getEmpreinteJeton() { return empreinteJeton; }
    public void setEmpreinteJeton(String empreinteJeton) { this.empreinteJeton = empreinteJeton; }

    public OffsetDateTime getDateEmission() { return dateEmission; }
    public void setDateEmission(OffsetDateTime dateEmission) { this.dateEmission = dateEmission; }

    public OffsetDateTime getDateExpiration() { return dateExpiration; }
    public void setDateExpiration(OffsetDateTime dateExpiration) { this.dateExpiration = dateExpiration; }

    public OffsetDateTime getDateRevocation() { return dateRevocation; }
    public void setDateRevocation(OffsetDateTime dateRevocation) { this.dateRevocation = dateRevocation; }

    public String getStatut() { return statut; }
    public void setStatut(String statut) { this.statut = statut; }

}
