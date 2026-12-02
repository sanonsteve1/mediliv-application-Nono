package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.JetonCarteFideliteFacade;
import com.onea.abcash.presentation.dto.JetonCarteFideliteDto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/jeton-carte-fidelite")
@SecurityRequirement(name = "Authorization")
public class JetonCarteFideliteController {

    private final JetonCarteFideliteFacade jetonCarteFideliteFacade;

    public JetonCarteFideliteController(JetonCarteFideliteFacade jetonCarteFideliteFacade) {
        this.jetonCarteFideliteFacade = jetonCarteFideliteFacade;
    }

    @GetMapping("/lister")
    @Logged
    public List<JetonCarteFideliteDto> lister() {
        return jetonCarteFideliteFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public JetonCarteFideliteDto rechercher(@PathVariable UUID id) {
        return jetonCarteFideliteFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @Logged
    public JetonCarteFideliteDto enregistrer(@RequestBody JetonCarteFideliteDto dto) {
        return jetonCarteFideliteFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @Logged
    public JetonCarteFideliteDto modifier(@RequestBody JetonCarteFideliteDto dto) {
        return jetonCarteFideliteFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        jetonCarteFideliteFacade.supprimer(id);
    }
}
