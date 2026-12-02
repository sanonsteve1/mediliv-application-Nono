package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.ProgrammeFideliteFacade;
import com.onea.abcash.presentation.dto.ProgrammeFideliteDto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/programme-fidelite")
@SecurityRequirement(name = "Authorization")
public class ProgrammeFideliteController {

    private final ProgrammeFideliteFacade programmeFideliteFacade;

    public ProgrammeFideliteController(ProgrammeFideliteFacade programmeFideliteFacade) {
        this.programmeFideliteFacade = programmeFideliteFacade;
    }

    @GetMapping("/lister")
    @Logged
    public List<ProgrammeFideliteDto> lister() {
        return programmeFideliteFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public ProgrammeFideliteDto rechercher(@PathVariable UUID id) {
        return programmeFideliteFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public ProgrammeFideliteDto enregistrer(@RequestBody ProgrammeFideliteDto dto) {
        return programmeFideliteFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public ProgrammeFideliteDto modifier(@RequestBody ProgrammeFideliteDto dto) {
        return programmeFideliteFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        programmeFideliteFacade.supprimer(id);
    }
}
