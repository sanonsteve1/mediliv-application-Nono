package com.onea.abcash.facade;

import com.onea.abcash.domain.Recompense;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.RecompenseDto;
import com.onea.abcash.repository.RecompenseRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class RecompenseFacade {

    private final RecompenseRepository recompenseRepository;

    public RecompenseFacade(RecompenseRepository recompenseRepository) {
        this.recompenseRepository = recompenseRepository;
    }

    @Transactional(readOnly = true)
    public List<RecompenseDto> lister() {
        return recompenseRepository.findAll().stream().map(RecompenseDto::new).toList();
    }

    @Transactional(readOnly = true)
    public RecompenseDto rechercher(UUID id) {
        return recompenseRepository.findById(id)
                .map(RecompenseDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("Recompense introuvable", List.of(id.toString())));
    }

    @Transactional
    public RecompenseDto enregistrer(RecompenseDto dto) {
        Recompense entity = new Recompense();
        appliquer(entity, dto);
        entity.setDateCreation(OffsetDateTime.now());
        return new RecompenseDto(recompenseRepository.save(entity));
    }

    @Transactional
    public RecompenseDto modifier(RecompenseDto dto) {
        Recompense entity = recompenseRepository.findById(dto.getIdRecompense())
                .orElseThrow(() -> new EntiteNonConnueException("Recompense introuvable", List.of(dto.getIdRecompense().toString())));
        appliquer(entity, dto);
        return new RecompenseDto(recompenseRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!recompenseRepository.existsById(id)) {
            throw new EntiteNonConnueException("Recompense introuvable", List.of(id.toString()));
        }
        recompenseRepository.deleteById(id);
    }

    private void appliquer(Recompense entity, RecompenseDto dto) {
        if (dto.getIdProgrammeFidelite() != null) {
            entity.setIdProgrammeFidelite(dto.getIdProgrammeFidelite());
        }
        if (dto.getNom() != null) {
            entity.setNom(dto.getNom());
        }
        if (dto.getDescription() != null) {
            entity.setDescription(dto.getDescription());
        }
        if (dto.getPointsRequis() != null) {
            entity.setPointsRequis(dto.getPointsRequis());
        }
        if (dto.getTypeRecompense() != null) {
            entity.setTypeRecompense(dto.getTypeRecompense());
        }
        if (dto.getValeur() != null) {
            entity.setValeur(dto.getValeur());
        }
        if (dto.getDateDebut() != null) {
            entity.setDateDebut(dto.getDateDebut());
        }
        if (dto.getDateFin() != null) {
            entity.setDateFin(dto.getDateFin());
        }
        if (dto.getEstActive() != null) {
            entity.setEstActive(dto.getEstActive());
        }
        if (dto.getConditionsUtilisation() != null) {
            entity.setConditionsUtilisation(dto.getConditionsUtilisation());
        }
        if (dto.getIdNiveauMinimum() != null) {
            entity.setIdNiveauMinimum(dto.getIdNiveauMinimum());
        }
        if (entity.getDateCreation() == null) {
            entity.setDateCreation(OffsetDateTime.now());
        }
    }
}
