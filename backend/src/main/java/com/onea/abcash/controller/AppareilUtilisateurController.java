package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.AppareilUtilisateurFacade;
import com.onea.abcash.presentation.dto.AppareilUtilisateurDto;
import com.onea.abcash.security.ControleAcces;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

/**
 * Appareils recevant les notifications. Chacun n'enregistre que son propre
 * appareil ; la consultation et la gestion sont réservées au personnel (règle
 * par URL dans SecurityConfig).
 */
@RestController
@RequestMapping("${api.prefix}/appareil-utilisateur")
@SecurityRequirement(name = "Authorization")
public class AppareilUtilisateurController {

    private final AppareilUtilisateurFacade appareilUtilisateurFacade;
    private final ControleAcces acces;

    public AppareilUtilisateurController(AppareilUtilisateurFacade appareilUtilisateurFacade, ControleAcces acces) {
        this.appareilUtilisateurFacade = appareilUtilisateurFacade;
        this.acces = acces;
    }

    @GetMapping("/lister")
    @Logged
    public List<AppareilUtilisateurDto> lister() {
        return appareilUtilisateurFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public AppareilUtilisateurDto rechercher(@PathVariable UUID id) {
        return appareilUtilisateurFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @Logged
    public AppareilUtilisateurDto enregistrer(@RequestBody AppareilUtilisateurDto dto) {
        if (!acces.estAdmin()) {
            // L'appareil est rattaché au compte connecté, jamais à un autre :
            // sinon on pourrait détourner les notifications d'un utilisateur.
            dto.setIdAppareil(null);
            dto.setIdUtilisateur(acces.idUtilisateur());
        }
        return appareilUtilisateurFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @Logged
    public AppareilUtilisateurDto modifier(@RequestBody AppareilUtilisateurDto dto) {
        return appareilUtilisateurFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        appareilUtilisateurFacade.supprimer(id);
    }
}
