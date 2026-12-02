package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.AffectationPointsFacade;
import com.onea.abcash.presentation.dto.AffectationPointsDto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/affectation-points")
@SecurityRequirement(name = "Authorization")
public class AffectationPointsController {

    private final AffectationPointsFacade affectationPointsFacade;

    public AffectationPointsController(AffectationPointsFacade affectationPointsFacade) {
        this.affectationPointsFacade = affectationPointsFacade;
    }

    @GetMapping("/lister")
    @Logged
    public List<AffectationPointsDto> lister() {
        return affectationPointsFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public AffectationPointsDto rechercher(@PathVariable UUID id) {
        return affectationPointsFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @Logged
    public AffectationPointsDto enregistrer(@RequestBody AffectationPointsDto dto) {
        return affectationPointsFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @Logged
    public AffectationPointsDto modifier(@RequestBody AffectationPointsDto dto) {
        return affectationPointsFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        affectationPointsFacade.supprimer(id);
    }
}
