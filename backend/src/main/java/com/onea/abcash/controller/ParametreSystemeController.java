package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.ParametreSystemeFacade;
import com.onea.abcash.presentation.dto.ParametreSystemeDto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/parametre-systeme")
@SecurityRequirement(name = "Authorization")
public class ParametreSystemeController {

    private final ParametreSystemeFacade parametreSystemeFacade;

    public ParametreSystemeController(ParametreSystemeFacade parametreSystemeFacade) {
        this.parametreSystemeFacade = parametreSystemeFacade;
    }

    @GetMapping("/lister")
    @Logged
    public List<ParametreSystemeDto> lister() {
        return parametreSystemeFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public ParametreSystemeDto rechercher(@PathVariable UUID id) {
        return parametreSystemeFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public ParametreSystemeDto enregistrer(@RequestBody ParametreSystemeDto dto) {
        return parametreSystemeFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public ParametreSystemeDto modifier(@RequestBody ParametreSystemeDto dto) {
        return parametreSystemeFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        parametreSystemeFacade.supprimer(id);
    }
}
