package com.onea.abcash.facade;

import com.onea.abcash.domain.TransactionFidelite;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.TransactionFideliteDto;
import com.onea.abcash.repository.TransactionFideliteRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class TransactionFideliteFacade {

    private final TransactionFideliteRepository transactionFideliteRepository;

    public TransactionFideliteFacade(TransactionFideliteRepository transactionFideliteRepository) {
        this.transactionFideliteRepository = transactionFideliteRepository;
    }

    @Transactional(readOnly = true)
    public List<TransactionFideliteDto> lister() {
        return transactionFideliteRepository.findAll().stream().map(TransactionFideliteDto::new).toList();
    }

    @Transactional(readOnly = true)
    public TransactionFideliteDto rechercher(UUID id) {
        return transactionFideliteRepository.findById(id)
                .map(TransactionFideliteDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("TransactionFidelite introuvable", List.of(id.toString())));
    }

    @Transactional
    public TransactionFideliteDto enregistrer(TransactionFideliteDto dto) {

        if (dto.getCleIdempotence() != null) {
            var existing = transactionFideliteRepository.findByCleIdempotence(dto.getCleIdempotence());
            if (existing.isPresent()) {
                return new TransactionFideliteDto(existing.get());
            }
        }
        TransactionFidelite entity = new TransactionFidelite();
        appliquer(entity, dto);
        entity.setDateCreation(OffsetDateTime.now());
        return new TransactionFideliteDto(transactionFideliteRepository.save(entity));
    }

    @Transactional
    public TransactionFideliteDto modifier(TransactionFideliteDto dto) {
        TransactionFidelite entity = transactionFideliteRepository.findById(dto.getIdTransactionFidelite())
                .orElseThrow(() -> new EntiteNonConnueException("TransactionFidelite introuvable", List.of(dto.getIdTransactionFidelite().toString())));
        appliquer(entity, dto);
        return new TransactionFideliteDto(transactionFideliteRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!transactionFideliteRepository.existsById(id)) {
            throw new EntiteNonConnueException("TransactionFidelite introuvable", List.of(id.toString()));
        }
        transactionFideliteRepository.deleteById(id);
    }

    private void appliquer(TransactionFidelite entity, TransactionFideliteDto dto) {
        if (dto.getIdCompteFidelite() != null) {
            entity.setIdCompteFidelite(dto.getIdCompteFidelite());
        }
        if (dto.getTypeTransaction() != null) {
            entity.setTypeTransaction(dto.getTypeTransaction());
        }
        if (dto.getPoints() != null) {
            entity.setPoints(dto.getPoints());
        }
        if (dto.getDescription() != null) {
            entity.setDescription(dto.getDescription());
        }
        if (dto.getReference() != null) {
            entity.setReference(dto.getReference());
        }
        if (dto.getStatut() != null) {
            entity.setStatut(dto.getStatut());
        }
        if (dto.getDateExpiration() != null) {
            entity.setDateExpiration(dto.getDateExpiration());
        }
        if (dto.getCleIdempotence() != null) {
            entity.setCleIdempotence(dto.getCleIdempotence());
        }
        if (entity.getDateCreation() == null) {
            entity.setDateCreation(OffsetDateTime.now());
        }
    }
}
