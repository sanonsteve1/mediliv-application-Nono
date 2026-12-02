package com.onea.abcash.facade;

import com.onea.abcash.domain.TentativePaiement;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.TentativePaiementDto;
import com.onea.abcash.repository.TentativePaiementRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class TentativePaiementFacade {

    private final TentativePaiementRepository tentativePaiementRepository;

    public TentativePaiementFacade(TentativePaiementRepository tentativePaiementRepository) {
        this.tentativePaiementRepository = tentativePaiementRepository;
    }

    @Transactional(readOnly = true)
    public List<TentativePaiementDto> lister() {
        return tentativePaiementRepository.findAll().stream().map(TentativePaiementDto::new).toList();
    }

    @Transactional(readOnly = true)
    public TentativePaiementDto rechercher(UUID id) {
        return tentativePaiementRepository.findById(id)
                .map(TentativePaiementDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("TentativePaiement introuvable", List.of(id.toString())));
    }

    @Transactional
    public TentativePaiementDto enregistrer(TentativePaiementDto dto) {
        TentativePaiement entity = new TentativePaiement();
        appliquer(entity, dto);

        return new TentativePaiementDto(tentativePaiementRepository.save(entity));
    }

    @Transactional
    public TentativePaiementDto modifier(TentativePaiementDto dto) {
        TentativePaiement entity = tentativePaiementRepository.findById(dto.getIdTentative())
                .orElseThrow(() -> new EntiteNonConnueException("TentativePaiement introuvable", List.of(dto.getIdTentative().toString())));
        appliquer(entity, dto);
        return new TentativePaiementDto(tentativePaiementRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!tentativePaiementRepository.existsById(id)) {
            throw new EntiteNonConnueException("TentativePaiement introuvable", List.of(id.toString()));
        }
        tentativePaiementRepository.deleteById(id);
    }

    private void appliquer(TentativePaiement entity, TentativePaiementDto dto) {
        if (dto.getIdPaiement() != null) {
            entity.setIdPaiement(dto.getIdPaiement());
        }
        if (dto.getNumeroTentative() != null) {
            entity.setNumeroTentative(dto.getNumeroTentative());
        }
        if (dto.getReponsePrestataire() != null) {
            entity.setReponsePrestataire(dto.getReponsePrestataire());
        }
        if (dto.getStatut() != null) {
            entity.setStatut(dto.getStatut());
        }
        if (dto.getDateTentative() != null) {
            entity.setDateTentative(dto.getDateTentative());
        }
    }
}
