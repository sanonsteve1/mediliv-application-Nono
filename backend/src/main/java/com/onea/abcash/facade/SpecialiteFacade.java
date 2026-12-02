package com.onea.abcash.facade;

import com.onea.abcash.domain.Specialite;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.SpecialiteDto;
import com.onea.abcash.repository.SpecialiteRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.UUID;

@Service
public class SpecialiteFacade {

    private final SpecialiteRepository specialiteRepository;

    public SpecialiteFacade(SpecialiteRepository specialiteRepository) {
        this.specialiteRepository = specialiteRepository;
    }

    @Transactional(readOnly = true)
    public List<SpecialiteDto> lister() {
        return specialiteRepository.findAll().stream().map(SpecialiteDto::new).toList();
    }

    @Transactional(readOnly = true)
    public SpecialiteDto rechercher(UUID id) {
        return specialiteRepository.findById(id)
                .map(SpecialiteDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("Specialite introuvable", List.of(id.toString())));
    }

    @Transactional
    public SpecialiteDto enregistrer(SpecialiteDto dto) {
        Specialite entity = new Specialite();
        appliquer(entity, dto);

        return new SpecialiteDto(specialiteRepository.save(entity));
    }

    @Transactional
    public SpecialiteDto modifier(SpecialiteDto dto) {
        Specialite entity = specialiteRepository.findById(dto.getIdSpecialite())
                .orElseThrow(() -> new EntiteNonConnueException("Specialite introuvable", List.of(dto.getIdSpecialite().toString())));
        appliquer(entity, dto);
        return new SpecialiteDto(specialiteRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!specialiteRepository.existsById(id)) {
            throw new EntiteNonConnueException("Specialite introuvable", List.of(id.toString()));
        }
        specialiteRepository.deleteById(id);
    }

    private void appliquer(Specialite entity, SpecialiteDto dto) {
        if (dto.getNom() != null) {
            entity.setNom(dto.getNom());
        }
        if (dto.getDescription() != null) {
            entity.setDescription(dto.getDescription());
        }
        if (dto.getEstActive() != null) {
            entity.setEstActive(dto.getEstActive());
        }
    }
}
