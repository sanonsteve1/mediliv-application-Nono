package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.SuiviLivraisonFacade;
import com.onea.abcash.presentation.dto.SuiviLivraisonDto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/suivi-livraison")
@SecurityRequirement(name = "Authorization")
public class SuiviLivraisonController {

    private final SuiviLivraisonFacade suiviLivraisonFacade;

    public SuiviLivraisonController(SuiviLivraisonFacade suiviLivraisonFacade) {
        this.suiviLivraisonFacade = suiviLivraisonFacade;
    }

    @GetMapping("/lister")
    @Logged
    public List<SuiviLivraisonDto> lister() {
        return suiviLivraisonFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public SuiviLivraisonDto rechercher(@PathVariable UUID id) {
        return suiviLivraisonFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @Logged
    public SuiviLivraisonDto enregistrer(@RequestBody SuiviLivraisonDto dto) {
        return suiviLivraisonFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @Logged
    public SuiviLivraisonDto modifier(@RequestBody SuiviLivraisonDto dto) {
        return suiviLivraisonFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        suiviLivraisonFacade.supprimer(id);
    }
}
