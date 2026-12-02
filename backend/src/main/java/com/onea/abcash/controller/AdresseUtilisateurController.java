package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.AdresseUtilisateurFacade;
import com.onea.abcash.presentation.dto.AdresseUtilisateurDto;
import com.onea.abcash.security.ControleAcces;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;
import java.util.UUID;

/** Adresses : un client ne voit et ne gère que les siennes. */
@RestController
@RequestMapping("${api.prefix}/adresse-utilisateur")
@SecurityRequirement(name = "Authorization")
public class AdresseUtilisateurController {

    private final AdresseUtilisateurFacade adresseUtilisateurFacade;
    private final ControleAcces acces;

    public AdresseUtilisateurController(AdresseUtilisateurFacade adresseUtilisateurFacade, ControleAcces acces) {
        this.adresseUtilisateurFacade = adresseUtilisateurFacade;
        this.acces = acces;
    }

    @GetMapping("/lister")
    @Logged
    public List<AdresseUtilisateurDto> lister() {
        return acces.restreindre(adresseUtilisateurFacade.lister(), AdresseUtilisateurDto::getIdUtilisateur);
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public AdresseUtilisateurDto rechercher(@PathVariable UUID id) {
        AdresseUtilisateurDto dto = adresseUtilisateurFacade.rechercher(id);
        acces.exigerProprietaire(dto.getIdUtilisateur());
        return dto;
    }

    @PostMapping("/enregistrer")
    @Logged
    public AdresseUtilisateurDto enregistrer(@RequestBody AdresseUtilisateurDto dto) {
        if (!acces.estPersonnel()) {
            dto.setIdAdresse(null);
            dto.setIdUtilisateur(acces.idUtilisateur());
        }
        return adresseUtilisateurFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @Logged
    public AdresseUtilisateurDto modifier(@RequestBody AdresseUtilisateurDto dto) {
        if (!acces.estPersonnel()) {
            if (dto.getIdAdresse() == null) {
                throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Adresse manquante.");
            }
            acces.exigerProprietaire(adresseUtilisateurFacade.rechercher(dto.getIdAdresse()).getIdUtilisateur());
            // L'adresse reste rattachée à son propriétaire.
            dto.setIdUtilisateur(null);
        }
        return adresseUtilisateurFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        if (!acces.estPersonnel()) {
            acces.exigerProprietaire(adresseUtilisateurFacade.rechercher(id).getIdUtilisateur());
        }
        adresseUtilisateurFacade.supprimer(id);
    }
}
