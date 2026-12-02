package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.JournalActiviteFacade;
import com.onea.abcash.presentation.dto.JournalActiviteDto;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/journal-activite")
@SecurityRequirement(name = "Authorization")
public class JournalActiviteController {

    private final JournalActiviteFacade journalActiviteFacade;

    public JournalActiviteController(JournalActiviteFacade journalActiviteFacade) {
        this.journalActiviteFacade = journalActiviteFacade;
    }

    @GetMapping("/lister")
    @Logged
    public List<JournalActiviteDto> lister() {
        return journalActiviteFacade.lister();
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public JournalActiviteDto rechercher(@PathVariable UUID id) {
        return journalActiviteFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public JournalActiviteDto enregistrer(@RequestBody JournalActiviteDto dto) {
        return journalActiviteFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public JournalActiviteDto modifier(@RequestBody JournalActiviteDto dto) {
        return journalActiviteFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @PreAuthorize("hasAnyAuthority('ADMIN', 'EMPLOYE')")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        journalActiviteFacade.supprimer(id);
    }
}
