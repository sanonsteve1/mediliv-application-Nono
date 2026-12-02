package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.domain.SpecialisteSpecialiteId;
import com.onea.abcash.facade.SpecialisteSpecialiteFacade;
import com.onea.abcash.presentation.dto.SpecialisteSpecialiteDto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/specialiste-specialite")
@SecurityRequirement(name = "Authorization")
public class SpecialisteSpecialiteController {

    private final SpecialisteSpecialiteFacade specialisteSpecialiteFacade;

    public SpecialisteSpecialiteController(SpecialisteSpecialiteFacade specialisteSpecialiteFacade) {
        this.specialisteSpecialiteFacade = specialisteSpecialiteFacade;
    }

    @GetMapping("/lister")
    @Logged
    public List<SpecialisteSpecialiteDto> lister() {
        return specialisteSpecialiteFacade.lister();
    }

    @GetMapping("/rechercher/{id1}/{id2}")
    @Logged
    public SpecialisteSpecialiteDto rechercher(@PathVariable UUID id1, @PathVariable UUID id2) {
        return specialisteSpecialiteFacade.rechercher(new SpecialisteSpecialiteId(id1, id2));
    }

    @PostMapping("/enregistrer")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public SpecialisteSpecialiteDto enregistrer(@RequestBody SpecialisteSpecialiteDto dto) {
        return specialisteSpecialiteFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public SpecialisteSpecialiteDto modifier(@RequestBody SpecialisteSpecialiteDto dto) {
        return specialisteSpecialiteFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id1}/{id2}")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public void supprimer(@PathVariable UUID id1, @PathVariable UUID id2) {
        specialisteSpecialiteFacade.supprimer(new SpecialisteSpecialiteId(id1, id2));
    }
}
