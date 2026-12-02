package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.RecompenseFacade;
import com.onea.abcash.presentation.dto.RecompenseDto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/recompense")
@SecurityRequirement(name = "Authorization")
public class RecompenseController {

    private final RecompenseFacade recompenseFacade;

    public RecompenseController(RecompenseFacade recompenseFacade) {
        this.recompenseFacade = recompenseFacade;
    }

    @GetMapping("/lister")
    @Logged
    public List<RecompenseDto> lister() {
        return recompenseFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public RecompenseDto rechercher(@PathVariable UUID id) {
        return recompenseFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public RecompenseDto enregistrer(@RequestBody RecompenseDto dto) {
        return recompenseFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public RecompenseDto modifier(@RequestBody RecompenseDto dto) {
        return recompenseFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        recompenseFacade.supprimer(id);
    }
}
