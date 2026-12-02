package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.EtablissementSanteFacade;
import com.onea.abcash.presentation.dto.EtablissementSanteDto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/etablissement-sante")
@SecurityRequirement(name = "Authorization")
public class EtablissementSanteController {

    private final EtablissementSanteFacade etablissementSanteFacade;

    public EtablissementSanteController(EtablissementSanteFacade etablissementSanteFacade) {
        this.etablissementSanteFacade = etablissementSanteFacade;
    }

    @GetMapping("/lister")
    @Logged
    public List<EtablissementSanteDto> lister() {
        return etablissementSanteFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public EtablissementSanteDto rechercher(@PathVariable UUID id) {
        return etablissementSanteFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public EtablissementSanteDto enregistrer(@RequestBody EtablissementSanteDto dto) {
        return etablissementSanteFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public EtablissementSanteDto modifier(@RequestBody EtablissementSanteDto dto) {
        return etablissementSanteFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        etablissementSanteFacade.supprimer(id);
    }
}
