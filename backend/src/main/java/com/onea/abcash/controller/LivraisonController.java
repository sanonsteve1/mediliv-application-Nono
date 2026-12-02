package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.LivraisonFacade;
import com.onea.abcash.presentation.dto.LivraisonDto;
import com.onea.abcash.presentation.dto.LivraisonStatutRequest;
import com.onea.abcash.presentation.dto.TourneeLivraisonDto;
import com.onea.abcash.service.LivreurTourneeService;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/livraison")
@SecurityRequirement(name = "Authorization")
public class LivraisonController {

    private final LivraisonFacade livraisonFacade;
    private final LivreurTourneeService livreurTourneeService;

    public LivraisonController(LivraisonFacade livraisonFacade, LivreurTourneeService livreurTourneeService) {
        this.livraisonFacade = livraisonFacade;
        this.livreurTourneeService = livreurTourneeService;
    }

    @GetMapping("/tournees")
    @Logged
    public List<TourneeLivraisonDto> tournees() {
        return livreurTourneeService.lister();
    }

    @PostMapping("/prendre/{id}")
    @Logged
    public TourneeLivraisonDto prendre(@PathVariable UUID id) {
        return livreurTourneeService.prendre(id);
    }

    @PostMapping("/statut/{id}")
    @Logged
    public TourneeLivraisonDto statut(@PathVariable UUID id, @RequestBody LivraisonStatutRequest request) {
        return livreurTourneeService.changerStatut(id, request);
    }

    @GetMapping("/lister")
    @Logged
    public List<LivraisonDto> lister() {
        return livraisonFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public LivraisonDto rechercher(@PathVariable UUID id) {
        return livraisonFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @Logged
    public LivraisonDto enregistrer(@RequestBody LivraisonDto dto) {
        return livraisonFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @Logged
    public LivraisonDto modifier(@RequestBody LivraisonDto dto) {
        return livraisonFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        livraisonFacade.supprimer(id);
    }
}
