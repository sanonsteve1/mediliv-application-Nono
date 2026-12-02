package com.onea.abcash.facade;

import com.onea.abcash.domain.NotificationUtilisateur;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.NotificationUtilisateurDto;
import com.onea.abcash.repository.NotificationUtilisateurRepository;
import com.onea.abcash.service.FcmPushService;
import com.onea.abcash.service.RealtimePublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class NotificationUtilisateurFacade {

    private final NotificationUtilisateurRepository notificationUtilisateurRepository;
    private final FcmPushService fcmPushService;
    private final RealtimePublisher realtimePublisher;

    public NotificationUtilisateurFacade(
            NotificationUtilisateurRepository notificationUtilisateurRepository,
            FcmPushService fcmPushService,
            RealtimePublisher realtimePublisher) {
        this.notificationUtilisateurRepository = notificationUtilisateurRepository;
        this.fcmPushService = fcmPushService;
        this.realtimePublisher = realtimePublisher;
    }

    @Transactional(readOnly = true)
    public List<NotificationUtilisateurDto> lister() {
        return notificationUtilisateurRepository.findAll().stream().map(NotificationUtilisateurDto::new).toList();
    }

    @Transactional(readOnly = true)
    public NotificationUtilisateurDto rechercher(UUID id) {
        return notificationUtilisateurRepository.findById(id)
                .map(NotificationUtilisateurDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("NotificationUtilisateur introuvable", List.of(id.toString())));
    }

    @Transactional
    public NotificationUtilisateurDto enregistrer(NotificationUtilisateurDto dto) {
        NotificationUtilisateur entity = new NotificationUtilisateur();
        appliquer(entity, dto);
        if (entity.getEstLue() == null) {
            entity.setEstLue(false);
        }
        if (entity.getEstEnvoyee() == null) {
            entity.setEstEnvoyee(false);
        }
        NotificationUtilisateur saved = notificationUtilisateurRepository.save(entity);
        if (!Boolean.TRUE.equals(saved.getEstEnvoyee())) {
            UUID idUtilisateur = saved.getIdUtilisateur();
            fcmPushService.planifier(() -> fcmPushService.envoyerEnAttente(idUtilisateur));
        }
        realtimePublisher.utilisateur(saved.getIdUtilisateur(), "NOTIFICATIONS");
        return new NotificationUtilisateurDto(saved);
    }

    @Transactional
    public NotificationUtilisateurDto modifier(NotificationUtilisateurDto dto) {
        NotificationUtilisateur entity = notificationUtilisateurRepository.findById(dto.getIdNotificationUtilisateur())
                .orElseThrow(() -> new EntiteNonConnueException("NotificationUtilisateur introuvable", List.of(dto.getIdNotificationUtilisateur().toString())));
        appliquer(entity, dto);
        NotificationUtilisateur saved = notificationUtilisateurRepository.save(entity);
        realtimePublisher.utilisateur(saved.getIdUtilisateur(), "NOTIFICATIONS");
        return new NotificationUtilisateurDto(saved);
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!notificationUtilisateurRepository.existsById(id)) {
            throw new EntiteNonConnueException("NotificationUtilisateur introuvable", List.of(id.toString()));
        }
        notificationUtilisateurRepository.deleteById(id);
    }

    private void appliquer(NotificationUtilisateur entity, NotificationUtilisateurDto dto) {
        if (dto.getIdNotification() != null) {
            entity.setIdNotification(dto.getIdNotification());
        }
        if (dto.getIdUtilisateur() != null) {
            entity.setIdUtilisateur(dto.getIdUtilisateur());
        }
        if (dto.getEstLue() != null) {
            entity.setEstLue(dto.getEstLue());
        }
        if (dto.getDateLecture() != null) {
            entity.setDateLecture(dto.getDateLecture());
        }
        if (dto.getEstEnvoyee() != null) {
            entity.setEstEnvoyee(dto.getEstEnvoyee());
        }
    }
}
