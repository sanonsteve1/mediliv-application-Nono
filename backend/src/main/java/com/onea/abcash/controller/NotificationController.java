package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.NotificationFacade;
import com.onea.abcash.presentation.dto.NotificationDto;
import com.onea.abcash.security.ControleAcces;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/notification")
@SecurityRequirement(name = "Authorization")
public class NotificationController {

    private final NotificationFacade notificationFacade;
    private final ControleAcces acces;

    public NotificationController(NotificationFacade notificationFacade, ControleAcces acces) {
        this.notificationFacade = notificationFacade;
        this.acces = acces;
    }

    @GetMapping("/lister")
    @Logged
    public List<NotificationDto> lister() {
        // Le personnel voit tout ; un client, les notifications dont il est destinataire.
        return acces.restreindreParNotification(notificationFacade.lister(), NotificationDto::getIdNotification);
    }

    @GetMapping("/rechercher/{id}")
    @Logged
    public NotificationDto rechercher(@PathVariable UUID id) {
        return notificationFacade.rechercher(id);
    }

    @PostMapping("/enregistrer")
    @Logged
    public NotificationDto enregistrer(@RequestBody NotificationDto dto) {
        return notificationFacade.enregistrer(dto);
    }

    @PutMapping("/modifier")
    @Logged
    public NotificationDto modifier(@RequestBody NotificationDto dto) {
        return notificationFacade.modifier(dto);
    }

    @DeleteMapping("/supprimer/{id}")
    @Logged
    public void supprimer(@PathVariable UUID id) {
        notificationFacade.supprimer(id);
    }
}
