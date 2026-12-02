package com.onea.abcash.facade;

import com.onea.abcash.domain.AppareilUtilisateur;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.AppareilUtilisateurDto;
import com.onea.abcash.repository.AppareilUtilisateurRepository;
import com.onea.abcash.service.FcmPushService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class AppareilUtilisateurFacade {

    private final AppareilUtilisateurRepository appareilUtilisateurRepository;
    private final FcmPushService fcmPushService;

    public AppareilUtilisateurFacade(
            AppareilUtilisateurRepository appareilUtilisateurRepository,
            FcmPushService fcmPushService) {
        this.appareilUtilisateurRepository = appareilUtilisateurRepository;
        this.fcmPushService = fcmPushService;
    }

    @Transactional(readOnly = true)
    public List<AppareilUtilisateurDto> lister() {
        return appareilUtilisateurRepository.findAll().stream().map(AppareilUtilisateurDto::new).toList();
    }

    @Transactional(readOnly = true)
    public AppareilUtilisateurDto rechercher(UUID id) {
        return appareilUtilisateurRepository.findById(id)
                .map(AppareilUtilisateurDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("AppareilUtilisateur introuvable", List.of(id.toString())));
    }

    @Transactional
    public AppareilUtilisateurDto enregistrer(AppareilUtilisateurDto dto) {
        AppareilUtilisateur entity = dto.getJetonNotification() == null
                ? new AppareilUtilisateur()
                : appareilUtilisateurRepository.findByJetonNotification(dto.getJetonNotification())
                        .orElseGet(AppareilUtilisateur::new);
        appliquer(entity, dto);
        if (entity.getEstActif() == null) {
            entity.setEstActif(true);
        }
        if (entity.getDateEnregistrement() == null) {
            entity.setDateEnregistrement(OffsetDateTime.now());
        }
        AppareilUtilisateur saved = appareilUtilisateurRepository.save(entity);
        UUID idUtilisateur = saved.getIdUtilisateur();
        fcmPushService.planifier(() -> fcmPushService.envoyerEnAttente(idUtilisateur));
        return new AppareilUtilisateurDto(saved);
    }

    @Transactional
    public AppareilUtilisateurDto modifier(AppareilUtilisateurDto dto) {
        AppareilUtilisateur entity = appareilUtilisateurRepository.findById(dto.getIdAppareil())
                .orElseThrow(() -> new EntiteNonConnueException("AppareilUtilisateur introuvable", List.of(dto.getIdAppareil().toString())));
        appliquer(entity, dto);
        return new AppareilUtilisateurDto(appareilUtilisateurRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!appareilUtilisateurRepository.existsById(id)) {
            throw new EntiteNonConnueException("AppareilUtilisateur introuvable", List.of(id.toString()));
        }
        appareilUtilisateurRepository.deleteById(id);
    }

    private void appliquer(AppareilUtilisateur entity, AppareilUtilisateurDto dto) {
        if (dto.getIdUtilisateur() != null) {
            entity.setIdUtilisateur(dto.getIdUtilisateur());
        }
        if (dto.getJetonNotification() != null) {
            entity.setJetonNotification(dto.getJetonNotification());
        }
        if (dto.getTypeAppareil() != null) {
            entity.setTypeAppareil(dto.getTypeAppareil());
        }
        if (dto.getEstActif() != null) {
            entity.setEstActif(dto.getEstActif());
        }
        if (dto.getDateEnregistrement() != null) {
            entity.setDateEnregistrement(dto.getDateEnregistrement());
        }
    }
}
