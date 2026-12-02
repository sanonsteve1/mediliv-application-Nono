package com.onea.abcash.facade;

import com.onea.abcash.domain.ProgrammeFidelite;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.ProgrammeFideliteDto;
import com.onea.abcash.repository.ProgrammeFideliteRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class ProgrammeFideliteFacade {

    private final ProgrammeFideliteRepository programmeFideliteRepository;

    public ProgrammeFideliteFacade(ProgrammeFideliteRepository programmeFideliteRepository) {
        this.programmeFideliteRepository = programmeFideliteRepository;
    }

    @Transactional(readOnly = true)
    public List<ProgrammeFideliteDto> lister() {
        return programmeFideliteRepository.findAll().stream().map(ProgrammeFideliteDto::new).toList();
    }

    @Transactional(readOnly = true)
    public ProgrammeFideliteDto rechercher(UUID id) {
        return programmeFideliteRepository.findById(id)
                .map(ProgrammeFideliteDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("ProgrammeFidelite introuvable", List.of(id.toString())));
    }

    @Transactional
    public ProgrammeFideliteDto enregistrer(ProgrammeFideliteDto dto) {
        ProgrammeFidelite entity = new ProgrammeFidelite();
        appliquer(entity, dto);
        entity.setDateCreation(OffsetDateTime.now());
        entity.setDateModification(OffsetDateTime.now());
        return new ProgrammeFideliteDto(programmeFideliteRepository.save(entity));
    }

    @Transactional
    public ProgrammeFideliteDto modifier(ProgrammeFideliteDto dto) {
        ProgrammeFidelite entity = programmeFideliteRepository.findById(dto.getIdProgrammeFidelite())
                .orElseThrow(() -> new EntiteNonConnueException("ProgrammeFidelite introuvable", List.of(dto.getIdProgrammeFidelite().toString())));
        appliquer(entity, dto);
        return new ProgrammeFideliteDto(programmeFideliteRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!programmeFideliteRepository.existsById(id)) {
            throw new EntiteNonConnueException("ProgrammeFidelite introuvable", List.of(id.toString()));
        }
        programmeFideliteRepository.deleteById(id);
    }

    private void appliquer(ProgrammeFidelite entity, ProgrammeFideliteDto dto) {
        if (dto.getNom() != null) {
            entity.setNom(dto.getNom());
        }
        if (dto.getDescription() != null) {
            entity.setDescription(dto.getDescription());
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
