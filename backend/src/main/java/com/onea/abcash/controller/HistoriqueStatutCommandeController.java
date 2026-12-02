package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.HistoriqueStatutCommandeFacade;
import com.onea.abcash.presentation.dto.HistoriqueStatutCommandeDto;
import com.onea.abcash.security.ControleAcces;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/historique-statut-commande")
@SecurityRequirement(name = "Authorization")
public class HistoriqueStatutCommandeController {

    private final HistoriqueStatutCommandeFacade historiqueStatutCommandeFacade;
    private final ControleAcces acces;

    public HistoriqueStatutCommandeController(HistoriqueStatutCommandeFacade historiqueStatutCommandeFacade,
                                              ControleAcces acces) {
        this.historiqueStatutCommandeFacade = historiqueStatutCommandeFacade;
        this.acces = acces;
    }

    @GetMapping("/lister")
    @Logged
    public List<HistoriqueStatutCommandeDto> lister() {
        // Le personnel voit tout ; un client, l'historique de ses commandes.
        return acces.restreindreParCommande(
                historiqueStatutCommandeFacade.lister(), HistoriqueStatutCommandeDto::getIdCommande);
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public HistoriqueStatutCommandeDto rechercher(@PathVariable UUID id) {
        return historiqueStatutCommandeFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @Logged
    public HistoriqueStatutCommandeDto enregistrer(@RequestBody HistoriqueStatutCommandeDto dto) {
        return historiqueStatutCommandeFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @Logged
    public HistoriqueStatutCommandeDto modifier(@RequestBody HistoriqueStatutCommandeDto dto) {
        return historiqueStatutCommandeFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        historiqueStatutCommandeFacade.supprimer(id);
    }
}
