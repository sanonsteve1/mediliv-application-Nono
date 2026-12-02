package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.PharmacieFacade;
import com.onea.abcash.presentation.dto.PharmacieDto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/pharmacie")
@SecurityRequirement(name = "Authorization")
public class PharmacieController {

    private final PharmacieFacade pharmacieFacade;

    public PharmacieController(PharmacieFacade pharmacieFacade) {
        this.pharmacieFacade = pharmacieFacade;
    }

    @GetMapping("/lister")
    @Logged
    public List<PharmacieDto> lister() {
        return pharmacieFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public PharmacieDto rechercher(@PathVariable UUID id) {
        return pharmacieFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public PharmacieDto enregistrer(@RequestBody PharmacieDto dto) {
        return pharmacieFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public PharmacieDto modifier(@RequestBody PharmacieDto dto) {
        return pharmacieFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        pharmacieFacade.supprimer(id);
    }
}
