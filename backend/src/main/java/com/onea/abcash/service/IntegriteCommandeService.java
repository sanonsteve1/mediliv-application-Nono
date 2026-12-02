package com.onea.abcash.service;

import com.onea.abcash.domain.Commande;
import com.onea.abcash.domain.LigneCommande;
import com.onea.abcash.domain.Produit;
import com.onea.abcash.repository.CommandeRepository;
import com.onea.abcash.repository.LigneCommandeRepository;
import com.onea.abcash.repository.ProduitRepository;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;
import java.util.Set;
import java.util.UUID;

/**
 * Règles qui protègent une commande passée par un client : les prix et le
 * statut ne sont jamais crus sur parole.
 */
@Service
public class IntegriteCommandeService {

    public static final String EN_ATTENTE = "EN_ATTENTE";
    public static final String CONFIRMEE = "CONFIRMEE";
    public static final String ANNULEE = "ANNULEE";

    private static final int QUANTITE_MAX = 999;

    private final CommandeRepository commandeRepository;
    private final LigneCommandeRepository ligneCommandeRepository;
    private final ProduitRepository produitRepository;

    public IntegriteCommandeService(CommandeRepository commandeRepository,
                                    LigneCommandeRepository ligneCommandeRepository,
                                    ProduitRepository produitRepository) {
        this.commandeRepository = commandeRepository;
        this.ligneCommandeRepository = ligneCommandeRepository;
        this.produitRepository = produitRepository;
    }

    /**
     * Un client peut confirmer sa commande en attente, ou annuler une commande
     * pas encore préparée. Tout le reste du cycle appartient au personnel.
     */
    public boolean transitionClientAutorisee(String actuel, String demande) {
        if (demande == null || demande.equals(actuel)) {
            return true;
        }
        if (EN_ATTENTE.equals(actuel)) {
            return Set.of(CONFIRMEE, ANNULEE).contains(demande);
        }
        return CONFIRMEE.equals(actuel) && ANNULEE.equals(demande);
    }

    public void exigerQuantiteValide(Integer quantite) {
        if (quantite == null || quantite < 1 || quantite > QUANTITE_MAX) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Quantité invalide.");
        }
    }

    public void exigerMontantsPositifs(Long... montants) {
        for (Long montant : montants) {
            if (montant != null && montant < 0) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Montant invalide.");
            }
        }
    }

    /** Produit commandable : il existe et il est actif. */
    @Transactional(readOnly = true)
    public Produit produitCommandable(UUID idProduit) {
        if (idProduit == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Produit inconnu.");
        }
        Produit produit = produitRepository.findById(idProduit)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.BAD_REQUEST, "Produit inconnu."));
        if (Boolean.FALSE.equals(produit.getEstActif())) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Ce produit n'est plus disponible.");
        }
        return produit;
    }

    /**
     * Vérifie que le montant à payer couvre au moins les articles, au prix de
     * vente en vigueur côté serveur, plus les frais de livraison annoncés.
     * Empêche de payer une commande à un prix choisi par le client.
     *
     * <p>Aucune réduction décidée par le client n'est acceptée. Quand les
     * récompenses de fidélité seront ouvertes, la réduction devra être
     * calculée ici, côté serveur, à partir de l'échange enregistré.</p>
     */
    @Transactional(readOnly = true)
    public void verifierMontants(UUID idCommande) {
        Commande commande = commandeRepository.findById(idCommande)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Commande introuvable."));
        verifierMontants(commande);
    }

    @Transactional(readOnly = true)
    public void verifierMontants(Commande commande) {
        List<LigneCommande> lignes = ligneCommandeRepository.findByIdCommande(commande.getIdCommande());
        if (lignes.isEmpty()) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Cette commande ne contient aucun article.");
        }
        long attendu = 0L;
        for (LigneCommande ligne : lignes) {
            long quantite = ligne.getQuantite() == null || ligne.getQuantite() < 1 ? 1 : ligne.getQuantite();
            attendu += quantite * prixEnVigueur(ligne);
        }
        if ("LIVRAISON".equalsIgnoreCase(commande.getModeReception())
                && commande.getFraisLivraison() != null && commande.getFraisLivraison() > 0) {
            attendu += commande.getFraisLivraison();
        }
        long total = commande.getMontantTotal() == null ? 0L : commande.getMontantTotal();
        if (total < attendu) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                    "Le montant de la commande ne correspond plus aux prix en vigueur. Actualisez votre panier.");
        }
    }

    private long prixEnVigueur(LigneCommande ligne) {
        Long prix = null;
        if (ligne.getIdProduit() != null) {
            prix = produitRepository.findById(ligne.getIdProduit()).map(Produit::getPrixVente).orElse(null);
        }
        if (prix == null) {
            prix = ligne.getPrixUnitaire();
        }
        return prix == null || prix < 0 ? 0L : prix;
    }
}
