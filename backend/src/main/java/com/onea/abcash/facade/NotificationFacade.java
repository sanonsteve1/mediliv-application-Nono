package com.onea.abcash.facade;

import com.onea.abcash.domain.Notification;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.NotificationDto;
import com.onea.abcash.repository.NotificationRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class NotificationFacade {

    private final NotificationRepository notificationRepository;

    public NotificationFacade(NotificationRepository notificationRepository) {
        this.notificationRepository = notificationRepository;
    }

    @Transactional(readOnly = true)
    public List<NotificationDto> lister() {
        return notificationRepository.findAll().stream().map(NotificationDto::new).toList();
    }

    @Transactional(readOnly = true)
    public NotificationDto rechercher(UUID id) {
        return notificationRepository.findById(id)
                .map(NotificationDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("Notification introuvable", List.of(id.toString())));
    }

    @Transactional
    public NotificationDto enregistrer(NotificationDto dto) {
        Notification entity = new Notification();
        appliquer(entity, dto);
        entity.setDateCreation(OffsetDateTime.now());
        return new NotificationDto(notificationRepository.save(entity));
    }

    @Transactional
    public NotificationDto modifier(NotificationDto dto) {
        Notification entity = notificationRepository.findById(dto.getIdNotification())
                .orElseThrow(() -> new EntiteNonConnueException("Notification introuvable", List.of(dto.getIdNotification().toString())));
        appliquer(entity, dto);
        return new NotificationDto(notificationRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!notificationRepository.existsById(id)) {
            throw new EntiteNonConnueException("Notification introuvable", List.of(id.toString()));
        }
        notificationRepository.deleteById(id);
    }

    private void appliquer(Notification entity, NotificationDto dto) {
        if (dto.getTitre() != null) {
            entity.setTitre(dto.getTitre());
        }
        if (dto.getContenu() != null) {
            entity.setContenu(dto.getContenu());
        }
        if (dto.getTypeNotification() != null) {
            entity.setTypeNotification(dto.getTypeNotification());
        }
        if (dto.getReferenceType() != null) {
            entity.setReferenceType(dto.getReferenceType());
        }
        if (dto.getReferenceId() != null) {
            entity.setReferenceId(dto.getReferenceId());
        }
        if (entity.getDateCreation() == null) {
            entity.setDateCreation(OffsetDateTime.now());
        }
    }
}
