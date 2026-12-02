package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.StockProduitFacade;
import com.onea.abcash.presentation.dto.StockProduitDto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/stock-produit")
@SecurityRequirement(name = "Authorization")
public class StockProduitController {

    private final StockProduitFacade stockProduitFacade;

    public StockProduitController(StockProduitFacade stockProduitFacade) {
        this.stockProduitFacade = stockProduitFacade;
    }

    @GetMapping("/lister")
    @Logged
    public List<StockProduitDto> lister() {
        return stockProduitFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public StockProduitDto rechercher(@PathVariable UUID id) {
        return stockProduitFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public StockProduitDto enregistrer(@RequestBody StockProduitDto dto) {
        return stockProduitFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public StockProduitDto modifier(@RequestBody StockProduitDto dto) {
        return stockProduitFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        stockProduitFacade.supprimer(id);
    }
}
