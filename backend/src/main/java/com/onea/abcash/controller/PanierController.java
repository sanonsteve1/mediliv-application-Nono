package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.PanierFacade;
import com.onea.abcash.presentation.dto.PanierDto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/panier")
@SecurityRequirement(name = "Authorization")
public class PanierController {

    private final PanierFacade panierFacade;

    public PanierController(PanierFacade panierFacade) {
        this.panierFacade = panierFacade;
    }

    @GetMapping("/lister")
    @Logged
    public List<PanierDto> lister() {
        return panierFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public PanierDto rechercher(@PathVariable UUID id) {
        return panierFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @Logged
    public PanierDto enregistrer(@RequestBody PanierDto dto) {
        return panierFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @Logged
    public PanierDto modifier(@RequestBody PanierDto dto) {
        return panierFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        panierFacade.supprimer(id);
    }
}
