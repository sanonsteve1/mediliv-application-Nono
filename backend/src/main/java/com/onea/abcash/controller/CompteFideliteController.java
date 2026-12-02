package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.CompteFideliteFacade;
import com.onea.abcash.presentation.dto.CompteFideliteDto;
import com.onea.abcash.security.ControleAcces;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/compte-fidelite")
@SecurityRequirement(name = "Authorization")
public class CompteFideliteController {

    private final CompteFideliteFacade compteFideliteFacade;
    private final ControleAcces acces;

    public CompteFideliteController(CompteFideliteFacade compteFideliteFacade, ControleAcces acces) {
        this.compteFideliteFacade = compteFideliteFacade;
        this.acces = acces;
    }

    @GetMapping("/lister")
    @Logged
    public List<CompteFideliteDto> lister() {
        // Le personnel voit tout ; un client, son propre compte de fidélité.
        return acces.restreindre(compteFideliteFacade.lister(), CompteFideliteDto::getIdUtilisateur);
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public CompteFideliteDto rechercher(@PathVariable UUID id) {
        return compteFideliteFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @Logged
    public CompteFideliteDto enregistrer(@RequestBody CompteFideliteDto dto) {
        return compteFideliteFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @Logged
    public CompteFideliteDto modifier(@RequestBody CompteFideliteDto dto) {
        return compteFideliteFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        compteFideliteFacade.supprimer(id);
    }
}
