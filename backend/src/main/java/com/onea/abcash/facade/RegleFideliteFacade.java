package com.onea.abcash.facade;

import com.onea.abcash.domain.RegleFidelite;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.RegleFideliteDto;
import com.onea.abcash.repository.RegleFideliteRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class RegleFideliteFacade {

    private final RegleFideliteRepository regleFideliteRepository;

    public RegleFideliteFacade(RegleFideliteRepository regleFideliteRepository) {
        this.regleFideliteRepository = regleFideliteRepository;
    }

    @Transactional(readOnly = true)
    public List<RegleFideliteDto> lister() {
        return regleFideliteRepository.findAll().stream().map(RegleFideliteDto::new).toList();
    }

    @Transactional(readOnly = true)
    public RegleFideliteDto rechercher(UUID id) {
        return regleFideliteRepository.findById(id)
                .map(RegleFideliteDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("RegleFidelite introuvable", List.of(id.toString())));
    }

    @Transactional
    public RegleFideliteDto enregistrer(RegleFideliteDto dto) {
        RegleFidelite entity = new RegleFidelite();
        appliquer(entity, dto);
        entity.setDateCreation(OffsetDateTime.now());
        return new RegleFideliteDto(regleFideliteRepository.save(entity));
    }

    @Transactional
    public RegleFideliteDto modifier(RegleFideliteDto dto) {
        RegleFidelite entity = regleFideliteRepository.findById(dto.getIdRegleFidelite())
                .orElseThrow(() -> new EntiteNonConnueException("RegleFidelite introuvable", List.of(dto.getIdRegleFidelite().toString())));
        appliquer(entity, dto);
        return new RegleFideliteDto(regleFideliteRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!regleFideliteRepository.existsById(id)) {
            throw new EntiteNonConnueException("RegleFidelite introuvable", List.of(id.toString()));
        }
        regleFideliteRepository.deleteById(id);
    }

    private void appliquer(RegleFidelite entity, RegleFideliteDto dto) {
        if (dto.getIdProgrammeFidelite() != null) {
            entity.setIdProgrammeFidelite(dto.getIdProgrammeFidelite());
        }
        if (dto.getMontantParUnite() != null) {
            entity.setMontantParUnite(dto.getMontantParUnite());
        }
        if (dto.getPointsParUnite() != null) {
            entity.setPointsParUnite(dto.getPointsParUnite());
        }
        if (dto.getSeuilEchangeMinimum() != null) {
            entity.setSeuilEchangeMinimum(dto.getSeuilEchangeMinimum());
        }
        if (dto.getDureeValiditeJours() != null) {
            entity.setDureeValiditeJours(dto.getDureeValiditeJours());
        }
        if (dto.getMontantCommandeMinimum() != null) {
            entity.setMontantCommandeMinimum(dto.getMontantCommandeMinimum());
        }
        if (dto.getEstActive() != null) {
            entity.setEstActive(dto.getEstActive());
        }
        if (dto.getDateDebut() != null) {
            entity.setDateDebut(dto.getDateDebut());
        }
        if (dto.getDateFin() != null) {
            entity.setDateFin(dto.getDateFin());
        }
        if (entity.getDateCreation() == null) {
            entity.setDateCreation(OffsetDateTime.now());
        }
    }
}
