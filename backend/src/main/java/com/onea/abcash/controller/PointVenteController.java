package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.PointVenteFacade;
import com.onea.abcash.presentation.dto.PointVenteDto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/point-vente")
@SecurityRequirement(name = "Authorization")
public class PointVenteController {

    private final PointVenteFacade pointVenteFacade;

    public PointVenteController(PointVenteFacade pointVenteFacade) {
        this.pointVenteFacade = pointVenteFacade;
    }

    @GetMapping("/lister")
    @Logged
    public List<PointVenteDto> lister() {
        return pointVenteFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public PointVenteDto rechercher(@PathVariable UUID id) {
        return pointVenteFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public PointVenteDto enregistrer(@RequestBody PointVenteDto dto) {
        return pointVenteFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public PointVenteDto modifier(@RequestBody PointVenteDto dto) {
        return pointVenteFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        pointVenteFacade.supprimer(id);
    }
}
