package com.onea.abcash.facade;

import com.onea.abcash.domain.DisponibiliteSpecialiste;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.DisponibiliteSpecialisteDto;
import com.onea.abcash.repository.DisponibiliteSpecialisteRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.UUID;

@Service
public class DisponibiliteSpecialisteFacade {

    private final DisponibiliteSpecialisteRepository disponibiliteSpecialisteRepository;

    public DisponibiliteSpecialisteFacade(DisponibiliteSpecialisteRepository disponibiliteSpecialisteRepository) {
        this.disponibiliteSpecialisteRepository = disponibiliteSpecialisteRepository;
    }

    @Transactional(readOnly = true)
    public List<DisponibiliteSpecialisteDto> lister() {
        return disponibiliteSpecialisteRepository.findAll().stream().map(DisponibiliteSpecialisteDto::new).toList();
    }

    @Transactional(readOnly = true)
    public DisponibiliteSpecialisteDto rechercher(UUID id) {
        return disponibiliteSpecialisteRepository.findById(id)
                .map(DisponibiliteSpecialisteDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("DisponibiliteSpecialiste introuvable", List.of(id.toString())));
    }

    @Transactional
    public DisponibiliteSpecialisteDto enregistrer(DisponibiliteSpecialisteDto dto) {
        DisponibiliteSpecialiste entity = new DisponibiliteSpecialiste();
        appliquer(entity, dto);

        return new DisponibiliteSpecialisteDto(disponibiliteSpecialisteRepository.save(entity));
    }

    @Transactional
    public DisponibiliteSpecialisteDto modifier(DisponibiliteSpecialisteDto dto) {
        DisponibiliteSpecialiste entity = disponibiliteSpecialisteRepository.findById(dto.getIdDisponibilite())
                .orElseThrow(() -> new EntiteNonConnueException("DisponibiliteSpecialiste introuvable", List.of(dto.getIdDisponibilite().toString())));
        appliquer(entity, dto);
        return new DisponibiliteSpecialisteDto(disponibiliteSpecialisteRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!disponibiliteSpecialisteRepository.existsById(id)) {
            throw new EntiteNonConnueException("DisponibiliteSpecialiste introuvable", List.of(id.toString()));
        }
        disponibiliteSpecialisteRepository.deleteById(id);
    }

    private void appliquer(DisponibiliteSpecialiste entity, DisponibiliteSpecialisteDto dto) {
        if (dto.getIdSpecialiste() != null) {
            entity.setIdSpecialiste(dto.getIdSpecialiste());
        }
        if (dto.getJourSemaine() != null) {
            entity.setJourSemaine(dto.getJourSemaine());
        }
        if (dto.getHeureDebut() != null) {
            entity.setHeureDebut(dto.getHeureDebut());
        }
        if (dto.getHeureFin() != null) {
            entity.setHeureFin(dto.getHeureFin());
        }
        if (dto.getDureeCreneau() != null) {
            entity.setDureeCreneau(dto.getDureeCreneau());
        }
        if (dto.getEstActive() != null) {
            entity.setEstActive(dto.getEstActive());
        }
    }
}
