package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.DisponibiliteSpecialisteFacade;
import com.onea.abcash.presentation.dto.DisponibiliteSpecialisteDto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/disponibilite-specialiste")
@SecurityRequirement(name = "Authorization")
public class DisponibiliteSpecialisteController {

    private final DisponibiliteSpecialisteFacade disponibiliteSpecialisteFacade;

    public DisponibiliteSpecialisteController(DisponibiliteSpecialisteFacade disponibiliteSpecialisteFacade) {
        this.disponibiliteSpecialisteFacade = disponibiliteSpecialisteFacade;
    }

    @GetMapping("/lister")
    @Logged
    public List<DisponibiliteSpecialisteDto> lister() {
        return disponibiliteSpecialisteFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public DisponibiliteSpecialisteDto rechercher(@PathVariable UUID id) {
        return disponibiliteSpecialisteFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public DisponibiliteSpecialisteDto enregistrer(@RequestBody DisponibiliteSpecialisteDto dto) {
        return disponibiliteSpecialisteFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public DisponibiliteSpecialisteDto modifier(@RequestBody DisponibiliteSpecialisteDto dto) {
        return disponibiliteSpecialisteFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        disponibiliteSpecialisteFacade.supprimer(id);
    }
}
