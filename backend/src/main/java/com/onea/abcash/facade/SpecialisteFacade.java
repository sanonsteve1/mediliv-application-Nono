package com.onea.abcash.facade;

import com.onea.abcash.domain.Specialiste;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.SpecialisteDto;
import com.onea.abcash.repository.SpecialisteRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class SpecialisteFacade {

    private final SpecialisteRepository specialisteRepository;

    public SpecialisteFacade(SpecialisteRepository specialisteRepository) {
        this.specialisteRepository = specialisteRepository;
    }

    @Transactional(readOnly = true)
    public List<SpecialisteDto> lister() {
        return specialisteRepository.findAll().stream().map(SpecialisteDto::new).toList();
    }

    @Transactional(readOnly = true)
    public SpecialisteDto rechercher(UUID id) {
        return specialisteRepository.findById(id)
                .map(SpecialisteDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("Specialiste introuvable", List.of(id.toString())));
    }

    @Transactional
    public SpecialisteDto enregistrer(SpecialisteDto dto) {
        Specialiste entity = new Specialiste();
        appliquer(entity, dto);
        entity.setDateCreation(OffsetDateTime.now());
        entity.setDateModification(OffsetDateTime.now());
        return new SpecialisteDto(specialisteRepository.save(entity));
    }

    @Transactional
    public SpecialisteDto modifier(SpecialisteDto dto) {
        Specialiste entity = specialisteRepository.findById(dto.getIdSpecialiste())
                .orElseThrow(() -> new EntiteNonConnueException("Specialiste introuvable", List.of(dto.getIdSpecialiste().toString())));
        appliquer(entity, dto);
        return new SpecialisteDto(specialisteRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!specialisteRepository.existsById(id)) {
            throw new EntiteNonConnueException("Specialiste introuvable", List.of(id.toString()));
        }
        specialisteRepository.deleteById(id);
    }

    private void appliquer(Specialiste entity, SpecialisteDto dto) {
        if (dto.getIdUtilisateur() != null) {
            entity.setIdUtilisateur(dto.getIdUtilisateur());
        }
        if (dto.getNumeroOrdre() != null) {
            entity.setNumeroOrdre(dto.getNumeroOrdre());
        }
        if (dto.getBiographie() != null) {
            entity.setBiographie(dto.getBiographie());
        }
        if (dto.getExperience() != null) {
            entity.setExperience(dto.getExperience());
        }
        if (dto.getTarifConsultation() != null) {
            entity.setTarifConsultation(dto.getTarifConsultation());
        }
        if (dto.getPhoto() != null) {
            entity.setPhoto(dto.getPhoto());
        }
        if (dto.getStatutValidation() != null) {
            entity.setStatutValidation(dto.getStatutValidation());
        }
        if (dto.getEstActif() != null) {
            entity.setEstActif(dto.getEstActif());
        }
        if (entity.getDateCreation() == null) {
            entity.setDateCreation(OffsetDateTime.now());
        }
        entity.setDateModification(OffsetDateTime.now());
    }
}
