package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.domain.Commande;
import com.onea.abcash.facade.PaiementFacade;
import com.onea.abcash.presentation.dto.PaiementDto;
import com.onea.abcash.security.ControleAcces;
import com.onea.abcash.service.IntegriteCommandeService;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;

/**
 * Paiements. Un client ne lit que les paiements de ses commandes et ne peut
 * déclarer qu'un paiement à régler (à la livraison, ou en attente) : seuls le
 * prestataire de paiement (webhook signé) et le personnel marquent « payé ».
 */
@RestController
@RequestMapping("${api.prefix}/paiement")
@SecurityRequirement(name = "Authorization")
public class PaiementController {

    /** Statuts qu'un client peut déclarer lui-même. */
    private static final Set<String> STATUTS_CLIENT = Set.of("EN_ATTENTE", "PAIEMENT_A_LA_LIVRAISON");

    private final PaiementFacade paiementFacade;
    private final ControleAcces acces;
    private final IntegriteCommandeService integrite;

    public PaiementController(PaiementFacade paiementFacade,
                              ControleAcces acces,
                              IntegriteCommandeService integrite) {
        this.paiementFacade = paiementFacade;
        this.acces = acces;
        this.integrite = integrite;
    }

    @GetMapping("/lister")
    @Logged
    public List<PaiementDto> lister() {
        return acces.restreindreParCommande(paiementFacade.lister(), PaiementDto::getIdCommande);
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public PaiementDto rechercher(@PathVariable UUID id) {
        return paiementFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @Logged
    public PaiementDto enregistrer(@RequestBody PaiementDto dto) {
        if (!acces.estPersonnel()) {
            Commande commande = acces.commandeAccessible(dto.getIdCommande());
            String statut = dto.getStatut() == null || dto.getStatut().isBlank()
                    ? "EN_ATTENTE"
                    : dto.getStatut().trim().toUpperCase(Locale.ROOT);
            if (!STATUTS_CLIENT.contains(statut)) {
                throw ControleAcces.refus(
                        "Un paiement ne peut être validé que par le prestataire de paiement ou le personnel.");
            }
            integrite.verifierMontants(commande);
            dto.setIdPaiement(null);
            dto.setStatut(statut);
            dto.setDatePaiement(null);
            // Le montant dû est celui de la commande, pas celui de la requête.
            dto.setMontant(commande.getMontantTotal() == null ? 0L : commande.getMontantTotal());
        }
        return paiementFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @Logged
    public PaiementDto modifier(@RequestBody PaiementDto dto) {
        return paiementFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        paiementFacade.supprimer(id);
    }
}
