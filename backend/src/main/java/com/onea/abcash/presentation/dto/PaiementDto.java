package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.Paiement;
import java.util.UUID;
import java.time.OffsetDateTime;

public class PaiementDto {

    private UUID idPaiement;
    private UUID idCommande;
    private String referencePaiement;
    private String modePaiement;
    private Long montant;
    private String statut;
    private OffsetDateTime datePaiement;
    private String referenceExterne;
    private OffsetDateTime dateCreation;

    public PaiementDto() {
    }

    public PaiementDto(Paiement entity) {
        this.idPaiement = entity.getIdPaiement();
        this.idCommande = entity.getIdCommande();
        this.referencePaiement = entity.getReferencePaiement();
        this.modePaiement = entity.getModePaiement();
        this.montant = entity.getMontant();
        this.statut = entity.getStatut();
        this.datePaiement = entity.getDatePaiement();
        this.referenceExterne = entity.getReferenceExterne();
        this.dateCreation = entity.getDateCreation();
    }

    public UUID getIdPaiement() { return idPaiement; }
    public void setIdPaiement(UUID idPaiement) { this.idPaiement = idPaiement; }

    public UUID getIdCommande() { return idCommande; }
    public void setIdCommande(UUID idCommande) { this.idCommande = idCommande; }

    public String getReferencePaiement() { return referencePaiement; }
    public void setReferencePaiement(String referencePaiement) { this.referencePaiement = referencePaiement; }

    public String getModePaiement() { return modePaiement; }
    public void setModePaiement(String modePaiement) { this.modePaiement = modePaiement; }

    public Long getMontant() { return montant; }
    public void setMontant(Long montant) { this.montant = montant; }

    public String getStatut() { return statut; }
    public void setStatut(String statut) { this.statut = statut; }

    public OffsetDateTime getDatePaiement() { return datePaiement; }
    public void setDatePaiement(OffsetDateTime datePaiement) { this.datePaiement = datePaiement; }

    public String getReferenceExterne() { return referenceExterne; }
    public void setReferenceExterne(String referenceExterne) { this.referenceExterne = referenceExterne; }

    public OffsetDateTime getDateCreation() { return dateCreation; }
    public void setDateCreation(OffsetDateTime dateCreation) { this.dateCreation = dateCreation; }

}
