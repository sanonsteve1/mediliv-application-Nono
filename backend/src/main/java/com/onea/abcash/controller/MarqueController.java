package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.MarqueFacade;
import com.onea.abcash.presentation.dto.MarqueDto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/marque")
@SecurityRequirement(name = "Authorization")
public class MarqueController {

    private final MarqueFacade marqueFacade;

    public MarqueController(MarqueFacade marqueFacade) {
        this.marqueFacade = marqueFacade;
    }

    @GetMapping("/lister")
    @Logged
    public List<MarqueDto> lister() {
        return marqueFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public MarqueDto rechercher(@PathVariable UUID id) {
        return marqueFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public MarqueDto enregistrer(@RequestBody MarqueDto dto) {
        return marqueFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public MarqueDto modifier(@RequestBody MarqueDto dto) {
        return marqueFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        marqueFacade.supprimer(id);
    }
}
