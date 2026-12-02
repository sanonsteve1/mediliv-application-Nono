package com.onea.abcash.facade;

import com.onea.abcash.domain.AffectationPoints;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.AffectationPointsDto;
import com.onea.abcash.repository.AffectationPointsRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class AffectationPointsFacade {

    private final AffectationPointsRepository affectationPointsRepository;

    public AffectationPointsFacade(AffectationPointsRepository affectationPointsRepository) {
        this.affectationPointsRepository = affectationPointsRepository;
    }

    @Transactional(readOnly = true)
    public List<AffectationPointsDto> lister() {
        return affectationPointsRepository.findAll().stream().map(AffectationPointsDto::new).toList();
    }

    @Transactional(readOnly = true)
    public AffectationPointsDto rechercher(UUID id) {
        return affectationPointsRepository.findById(id)
                .map(AffectationPointsDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("AffectationPoints introuvable", List.of(id.toString())));
    }

    @Transactional
    public AffectationPointsDto enregistrer(AffectationPointsDto dto) {
        AffectationPoints entity = new AffectationPoints();
        appliquer(entity, dto);

        return new AffectationPointsDto(affectationPointsRepository.save(entity));
    }

    @Transactional
    public AffectationPointsDto modifier(AffectationPointsDto dto) {
        AffectationPoints entity = affectationPointsRepository.findById(dto.getIdAffectationPoints())
                .orElseThrow(() -> new EntiteNonConnueException("AffectationPoints introuvable", List.of(dto.getIdAffectationPoints().toString())));
        appliquer(entity, dto);
        return new AffectationPointsDto(affectationPointsRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!affectationPointsRepository.existsById(id)) {
            throw new EntiteNonConnueException("AffectationPoints introuvable", List.of(id.toString()));
        }
        affectationPointsRepository.deleteById(id);
    }

    private void appliquer(AffectationPoints entity, AffectationPointsDto dto) {
        if (dto.getIdLotPoints() != null) {
            entity.setIdLotPoints(dto.getIdLotPoints());
        }
        if (dto.getIdTransactionDebit() != null) {
            entity.setIdTransactionDebit(dto.getIdTransactionDebit());
        }
        if (dto.getPointsAffectes() != null) {
            entity.setPointsAffectes(dto.getPointsAffectes());
        }
        if (dto.getDateAffectation() != null) {
            entity.setDateAffectation(dto.getDateAffectation());
        }
    }
}
