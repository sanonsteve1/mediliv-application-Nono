package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.MouvementStock;
import java.util.UUID;
import java.time.OffsetDateTime;

public class MouvementStockDto {

    private UUID idMouvement;
    private UUID idStock;
    private String typeMouvement;
    private Integer quantite;
    private String reference;
    private String motif;
    private UUID idUtilisateur;
    private OffsetDateTime dateMouvement;

    public MouvementStockDto() {
    }

    public MouvementStockDto(MouvementStock entity) {
        this.idMouvement = entity.getIdMouvement();
        this.idStock = entity.getIdStock();
        this.typeMouvement = entity.getTypeMouvement();
        this.quantite = entity.getQuantite();
        this.reference = entity.getReference();
        this.motif = entity.getMotif();
        this.idUtilisateur = entity.getIdUtilisateur();
        this.dateMouvement = entity.getDateMouvement();
    }

    public UUID getIdMouvement() { return idMouvement; }
    public void setIdMouvement(UUID idMouvement) { this.idMouvement = idMouvement; }

    public UUID getIdStock() { return idStock; }
    public void setIdStock(UUID idStock) { this.idStock = idStock; }

    public String getTypeMouvement() { return typeMouvement; }
    public void setTypeMouvement(String typeMouvement) { this.typeMouvement = typeMouvement; }

    public Integer getQuantite() { return quantite; }
    public void setQuantite(Integer quantite) { this.quantite = quantite; }

    public String getReference() { return reference; }
    public void setReference(String reference) { this.reference = reference; }

    public String getMotif() { return motif; }
    public void setMotif(String motif) { this.motif = motif; }

    public UUID getIdUtilisateur() { return idUtilisateur; }
    public void setIdUtilisateur(UUID idUtilisateur) { this.idUtilisateur = idUtilisateur; }

    public OffsetDateTime getDateMouvement() { return dateMouvement; }
    public void setDateMouvement(OffsetDateTime dateMouvement) { this.dateMouvement = dateMouvement; }

}
