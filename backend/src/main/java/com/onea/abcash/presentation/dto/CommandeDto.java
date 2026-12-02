package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.Commande;
import java.util.UUID;
import java.time.OffsetDateTime;

public class CommandeDto {

    private UUID idCommande;
    private String numeroCommande;
    private UUID idUtilisateur;
    private UUID idAdresse;
    private UUID idPointVente;
    private OffsetDateTime dateCommande;
    private Long sousTotal;
    private Long montantReduction;
    private Long fraisLivraison;
    private Long montantTotal;
    private String modeReception;
    private String statutCommande;
    private String commentaire;

    public CommandeDto() {
    }

    public CommandeDto(Commande entity) {
        this.idCommande = entity.getIdCommande();
        this.numeroCommande = entity.getNumeroCommande();
        this.idUtilisateur = entity.getIdUtilisateur();
        this.idAdresse = entity.getIdAdresse();
        this.idPointVente = entity.getIdPointVente();
        this.dateCommande = entity.getDateCommande();
        this.sousTotal = entity.getSousTotal();
        this.montantReduction = entity.getMontantReduction();
        this.fraisLivraison = entity.getFraisLivraison();
        this.montantTotal = entity.getMontantTotal();
        this.modeReception = entity.getModeReception();
        this.statutCommande = entity.getStatutCommande();
        this.commentaire = entity.getCommentaire();
    }

    public UUID getIdCommande() { return idCommande; }
    public void setIdCommande(UUID idCommande) { this.idCommande = idCommande; }

    public String getNumeroCommande() { return numeroCommande; }
    public void setNumeroCommande(String numeroCommande) { this.numeroCommande = numeroCommande; }

    public UUID getIdUtilisateur() { return idUtilisateur; }
    public void setIdUtilisateur(UUID idUtilisateur) { this.idUtilisateur = idUtilisateur; }

    public UUID getIdAdresse() { return idAdresse; }
    public void setIdAdresse(UUID idAdresse) { this.idAdresse = idAdresse; }

    public UUID getIdPointVente() { return idPointVente; }
    public void setIdPointVente(UUID idPointVente) { this.idPointVente = idPointVente; }

    public OffsetDateTime getDateCommande() { return dateCommande; }
    public void setDateCommande(OffsetDateTime dateCommande) { this.dateCommande = dateCommande; }

    public Long getSousTotal() { return sousTotal; }
    public void setSousTotal(Long sousTotal) { this.sousTotal = sousTotal; }

    public Long getMontantReduction() { return montantReduction; }
    public void setMontantReduction(Long montantReduction) { this.montantReduction = montantReduction; }

    public Long getFraisLivraison() { return fraisLivraison; }
    public void setFraisLivraison(Long fraisLivraison) { this.fraisLivraison = fraisLivraison; }

    public Long getMontantTotal() { return montantTotal; }
    public void setMontantTotal(Long montantTotal) { this.montantTotal = montantTotal; }

    public String getModeReception() { return modeReception; }
    public void setModeReception(String modeReception) { this.modeReception = modeReception; }

    public String getStatutCommande() { return statutCommande; }
    public void setStatutCommande(String statutCommande) { this.statutCommande = statutCommande; }

    public String getCommentaire() { return commentaire; }
    public void setCommentaire(String commentaire) { this.commentaire = commentaire; }

}
