package com.onea.abcash.facade;

import com.onea.abcash.domain.Marque;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.MarqueDto;
import com.onea.abcash.repository.MarqueRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class MarqueFacade {

    private final MarqueRepository marqueRepository;

    public MarqueFacade(MarqueRepository marqueRepository) {
        this.marqueRepository = marqueRepository;
    }

    @Transactional(readOnly = true)
    public List<MarqueDto> lister() {
        return marqueRepository.findAll().stream().map(MarqueDto::new).toList();
    }

    @Transactional(readOnly = true)
    public MarqueDto rechercher(UUID id) {
        return marqueRepository.findById(id)
                .map(MarqueDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("Marque introuvable", List.of(id.toString())));
    }

    @Transactional
    public MarqueDto enregistrer(MarqueDto dto) {
        Marque entity = new Marque();
        appliquer(entity, dto);
        entity.setDateCreation(OffsetDateTime.now());
        return new MarqueDto(marqueRepository.save(entity));
    }

    @Transactional
    public MarqueDto modifier(MarqueDto dto) {
        Marque entity = marqueRepository.findById(dto.getIdMarque())
                .orElseThrow(() -> new EntiteNonConnueException("Marque introuvable", List.of(dto.getIdMarque().toString())));
        appliquer(entity, dto);
        return new MarqueDto(marqueRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!marqueRepository.existsById(id)) {
            throw new EntiteNonConnueException("Marque introuvable", List.of(id.toString()));
        }
        marqueRepository.deleteById(id);
    }

    private void appliquer(Marque entity, MarqueDto dto) {
        if (dto.getNom() != null) {
            entity.setNom(dto.getNom());
        }
        if (dto.getDescription() != null) {
            entity.setDescription(dto.getDescription());
        }
        if (dto.getLogo() != null) {
            entity.setLogo(dto.getLogo());
        }
        if (entity.getDateCreation() == null) {
            entity.setDateCreation(OffsetDateTime.now());
        }
    }
}
