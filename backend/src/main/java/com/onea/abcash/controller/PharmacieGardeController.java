package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.PharmacieGardeFacade;
import com.onea.abcash.presentation.dto.OnpbfSyncResultat;
import com.onea.abcash.presentation.dto.PharmacieGardeDto;
import com.onea.abcash.service.onpbf.OnpbfSyncService;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/pharmacie-garde")
@SecurityRequirement(name = "Authorization")
public class PharmacieGardeController {

    private final PharmacieGardeFacade pharmacieGardeFacade;
    private final OnpbfSyncService onpbfSyncService;

    public PharmacieGardeController(PharmacieGardeFacade pharmacieGardeFacade, OnpbfSyncService onpbfSyncService) {
        this.pharmacieGardeFacade = pharmacieGardeFacade;
        this.onpbfSyncService = onpbfSyncService;
    }

    @PostMapping("/synchroniser")
    @PreAuthorize("hasAuthority('ADMIN')")
    @Logged
    public OnpbfSyncResultat synchroniser() {
        return onpbfSyncService.synchroniser();
    }

    @GetMapping("/lister")
    @Logged
    public List<PharmacieGardeDto> lister() {
        return pharmacieGardeFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public PharmacieGardeDto rechercher(@PathVariable UUID id) {
        return pharmacieGardeFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public PharmacieGardeDto enregistrer(@RequestBody PharmacieGardeDto dto) {
        return pharmacieGardeFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public PharmacieGardeDto modifier(@RequestBody PharmacieGardeDto dto) {
        return pharmacieGardeFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        pharmacieGardeFacade.supprimer(id);
    }
}
