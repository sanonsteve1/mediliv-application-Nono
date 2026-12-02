package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.CategorieProduitFacade;
import com.onea.abcash.presentation.dto.CategorieProduitDto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/categorie-produit")
@SecurityRequirement(name = "Authorization")
public class CategorieProduitController {

    private final CategorieProduitFacade categorieProduitFacade;

    public CategorieProduitController(CategorieProduitFacade categorieProduitFacade) {
        this.categorieProduitFacade = categorieProduitFacade;
    }

    @GetMapping("/lister")
    @Logged
    public List<CategorieProduitDto> lister() {
        return categorieProduitFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public CategorieProduitDto rechercher(@PathVariable UUID id) {
        return categorieProduitFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public CategorieProduitDto enregistrer(@RequestBody CategorieProduitDto dto) {
        return categorieProduitFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public CategorieProduitDto modifier(@RequestBody CategorieProduitDto dto) {
        return categorieProduitFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        categorieProduitFacade.supprimer(id);
    }
}
