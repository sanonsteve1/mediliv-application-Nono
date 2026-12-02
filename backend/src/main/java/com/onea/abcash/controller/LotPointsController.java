package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.LotPointsFacade;
import com.onea.abcash.presentation.dto.LotPointsDto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/lot-points")
@SecurityRequirement(name = "Authorization")
public class LotPointsController {

    private final LotPointsFacade lotPointsFacade;

    public LotPointsController(LotPointsFacade lotPointsFacade) {
        this.lotPointsFacade = lotPointsFacade;
    }

    @GetMapping("/lister")
    @Logged
    public List<LotPointsDto> lister() {
        return lotPointsFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public LotPointsDto rechercher(@PathVariable UUID id) {
        return lotPointsFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @Logged
    public LotPointsDto enregistrer(@RequestBody LotPointsDto dto) {
        return lotPointsFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @Logged
    public LotPointsDto modifier(@RequestBody LotPointsDto dto) {
        return lotPointsFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        lotPointsFacade.supprimer(id);
    }
}
