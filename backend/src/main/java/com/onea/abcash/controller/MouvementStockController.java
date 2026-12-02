package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.MouvementStockFacade;
import com.onea.abcash.presentation.dto.MouvementStockDto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/mouvement-stock")
@SecurityRequirement(name = "Authorization")
public class MouvementStockController {

    private final MouvementStockFacade mouvementStockFacade;

    public MouvementStockController(MouvementStockFacade mouvementStockFacade) {
        this.mouvementStockFacade = mouvementStockFacade;
    }

    @GetMapping("/lister")
    @Logged
    public List<MouvementStockDto> lister() {
        return mouvementStockFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public MouvementStockDto rechercher(@PathVariable UUID id) {
        return mouvementStockFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public MouvementStockDto enregistrer(@RequestBody MouvementStockDto dto) {
        return mouvementStockFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public MouvementStockDto modifier(@RequestBody MouvementStockDto dto) {
        return mouvementStockFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        mouvementStockFacade.supprimer(id);
    }
}
