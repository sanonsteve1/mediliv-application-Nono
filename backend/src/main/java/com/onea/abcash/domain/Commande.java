package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@Table(name = "commande")
public class Commande {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_commande")
    private UUID idCommande;

    @Column(name = "numero_commande", nullable = false)
    private String numeroCommande;

    @Column(name = "id_utilisateur", nullable = false)
    private UUID idUtilisateur;

    @Column(name = "id_adresse")
    private UUID idAdresse;

    @Column(name = "id_point_vente")
    private UUID idPointVente;

    @Column(name = "date_commande", nullable = false)
    private OffsetDateTime dateCommande;

    @Column(name = "sous_total", nullable = false)
    private Long sousTotal;

    @Column(name = "montant_reduction", nullable = false)
    private Long montantReduction;

    @Column(name = "frais_livraison", nullable = false)
    private Long fraisLivraison;

    @Column(name = "montant_total", nullable = false)
    private Long montantTotal;

    @Column(name = "mode_reception", nullable = false)
    private String modeReception;

    @Column(name = "statut_commande", nullable = false)
    private String statutCommande;

    @Column(name = "commentaire")
    private String commentaire;

    public Commande() {
    }

    public UUID getIdCommande() {
        return idCommande;
    }

    public void setIdCommande(UUID idCommande) {
        this.idCommande = idCommande;
    }

    public String getNumeroCommande() {
        return numeroCommande;
    }

    public void setNumeroCommande(String numeroCommande) {
        this.numeroCommande = numeroCommande;
    }

    public UUID getIdUtilisateur() {
        return idUtilisateur;
    }

    public void setIdUtilisateur(UUID idUtilisateur) {
        this.idUtilisateur = idUtilisateur;
    }

    public UUID getIdAdresse() {
        return idAdresse;
    }

    public void setIdAdresse(UUID idAdresse) {
        this.idAdresse = idAdresse;
    }

    public UUID getIdPointVente() {
        return idPointVente;
    }

    public void setIdPointVente(UUID idPointVente) {
        this.idPointVente = idPointVente;
    }

    public OffsetDateTime getDateCommande() {
        return dateCommande;
    }

    public void setDateCommande(OffsetDateTime dateCommande) {
        this.dateCommande = dateCommande;
    }

    public Long getSousTotal() {
        return sousTotal;
    }

    public void setSousTotal(Long sousTotal) {
        this.sousTotal = sousTotal;
    }

    public Long getMontantReduction() {
        return montantReduction;
    }

    public void setMontantReduction(Long montantReduction) {
        this.montantReduction = montantReduction;
    }

    public Long getFraisLivraison() {
        return fraisLivraison;
    }

    public void setFraisLivraison(Long fraisLivraison) {
        this.fraisLivraison = fraisLivraison;
    }

    public Long getMontantTotal() {
        return montantTotal;
    }

    public void setMontantTotal(Long montantTotal) {
        this.montantTotal = montantTotal;
    }

    public String getModeReception() {
        return modeReception;
    }

    public void setModeReception(String modeReception) {
        this.modeReception = modeReception;
    }

    public String getStatutCommande() {
        return statutCommande;
    }

    public void setStatutCommande(String statutCommande) {
        this.statutCommande = statutCommande;
    }

    public String getCommentaire() {
        return commentaire;
    }

    public void setCommentaire(String commentaire) {
        this.commentaire = commentaire;
    }

}
