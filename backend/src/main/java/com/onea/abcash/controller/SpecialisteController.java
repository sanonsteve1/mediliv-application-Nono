package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.SpecialisteFacade;
import com.onea.abcash.presentation.dto.SpecialisteDto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/specialiste")
@SecurityRequirement(name = "Authorization")
public class SpecialisteController {

    private final SpecialisteFacade specialisteFacade;

    public SpecialisteController(SpecialisteFacade specialisteFacade) {
        this.specialisteFacade = specialisteFacade;
    }

    @GetMapping("/lister")
    @Logged
    public List<SpecialisteDto> lister() {
        return specialisteFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public SpecialisteDto rechercher(@PathVariable UUID id) {
        return specialisteFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public SpecialisteDto enregistrer(@RequestBody SpecialisteDto dto) {
        return specialisteFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public SpecialisteDto modifier(@RequestBody SpecialisteDto dto) {
        return specialisteFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        specialisteFacade.supprimer(id);
    }
}
