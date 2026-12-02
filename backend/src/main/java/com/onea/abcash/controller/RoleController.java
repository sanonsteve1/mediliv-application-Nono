package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.RoleFacade;
import com.onea.abcash.presentation.dto.RoleDto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/role")
@SecurityRequirement(name = "Authorization")
public class RoleController {

    private final RoleFacade roleFacade;

    public RoleController(RoleFacade roleFacade) {
        this.roleFacade = roleFacade;
    }

    @GetMapping("/lister")
    @Logged
    public List<RoleDto> lister() {
        return roleFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public RoleDto rechercher(@PathVariable UUID id) {
        return roleFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public RoleDto enregistrer(@RequestBody RoleDto dto) {
        return roleFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public RoleDto modifier(@RequestBody RoleDto dto) {
        return roleFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        roleFacade.supprimer(id);
    }
}
