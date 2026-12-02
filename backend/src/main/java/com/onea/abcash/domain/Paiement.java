package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@Table(name = "paiement")
public class Paiement {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_paiement")
    private UUID idPaiement;

    @Column(name = "id_commande", nullable = false)
    private UUID idCommande;

    @Column(name = "reference_paiement", nullable = false)
    private String referencePaiement;

    @Column(name = "mode_paiement", nullable = false)
    private String modePaiement;

    @Column(name = "montant", nullable = false)
    private Long montant;

    @Column(name = "statut", nullable = false)
    private String statut;

    @Column(name = "date_paiement")
    private OffsetDateTime datePaiement;

    @Column(name = "reference_externe")
    private String referenceExterne;

    @Column(name = "date_creation", nullable = false)
    private OffsetDateTime dateCreation;

    public Paiement() {
    }

    public UUID getIdPaiement() {
        return idPaiement;
    }

    public void setIdPaiement(UUID idPaiement) {
        this.idPaiement = idPaiement;
    }

    public UUID getIdCommande() {
        return idCommande;
    }

    public void setIdCommande(UUID idCommande) {
        this.idCommande = idCommande;
    }

    public String getReferencePaiement() {
        return referencePaiement;
    }

    public void setReferencePaiement(String referencePaiement) {
        this.referencePaiement = referencePaiement;
    }

    public String getModePaiement() {
        return modePaiement;
    }

    public void setModePaiement(String modePaiement) {
        this.modePaiement = modePaiement;
    }

    public Long getMontant() {
        return montant;
    }

    public void setMontant(Long montant) {
        this.montant = montant;
    }

    public String getStatut() {
        return statut;
    }

    public void setStatut(String statut) {
        this.statut = statut;
    }

    public OffsetDateTime getDatePaiement() {
        return datePaiement;
    }

    public void setDatePaiement(OffsetDateTime datePaiement) {
        this.datePaiement = datePaiement;
    }

    public String getReferenceExterne() {
        return referenceExterne;
    }

    public void setReferenceExterne(String referenceExterne) {
        this.referenceExterne = referenceExterne;
    }

    public OffsetDateTime getDateCreation() {
        return dateCreation;
    }

    public void setDateCreation(OffsetDateTime dateCreation) {
        this.dateCreation = dateCreation;
    }

}
