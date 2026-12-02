package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.CommandeFacade;
import com.onea.abcash.presentation.dto.CommandeDto;
import com.onea.abcash.security.ControleAcces;
import com.onea.abcash.service.IntegriteCommandeService;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;
import java.util.Locale;
import java.util.UUID;

/**
 * Le personnel gère toutes les commandes. Un client ne voit et ne touche que
 * les siennes, et seulement pour les confirmer ou les annuler.
 */
@RestController
@RequestMapping("${api.prefix}/commande")
@SecurityRequirement(name = "Authorization")
public class CommandeController {

    private final CommandeFacade commandeFacade;
    private final ControleAcces acces;
    private final IntegriteCommandeService integrite;

    public CommandeController(CommandeFacade commandeFacade,
                              ControleAcces acces,
                              IntegriteCommandeService integrite) {
        this.commandeFacade = commandeFacade;
        this.acces = acces;
        this.integrite = integrite;
    }

    @GetMapping("/lister")
    @Logged
    public List<CommandeDto> lister() {
        return acces.restreindre(commandeFacade.lister(), CommandeDto::getIdUtilisateur);
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public CommandeDto rechercher(@PathVariable UUID id) {
        CommandeDto dto = commandeFacade.rechercher(id);
        acces.exigerProprietaire(dto.getIdUtilisateur());
        return dto;
    }

    @PostMapping("/enregistrer")
    @Logged
    public CommandeDto enregistrer(@RequestBody CommandeDto dto) {
        if (!acces.estPersonnel()) {
            // Un client commande pour lui-même, et la commande démarre en attente.
            dto.setIdCommande(null);
            dto.setIdUtilisateur(acces.idUtilisateur());
            dto.setStatutCommande(IntegriteCommandeService.EN_ATTENTE);
            dto.setDateCommande(null);
            integrite.exigerMontantsPositifs(
                    dto.getSousTotal(), dto.getMontantReduction(), dto.getFraisLivraison(), dto.getMontantTotal());
        }
        return commandeFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @Logged
    public CommandeDto modifier(@RequestBody CommandeDto dto) {
        if (acces.estPersonnel()) {
            return commandeFacade.modifier(dto);
        }
        if (dto.getIdCommande() == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Commande manquante.");
        }
        CommandeDto actuelle = commandeFacade.rechercher(dto.getIdCommande());
        acces.exigerProprietaire(actuelle.getIdUtilisateur());

        String demande = dto.getStatutCommande() == null || dto.getStatutCommande().isBlank()
                ? actuelle.getStatutCommande()
                : dto.getStatutCommande().trim().toUpperCase(Locale.ROOT);
        if (!integrite.transitionClientAutorisee(actuelle.getStatutCommande(), demande)) {
            throw ControleAcces.refus("Ce changement de statut est réservé au personnel.");
        }
        if (IntegriteCommandeService.CONFIRMEE.equals(demande)
                && !IntegriteCommandeService.CONFIRMEE.equals(actuelle.getStatutCommande())) {
            integrite.verifierMontants(dto.getIdCommande());
        }
        // Seul le statut est pris en compte : montants, client et adresse
        // d'une commande enregistrée ne sont plus modifiables par le client.
        CommandeDto restreint = new CommandeDto();
        restreint.setIdCommande(dto.getIdCommande());
        restreint.setStatutCommande(demande);
        return commandeFacade.modifier(restreint);
    }

    @DeleteMapping("/supprimer/{id}")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        if (!acces.estPersonnel()) {
            CommandeDto actuelle = commandeFacade.rechercher(id);
            acces.exigerProprietaire(actuelle.getIdUtilisateur());
            if (!IntegriteCommandeService.EN_ATTENTE.equals(actuelle.getStatutCommande())) {
                throw ControleAcces.refus("Cette commande ne peut plus être supprimée.");
            }
        }
        commandeFacade.supprimer(id);
    }
}
