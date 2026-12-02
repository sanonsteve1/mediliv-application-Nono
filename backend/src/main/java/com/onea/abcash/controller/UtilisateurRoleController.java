package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.domain.UtilisateurRoleId;
import com.onea.abcash.facade.UtilisateurRoleFacade;
import com.onea.abcash.presentation.dto.UtilisateurRoleDto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/utilisateur-role")
@SecurityRequirement(name = "Authorization")
public class UtilisateurRoleController {

    private final UtilisateurRoleFacade utilisateurRoleFacade;

    public UtilisateurRoleController(UtilisateurRoleFacade utilisateurRoleFacade) {
        this.utilisateurRoleFacade = utilisateurRoleFacade;
    }

    @GetMapping("/lister")
    @Logged
    public List<UtilisateurRoleDto> lister() {
        return utilisateurRoleFacade.lister();
    }

    @GetMapping("/rechercher/{id1}/{id2}")
    @Logged
    public UtilisateurRoleDto rechercher(@PathVariable UUID id1, @PathVariable UUID id2) {
        return utilisateurRoleFacade.rechercher(new UtilisateurRoleId(id1, id2));
    }

    @PostMapping("/enregistrer")
    @Logged
    public UtilisateurRoleDto enregistrer(@RequestBody UtilisateurRoleDto dto) {
        return utilisateurRoleFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @Logged
    public UtilisateurRoleDto modifier(@RequestBody UtilisateurRoleDto dto) {
        return utilisateurRoleFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id1}/{id2}")
    @Logged
    public void supprimer(@PathVariable UUID id1, @PathVariable UUID id2) {
        utilisateurRoleFacade.supprimer(new UtilisateurRoleId(id1, id2));
    }
}
