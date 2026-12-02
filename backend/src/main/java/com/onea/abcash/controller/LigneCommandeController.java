package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.domain.Commande;
import com.onea.abcash.facade.LigneCommandeFacade;
import com.onea.abcash.presentation.dto.LigneCommandeDto;
import com.onea.abcash.security.ControleAcces;
import com.onea.abcash.service.IntegriteCommandeService;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

/**
 * Lignes de commande. Un client ne lit que les lignes de ses commandes et
 * n'en ajoute qu'à sa commande en attente, au prix fixé par le serveur.
 * Modification, suppression et recherche unitaire : personnel uniquement
 * (règle par URL dans SecurityConfig).
 */
@RestController
@RequestMapping("${api.prefix}/ligne-commande")
@SecurityRequirement(name = "Authorization")
public class LigneCommandeController {

    private final LigneCommandeFacade ligneCommandeFacade;
    private final ControleAcces acces;
    private final IntegriteCommandeService integrite;

    public LigneCommandeController(LigneCommandeFacade ligneCommandeFacade,
                                   ControleAcces acces,
                                   IntegriteCommandeService integrite) {
        this.ligneCommandeFacade = ligneCommandeFacade;
        this.acces = acces;
        this.integrite = integrite;
    }

    @GetMapping("/lister")
    @Logged
    public List<LigneCommandeDto> lister() {
        return acces.restreindreParCommande(ligneCommandeFacade.lister(), LigneCommandeDto::getIdCommande);
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public LigneCommandeDto rechercher(@PathVariable UUID id) {
        return ligneCommandeFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @Logged
    public LigneCommandeDto enregistrer(@RequestBody LigneCommandeDto dto) {
        if (!acces.estPersonnel()) {
            Commande commande = acces.commandeAccessible(dto.getIdCommande());
            if (!IntegriteCommandeService.EN_ATTENTE.equals(commande.getStatutCommande())) {
                throw ControleAcces.refus("Cette commande ne peut plus être modifiée.");
            }
            integrite.produitCommandable(dto.getIdProduit());
            integrite.exigerQuantiteValide(dto.getQuantite());
            // Désignation, prix et montant viennent du produit côté serveur,
            // jamais de la requête (voir LigneCommandeFacade.figerProduit).
            dto.setIdLigneCommande(null);
            dto.setDesignationProduit(null);
            dto.setPrixUnitaire(null);
            dto.setMontantLigne(null);
        }
        return ligneCommandeFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @Logged
    public LigneCommandeDto modifier(@RequestBody LigneCommandeDto dto) {
        return ligneCommandeFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        ligneCommandeFacade.supprimer(id);
    }
}
