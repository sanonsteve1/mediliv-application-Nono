package com.onea.abcash.facade;

import com.onea.abcash.domain.ParametreSysteme;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.ParametreSystemeDto;
import com.onea.abcash.repository.ParametreSystemeRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class ParametreSystemeFacade {

    private final ParametreSystemeRepository parametreSystemeRepository;

    public ParametreSystemeFacade(ParametreSystemeRepository parametreSystemeRepository) {
        this.parametreSystemeRepository = parametreSystemeRepository;
    }

    @Transactional(readOnly = true)
    public List<ParametreSystemeDto> lister() {
        return parametreSystemeRepository.findAll().stream().map(ParametreSystemeDto::new).toList();
    }

    @Transactional(readOnly = true)
    public ParametreSystemeDto rechercher(UUID id) {
        return parametreSystemeRepository.findById(id)
                .map(ParametreSystemeDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("ParametreSysteme introuvable", List.of(id.toString())));
    }

    @Transactional
    public ParametreSystemeDto enregistrer(ParametreSystemeDto dto) {
        ParametreSysteme entity = new ParametreSysteme();
        appliquer(entity, dto);
        entity.setDateModification(OffsetDateTime.now());
        return new ParametreSystemeDto(parametreSystemeRepository.save(entity));
    }

    @Transactional
    public ParametreSystemeDto modifier(ParametreSystemeDto dto) {
        ParametreSysteme entity = parametreSystemeRepository.findById(dto.getIdParametre())
                .orElseThrow(() -> new EntiteNonConnueException("ParametreSysteme introuvable", List.of(dto.getIdParametre().toString())));
        appliquer(entity, dto);
        return new ParametreSystemeDto(parametreSystemeRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!parametreSystemeRepository.existsById(id)) {
            throw new EntiteNonConnueException("ParametreSysteme introuvable", List.of(id.toString()));
        }
        parametreSystemeRepository.deleteById(id);
    }

    private void appliquer(ParametreSysteme entity, ParametreSystemeDto dto) {
        if (dto.getCle() != null) {
            entity.setCle(dto.getCle());
        }
        if (dto.getValeur() != null) {
            entity.setValeur(dto.getValeur());
        }
        if (dto.getDescription() != null) {
            entity.setDescription(dto.getDescription());
        }
        entity.setDateModification(OffsetDateTime.now());
    }
}
