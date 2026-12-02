package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.TentativePaiementFacade;
import com.onea.abcash.presentation.dto.TentativePaiementDto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/tentative-paiement")
@SecurityRequirement(name = "Authorization")
public class TentativePaiementController {

    private final TentativePaiementFacade tentativePaiementFacade;

    public TentativePaiementController(TentativePaiementFacade tentativePaiementFacade) {
        this.tentativePaiementFacade = tentativePaiementFacade;
    }

    @GetMapping("/lister")
    @Logged
    public List<TentativePaiementDto> lister() {
        return tentativePaiementFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public TentativePaiementDto rechercher(@PathVariable UUID id) {
        return tentativePaiementFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @Logged
    public TentativePaiementDto enregistrer(@RequestBody TentativePaiementDto dto) {
        return tentativePaiementFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @Logged
    public TentativePaiementDto modifier(@RequestBody TentativePaiementDto dto) {
        return tentativePaiementFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        tentativePaiementFacade.supprimer(id);
    }
}
