package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.LignePanierFacade;
import com.onea.abcash.presentation.dto.LignePanierDto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/ligne-panier")
@SecurityRequirement(name = "Authorization")
public class LignePanierController {

    private final LignePanierFacade lignePanierFacade;

    public LignePanierController(LignePanierFacade lignePanierFacade) {
        this.lignePanierFacade = lignePanierFacade;
    }

    @GetMapping("/lister")
    @Logged
    public List<LignePanierDto> lister() {
        return lignePanierFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public LignePanierDto rechercher(@PathVariable UUID id) {
        return lignePanierFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @Logged
    public LignePanierDto enregistrer(@RequestBody LignePanierDto dto) {
        return lignePanierFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @Logged
    public LignePanierDto modifier(@RequestBody LignePanierDto dto) {
        return lignePanierFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        lignePanierFacade.supprimer(id);
    }
}
