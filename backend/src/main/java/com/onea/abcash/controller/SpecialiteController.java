package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.SpecialiteFacade;
import com.onea.abcash.presentation.dto.SpecialiteDto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/specialite")
@SecurityRequirement(name = "Authorization")
public class SpecialiteController {

    private final SpecialiteFacade specialiteFacade;

    public SpecialiteController(SpecialiteFacade specialiteFacade) {
        this.specialiteFacade = specialiteFacade;
    }

    @GetMapping("/lister")
    @Logged
    public List<SpecialiteDto> lister() {
        return specialiteFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public SpecialiteDto rechercher(@PathVariable UUID id) {
        return specialiteFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public SpecialiteDto enregistrer(@RequestBody SpecialiteDto dto) {
        return specialiteFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public SpecialiteDto modifier(@RequestBody SpecialiteDto dto) {
        return specialiteFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        specialiteFacade.supprimer(id);
    }
}
