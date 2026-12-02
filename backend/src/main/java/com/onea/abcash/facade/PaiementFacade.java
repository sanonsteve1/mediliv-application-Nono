package com.onea.abcash.facade;

import com.onea.abcash.domain.Paiement;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.PaiementDto;
import com.onea.abcash.repository.PaiementRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class PaiementFacade {

    private final PaiementRepository paiementRepository;

    public PaiementFacade(PaiementRepository paiementRepository) {
        this.paiementRepository = paiementRepository;
    }

    @Transactional(readOnly = true)
    public List<PaiementDto> lister() {
        return paiementRepository.findAll().stream().map(PaiementDto::new).toList();
    }

    @Transactional(readOnly = true)
    public PaiementDto rechercher(UUID id) {
        return paiementRepository.findById(id)
                .map(PaiementDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("Paiement introuvable", List.of(id.toString())));
    }

    @Transactional
    public PaiementDto enregistrer(PaiementDto dto) {
        Paiement entity = new Paiement();
        appliquer(entity, dto);
        entity.setDateCreation(OffsetDateTime.now());
        return new PaiementDto(paiementRepository.save(entity));
    }

    @Transactional
    public PaiementDto modifier(PaiementDto dto) {
        Paiement entity = paiementRepository.findById(dto.getIdPaiement())
                .orElseThrow(() -> new EntiteNonConnueException("Paiement introuvable", List.of(dto.getIdPaiement().toString())));
        appliquer(entity, dto);
        return new PaiementDto(paiementRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!paiementRepository.existsById(id)) {
            throw new EntiteNonConnueException("Paiement introuvable", List.of(id.toString()));
        }
        paiementRepository.deleteById(id);
    }

    private void appliquer(Paiement entity, PaiementDto dto) {
        if (dto.getIdCommande() != null) {
            entity.setIdCommande(dto.getIdCommande());
        }
        if (dto.getReferencePaiement() != null) {
            entity.setReferencePaiement(dto.getReferencePaiement());
        }
        if (dto.getModePaiement() != null) {
            entity.setModePaiement(dto.getModePaiement());
        }
        if (dto.getMontant() != null) {
            entity.setMontant(dto.getMontant());
        }
        if (dto.getStatut() != null) {
            entity.setStatut(dto.getStatut());
        }
        if (dto.getDatePaiement() != null) {
            entity.setDatePaiement(dto.getDatePaiement());
        }
        if (dto.getReferenceExterne() != null) {
            entity.setReferenceExterne(dto.getReferenceExterne());
        }
        if (entity.getDateCreation() == null) {
            entity.setDateCreation(OffsetDateTime.now());
        }
    }
}
