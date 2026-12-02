package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.ProduitFacade;
import com.onea.abcash.presentation.dto.ProduitDto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/produit")
@SecurityRequirement(name = "Authorization")
public class ProduitController {

    private final ProduitFacade produitFacade;

    public ProduitController(ProduitFacade produitFacade) {
        this.produitFacade = produitFacade;
    }

    @GetMapping("/lister")
    @Logged
    public List<ProduitDto> lister() {
        return produitFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public ProduitDto rechercher(@PathVariable UUID id) {
        return produitFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public ProduitDto enregistrer(@RequestBody ProduitDto dto) {
        return produitFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public ProduitDto modifier(@RequestBody ProduitDto dto) {
        return produitFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        produitFacade.supprimer(id);
    }
}
