package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.EchangeRecompenseFacade;
import com.onea.abcash.presentation.dto.EchangeRecompenseDto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/echange-recompense")
@SecurityRequirement(name = "Authorization")
public class EchangeRecompenseController {

    private final EchangeRecompenseFacade echangeRecompenseFacade;

    public EchangeRecompenseController(EchangeRecompenseFacade echangeRecompenseFacade) {
        this.echangeRecompenseFacade = echangeRecompenseFacade;
    }

    @GetMapping("/lister")
    @Logged
    public List<EchangeRecompenseDto> lister() {
        return echangeRecompenseFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public EchangeRecompenseDto rechercher(@PathVariable UUID id) {
        return echangeRecompenseFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @Logged
    public EchangeRecompenseDto enregistrer(@RequestBody EchangeRecompenseDto dto) {
        return echangeRecompenseFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @Logged
    public EchangeRecompenseDto modifier(@RequestBody EchangeRecompenseDto dto) {
        return echangeRecompenseFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        echangeRecompenseFacade.supprimer(id);
    }
}
