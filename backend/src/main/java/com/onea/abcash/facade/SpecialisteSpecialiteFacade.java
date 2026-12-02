package com.onea.abcash.facade;

import com.onea.abcash.domain.SpecialisteSpecialite;
import com.onea.abcash.domain.SpecialisteSpecialiteId;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.SpecialisteSpecialiteDto;
import com.onea.abcash.repository.SpecialisteSpecialiteRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.UUID;

@Service
public class SpecialisteSpecialiteFacade {

    private final SpecialisteSpecialiteRepository specialisteSpecialiteRepository;

    public SpecialisteSpecialiteFacade(SpecialisteSpecialiteRepository specialisteSpecialiteRepository) {
        this.specialisteSpecialiteRepository = specialisteSpecialiteRepository;
    }

    @Transactional(readOnly = true)
    public List<SpecialisteSpecialiteDto> lister() {
        return specialisteSpecialiteRepository.findAll().stream().map(SpecialisteSpecialiteDto::new).toList();
    }

    @Transactional(readOnly = true)
    public SpecialisteSpecialiteDto rechercher(SpecialisteSpecialiteId id) {
        return specialisteSpecialiteRepository.findById(id)
                .map(SpecialisteSpecialiteDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("SpecialisteSpecialite introuvable", List.of(String.valueOf(id))));
    }

    @Transactional
    public SpecialisteSpecialiteDto enregistrer(SpecialisteSpecialiteDto dto) {
        SpecialisteSpecialite entity = new SpecialisteSpecialite();
        appliquer(entity, dto);

        return new SpecialisteSpecialiteDto(specialisteSpecialiteRepository.save(entity));
    }

    @Transactional
    public SpecialisteSpecialiteDto modifier(SpecialisteSpecialiteDto dto) {
        SpecialisteSpecialiteId id = new SpecialisteSpecialiteId(dto.getIdSpecialiste(), dto.getIdSpecialite());
        SpecialisteSpecialite entity = specialisteSpecialiteRepository.findById(id)
                .orElseThrow(() -> new EntiteNonConnueException("SpecialisteSpecialite introuvable", List.of(String.valueOf(id))));
        appliquer(entity, dto);
        return new SpecialisteSpecialiteDto(specialisteSpecialiteRepository.save(entity));
    }

    @Transactional
    public void supprimer(SpecialisteSpecialiteId id) {
        if (!specialisteSpecialiteRepository.existsById(id)) {
            throw new EntiteNonConnueException("SpecialisteSpecialite introuvable", List.of(String.valueOf(id)));
        }
        specialisteSpecialiteRepository.deleteById(id);
    }

    private void appliquer(SpecialisteSpecialite entity, SpecialisteSpecialiteDto dto) {
        if (dto.getIdSpecialiste() != null) {
            entity.setIdSpecialiste(dto.getIdSpecialiste());
        }
        if (dto.getIdSpecialite() != null) {
            entity.setIdSpecialite(dto.getIdSpecialite());
        }
    }
}
