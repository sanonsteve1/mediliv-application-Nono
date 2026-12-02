package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.RegleFideliteFacade;
import com.onea.abcash.presentation.dto.RegleFideliteDto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/regle-fidelite")
@SecurityRequirement(name = "Authorization")
public class RegleFideliteController {

    private final RegleFideliteFacade regleFideliteFacade;

    public RegleFideliteController(RegleFideliteFacade regleFideliteFacade) {
        this.regleFideliteFacade = regleFideliteFacade;
    }

    @GetMapping("/lister")
    @Logged
    public List<RegleFideliteDto> lister() {
        return regleFideliteFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public RegleFideliteDto rechercher(@PathVariable UUID id) {
        return regleFideliteFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public RegleFideliteDto enregistrer(@RequestBody RegleFideliteDto dto) {
        return regleFideliteFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public RegleFideliteDto modifier(@RequestBody RegleFideliteDto dto) {
        return regleFideliteFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        regleFideliteFacade.supprimer(id);
    }
}
