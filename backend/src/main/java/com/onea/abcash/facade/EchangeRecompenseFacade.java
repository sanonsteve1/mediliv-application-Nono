package com.onea.abcash.facade;

import com.onea.abcash.domain.EchangeRecompense;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.EchangeRecompenseDto;
import com.onea.abcash.repository.EchangeRecompenseRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class EchangeRecompenseFacade {

    private final EchangeRecompenseRepository echangeRecompenseRepository;

    public EchangeRecompenseFacade(EchangeRecompenseRepository echangeRecompenseRepository) {
        this.echangeRecompenseRepository = echangeRecompenseRepository;
    }

    @Transactional(readOnly = true)
    public List<EchangeRecompenseDto> lister() {
        return echangeRecompenseRepository.findAll().stream().map(EchangeRecompenseDto::new).toList();
    }

    @Transactional(readOnly = true)
    public EchangeRecompenseDto rechercher(UUID id) {
        return echangeRecompenseRepository.findById(id)
                .map(EchangeRecompenseDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("EchangeRecompense introuvable", List.of(id.toString())));
    }

    @Transactional
    public EchangeRecompenseDto enregistrer(EchangeRecompenseDto dto) {
        EchangeRecompense entity = new EchangeRecompense();
        appliquer(entity, dto);
        entity.setDateCreation(OffsetDateTime.now());
        return new EchangeRecompenseDto(echangeRecompenseRepository.save(entity));
    }

    @Transactional
    public EchangeRecompenseDto modifier(EchangeRecompenseDto dto) {
        EchangeRecompense entity = echangeRecompenseRepository.findById(dto.getIdEchangeRecompense())
                .orElseThrow(() -> new EntiteNonConnueException("EchangeRecompense introuvable", List.of(dto.getIdEchangeRecompense().toString())));
        appliquer(entity, dto);
        return new EchangeRecompenseDto(echangeRecompenseRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!echangeRecompenseRepository.existsById(id)) {
            throw new EntiteNonConnueException("EchangeRecompense introuvable", List.of(id.toString()));
        }
        echangeRecompenseRepository.deleteById(id);
    }

    private void appliquer(EchangeRecompense entity, EchangeRecompenseDto dto) {
        if (dto.getIdCompteFidelite() != null) {
            entity.setIdCompteFidelite(dto.getIdCompteFidelite());
        }
        if (dto.getIdRecompense() != null) {
            entity.setIdRecompense(dto.getIdRecompense());
        }
        if (dto.getIdTransactionFidelite() != null) {
            entity.setIdTransactionFidelite(dto.getIdTransactionFidelite());
        }
        if (dto.getPointsUtilises() != null) {
            entity.setPointsUtilises(dto.getPointsUtilises());
        }
        if (dto.getCodeEchange() != null) {
            entity.setCodeEchange(dto.getCodeEchange());
        }
        if (dto.getStatut() != null) {
            entity.setStatut(dto.getStatut());
        }
        if (entity.getDateCreation() == null) {
            entity.setDateCreation(OffsetDateTime.now());
        }
        if (dto.getDateExpiration() != null) {
            entity.setDateExpiration(dto.getDateExpiration());
        }
        if (dto.getDateUtilisation() != null) {
            entity.setDateUtilisation(dto.getDateUtilisation());
        }
    }
}
