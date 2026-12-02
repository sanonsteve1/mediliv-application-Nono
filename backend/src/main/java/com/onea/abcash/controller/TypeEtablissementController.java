package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.TypeEtablissementFacade;
import com.onea.abcash.presentation.dto.TypeEtablissementDto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/type-etablissement")
@SecurityRequirement(name = "Authorization")
public class TypeEtablissementController {

    private final TypeEtablissementFacade typeEtablissementFacade;

    public TypeEtablissementController(TypeEtablissementFacade typeEtablissementFacade) {
        this.typeEtablissementFacade = typeEtablissementFacade;
    }

    @GetMapping("/lister")
    @Logged
    public List<TypeEtablissementDto> lister() {
        return typeEtablissementFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public TypeEtablissementDto rechercher(@PathVariable UUID id) {
        return typeEtablissementFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public TypeEtablissementDto enregistrer(@RequestBody TypeEtablissementDto dto) {
        return typeEtablissementFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public TypeEtablissementDto modifier(@RequestBody TypeEtablissementDto dto) {
        return typeEtablissementFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        typeEtablissementFacade.supprimer(id);
    }
}
