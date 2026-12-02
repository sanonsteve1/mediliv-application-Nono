package com.onea.abcash.facade;

import com.onea.abcash.domain.CompteFidelite;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.CompteFideliteDto;
import com.onea.abcash.repository.CompteFideliteRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class CompteFideliteFacade {

    private final CompteFideliteRepository compteFideliteRepository;

    public CompteFideliteFacade(CompteFideliteRepository compteFideliteRepository) {
        this.compteFideliteRepository = compteFideliteRepository;
    }

    @Transactional(readOnly = true)
    public List<CompteFideliteDto> lister() {
        return compteFideliteRepository.findAll().stream().map(CompteFideliteDto::new).toList();
    }

    @Transactional(readOnly = true)
    public CompteFideliteDto rechercher(UUID id) {
        return compteFideliteRepository.findById(id)
                .map(CompteFideliteDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("CompteFidelite introuvable", List.of(id.toString())));
    }

    @Transactional
    public CompteFideliteDto enregistrer(CompteFideliteDto dto) {
        CompteFidelite entity = new CompteFidelite();
        appliquer(entity, dto);
        entity.setDateCreation(OffsetDateTime.now());
        entity.setDateModification(OffsetDateTime.now());
        return new CompteFideliteDto(compteFideliteRepository.save(entity));
    }

    @Transactional
    public CompteFideliteDto modifier(CompteFideliteDto dto) {
        CompteFidelite entity = compteFideliteRepository.findById(dto.getIdCompteFidelite())
                .orElseThrow(() -> new EntiteNonConnueException("CompteFidelite introuvable", List.of(dto.getIdCompteFidelite().toString())));
        appliquer(entity, dto);
        return new CompteFideliteDto(compteFideliteRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!compteFideliteRepository.existsById(id)) {
            throw new EntiteNonConnueException("CompteFidelite introuvable", List.of(id.toString()));
        }
        compteFideliteRepository.deleteById(id);
    }

    private void appliquer(CompteFidelite entity, CompteFideliteDto dto) {
        if (dto.getIdUtilisateur() != null) {
            entity.setIdUtilisateur(dto.getIdUtilisateur());
        }
        if (dto.getIdProgrammeFidelite() != null) {
            entity.setIdProgrammeFidelite(dto.getIdProgrammeFidelite());
        }
        if (dto.getIdNiveauFidelite() != null) {
            entity.setIdNiveauFidelite(dto.getIdNiveauFidelite());
        }
        if (dto.getNumeroMembre() != null) {
            entity.setNumeroMembre(dto.getNumeroMembre());
        }
        if (dto.getSoldePoints() != null) {
            entity.setSoldePoints(dto.getSoldePoints());
        }
        if (dto.getPointsEnAttente() != null) {
            entity.setPointsEnAttente(dto.getPointsEnAttente());
        }
        if (dto.getTotalPointsGagnes() != null) {
            entity.setTotalPointsGagnes(dto.getTotalPointsGagnes());
        }
        if (dto.getTotalPointsUtilises() != null) {
            entity.setTotalPointsUtilises(dto.getTotalPointsUtilises());
        }
        if (entity.getDateCreation() == null) {
            entity.setDateCreation(OffsetDateTime.now());
        }
        entity.setDateModification(OffsetDateTime.now());
    }
}
