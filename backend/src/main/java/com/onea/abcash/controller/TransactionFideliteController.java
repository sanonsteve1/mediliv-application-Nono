package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.TransactionFideliteFacade;
import com.onea.abcash.presentation.dto.TransactionFideliteDto;
import com.onea.abcash.security.ControleAcces;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/transaction-fidelite")
@SecurityRequirement(name = "Authorization")
public class TransactionFideliteController {

    private final TransactionFideliteFacade transactionFideliteFacade;
    private final ControleAcces acces;

    public TransactionFideliteController(TransactionFideliteFacade transactionFideliteFacade, ControleAcces acces) {
        this.transactionFideliteFacade = transactionFideliteFacade;
        this.acces = acces;
    }

    @GetMapping("/lister")
    @Logged
    public List<TransactionFideliteDto> lister() {
        // Le personnel voit tout ; un client, les mouvements de son compte.
        return acces.restreindreParCompteFidelite(
                transactionFideliteFacade.lister(), TransactionFideliteDto::getIdCompteFidelite);
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public TransactionFideliteDto rechercher(@PathVariable UUID id) {
        return transactionFideliteFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @Logged
    public TransactionFideliteDto enregistrer(@RequestBody TransactionFideliteDto dto) {
        return transactionFideliteFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @Logged
    public TransactionFideliteDto modifier(@RequestBody TransactionFideliteDto dto) {
        return transactionFideliteFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        transactionFideliteFacade.supprimer(id);
    }
}
