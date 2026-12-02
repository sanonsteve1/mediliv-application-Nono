package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.NotificationUtilisateurFacade;
import com.onea.abcash.presentation.dto.NotificationUtilisateurDto;
import com.onea.abcash.security.ControleAcces;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.util.List;
import java.util.UUID;

/**
 * Notifications reçues. Un client lit les siennes, les marque comme lues et
 * les supprime. L'envoi d'une notification est réservé au personnel (règle
 * par URL dans SecurityConfig).
 */
@RestController
@RequestMapping("${api.prefix}/notification-utilisateur")
@SecurityRequirement(name = "Authorization")
public class NotificationUtilisateurController {

    private final NotificationUtilisateurFacade notificationUtilisateurFacade;
    private final ControleAcces acces;

    public NotificationUtilisateurController(NotificationUtilisateurFacade notificationUtilisateurFacade,
                                             ControleAcces acces) {
        this.notificationUtilisateurFacade = notificationUtilisateurFacade;
        this.acces = acces;
    }

    @GetMapping("/lister")
    @Logged
    public List<NotificationUtilisateurDto> lister() {
        return acces.restreindre(
                notificationUtilisateurFacade.lister(), NotificationUtilisateurDto::getIdUtilisateur);
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public NotificationUtilisateurDto rechercher(@PathVariable UUID id) {
        return notificationUtilisateurFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @Logged
    public NotificationUtilisateurDto enregistrer(@RequestBody NotificationUtilisateurDto dto) {
        return notificationUtilisateurFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @Logged
    public NotificationUtilisateurDto modifier(@RequestBody NotificationUtilisateurDto dto) {
        if (acces.estPersonnel()) {
            return notificationUtilisateurFacade.modifier(dto);
        }
        if (dto.getIdNotificationUtilisateur() == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Notification manquante.");
        }
        acces.exigerProprietaire(
                notificationUtilisateurFacade.rechercher(dto.getIdNotificationUtilisateur()).getIdUtilisateur());
        // Un client ne change que l'état de lecture.
        NotificationUtilisateurDto restreint = new NotificationUtilisateurDto();
        restreint.setIdNotificationUtilisateur(dto.getIdNotificationUtilisateur());
        restreint.setEstLue(dto.getEstLue());
        restreint.setDateLecture(dto.getDateLecture());
        return notificationUtilisateurFacade.modifier(restreint);
    }

    @DeleteMapping("/supprimer/{id}")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        if (!acces.estPersonnel()) {
            acces.exigerProprietaire(notificationUtilisateurFacade.rechercher(id).getIdUtilisateur());
        }
        notificationUtilisateurFacade.supprimer(id);
    }
}
