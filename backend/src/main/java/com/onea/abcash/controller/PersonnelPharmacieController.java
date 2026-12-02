package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.PersonnelPharmacieFacade;
import com.onea.abcash.presentation.dto.PersonnelPharmacieDto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/personnel-pharmacie")
@SecurityRequirement(name = "Authorization")
public class PersonnelPharmacieController {

    private final PersonnelPharmacieFacade personnelPharmacieFacade;

    public PersonnelPharmacieController(PersonnelPharmacieFacade personnelPharmacieFacade) {
        this.personnelPharmacieFacade = personnelPharmacieFacade;
    }

    @GetMapping("/lister")
    @Logged
    public List<PersonnelPharmacieDto> lister() {
        return personnelPharmacieFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public PersonnelPharmacieDto rechercher(@PathVariable UUID id) {
        return personnelPharmacieFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public PersonnelPharmacieDto enregistrer(@RequestBody PersonnelPharmacieDto dto) {
        return personnelPharmacieFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public PersonnelPharmacieDto modifier(@RequestBody PersonnelPharmacieDto dto) {
        return personnelPharmacieFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        personnelPharmacieFacade.supprimer(id);
    }
}
