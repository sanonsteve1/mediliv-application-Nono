package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.RendezVousFacade;
import com.onea.abcash.presentation.dto.RendezVousDto;
import com.onea.abcash.security.ControleAcces;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;

/**
 * Rendez-vous. Un client ne voit que les siens ; il peut en prendre, les
 * déplacer ou les annuler. Confirmer, terminer ou supprimer : personnel.
 */
@RestController
@RequestMapping("${api.prefix}/rendez-vous")
@SecurityRequirement(name = "Authorization")
public class RendezVousController {

    private static final String EN_ATTENTE = "EN_ATTENTE";
    /** Statuts qu'un client peut poser lui-même (demande, ou annulation). */
    private static final Set<String> STATUTS_CLIENT = Set.of(EN_ATTENTE, "ANNULE");

    private final RendezVousFacade rendezVousFacade;
    private final ControleAcces acces;

    public RendezVousController(RendezVousFacade rendezVousFacade, ControleAcces acces) {
        this.rendezVousFacade = rendezVousFacade;
        this.acces = acces;
    }

    @GetMapping("/lister")
    @Logged
    public List<RendezVousDto> lister() {
        return acces.restreindre(rendezVousFacade.lister(), RendezVousDto::getIdUtilisateur);
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public RendezVousDto rechercher(@PathVariable UUID id) {
        return rendezVousFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @Logged
    public RendezVousDto enregistrer(@RequestBody RendezVousDto dto) {
        if (!acces.estPersonnel()) {
            dto.setIdRendezVous(null);
            dto.setIdUtilisateur(acces.idUtilisateur());
            dto.setStatut(EN_ATTENTE);
        }
        return rendezVousFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @Logged
    public RendezVousDto modifier(@RequestBody RendezVousDto dto) {
        if (!acces.estPersonnel()) {
            if (dto.getIdRendezVous() == null) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Rendez-vous manquant.");
            }
            acces.exigerProprietaire(rendezVousFacade.rechercher(dto.getIdRendezVous()).getIdUtilisateur());
            if (dto.getStatut() != null && !dto.getStatut().isBlank()) {
                String statut = dto.getStatut().trim().toUpperCase(Locale.ROOT);
                if (!STATUTS_CLIENT.contains(statut)) {
                    throw ControleAcces.refus("Ce changement de statut est réservé au personnel.");
                }
                dto.setStatut(statut);
            }
            // Le rendez-vous reste celui de son titulaire.
            dto.setIdUtilisateur(null);
        }
        return rendezVousFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        rendezVousFacade.supprimer(id);
    }
}
