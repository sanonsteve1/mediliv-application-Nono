package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.NiveauFideliteFacade;
import com.onea.abcash.presentation.dto.NiveauFideliteDto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/niveau-fidelite")
@SecurityRequirement(name = "Authorization")
public class NiveauFideliteController {

    private final NiveauFideliteFacade niveauFideliteFacade;

    public NiveauFideliteController(NiveauFideliteFacade niveauFideliteFacade) {
        this.niveauFideliteFacade = niveauFideliteFacade;
    }

    @GetMapping("/lister")
    @Logged
    public List<NiveauFideliteDto> lister() {
        return niveauFideliteFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public NiveauFideliteDto rechercher(@PathVariable UUID id) {
        return niveauFideliteFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public NiveauFideliteDto enregistrer(@RequestBody NiveauFideliteDto dto) {
        return niveauFideliteFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public NiveauFideliteDto modifier(@RequestBody NiveauFideliteDto dto) {
        return niveauFideliteFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        niveauFideliteFacade.supprimer(id);
    }
}
