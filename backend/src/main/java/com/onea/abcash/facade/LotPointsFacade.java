package com.onea.abcash.facade;

import com.onea.abcash.domain.LotPoints;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.LotPointsDto;
import com.onea.abcash.repository.LotPointsRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class LotPointsFacade {

    private final LotPointsRepository lotPointsRepository;

    public LotPointsFacade(LotPointsRepository lotPointsRepository) {
        this.lotPointsRepository = lotPointsRepository;
    }

    @Transactional(readOnly = true)
    public List<LotPointsDto> lister() {
        return lotPointsRepository.findAll().stream().map(LotPointsDto::new).toList();
    }

    @Transactional(readOnly = true)
    public LotPointsDto rechercher(UUID id) {
        return lotPointsRepository.findById(id)
                .map(LotPointsDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("LotPoints introuvable", List.of(id.toString())));
    }

    @Transactional
    public LotPointsDto enregistrer(LotPointsDto dto) {
        LotPoints entity = new LotPoints();
        appliquer(entity, dto);
        entity.setDateCreation(OffsetDateTime.now());
        return new LotPointsDto(lotPointsRepository.save(entity));
    }

    @Transactional
    public LotPointsDto modifier(LotPointsDto dto) {
        LotPoints entity = lotPointsRepository.findById(dto.getIdLotPoints())
                .orElseThrow(() -> new EntiteNonConnueException("LotPoints introuvable", List.of(dto.getIdLotPoints().toString())));
        appliquer(entity, dto);
        return new LotPointsDto(lotPointsRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!lotPointsRepository.existsById(id)) {
            throw new EntiteNonConnueException("LotPoints introuvable", List.of(id.toString()));
        }
        lotPointsRepository.deleteById(id);
    }

    private void appliquer(LotPoints entity, LotPointsDto dto) {
        if (dto.getIdCompteFidelite() != null) {
            entity.setIdCompteFidelite(dto.getIdCompteFidelite());
        }
        if (dto.getIdTransactionOrigine() != null) {
            entity.setIdTransactionOrigine(dto.getIdTransactionOrigine());
        }
        if (dto.getPointsInitiaux() != null) {
            entity.setPointsInitiaux(dto.getPointsInitiaux());
        }
        if (dto.getPointsRestants() != null) {
            entity.setPointsRestants(dto.getPointsRestants());
        }
        if (dto.getDateExpiration() != null) {
            entity.setDateExpiration(dto.getDateExpiration());
        }
        if (dto.getStatut() != null) {
            entity.setStatut(dto.getStatut());
        }
        if (entity.getDateCreation() == null) {
            entity.setDateCreation(OffsetDateTime.now());
        }
    }
}
