package com.onea.abcash.facade;

import com.onea.abcash.domain.PharmacieGarde;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.PharmacieGardeDto;
import com.onea.abcash.repository.PharmacieGardeRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class PharmacieGardeFacade {

    private final PharmacieGardeRepository pharmacieGardeRepository;

    public PharmacieGardeFacade(PharmacieGardeRepository pharmacieGardeRepository) {
        this.pharmacieGardeRepository = pharmacieGardeRepository;
    }

    @Transactional(readOnly = true)
    public List<PharmacieGardeDto> lister() {
        return pharmacieGardeRepository.findAll().stream().map(PharmacieGardeDto::new).toList();
    }

    @Transactional(readOnly = true)
    public PharmacieGardeDto rechercher(UUID id) {
        return pharmacieGardeRepository.findById(id)
                .map(PharmacieGardeDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("PharmacieGarde introuvable", List.of(id.toString())));
    }

    @Transactional
    public PharmacieGardeDto enregistrer(PharmacieGardeDto dto) {
        PharmacieGarde entity = new PharmacieGarde();
        appliquer(entity, dto);
        entity.setDateCreation(OffsetDateTime.now());
        return new PharmacieGardeDto(pharmacieGardeRepository.save(entity));
    }

    @Transactional
    public PharmacieGardeDto modifier(PharmacieGardeDto dto) {
        PharmacieGarde entity = pharmacieGardeRepository.findById(dto.getIdGarde())
                .orElseThrow(() -> new EntiteNonConnueException("PharmacieGarde introuvable", List.of(dto.getIdGarde().toString())));
        appliquer(entity, dto);
        return new PharmacieGardeDto(pharmacieGardeRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!pharmacieGardeRepository.existsById(id)) {
            throw new EntiteNonConnueException("PharmacieGarde introuvable", List.of(id.toString()));
        }
        pharmacieGardeRepository.deleteById(id);
    }

    private void appliquer(PharmacieGarde entity, PharmacieGardeDto dto) {
        if (dto.getIdPharmacie() != null) {
            entity.setIdPharmacie(dto.getIdPharmacie());
        }
        if (dto.getDateDebut() != null) {
            entity.setDateDebut(dto.getDateDebut());
        }
        if (dto.getDateFin() != null) {
            entity.setDateFin(dto.getDateFin());
        }
        if (dto.getSourceInformation() != null) {
            entity.setSourceInformation(dto.getSourceInformation());
        }
        if (dto.getDateVerification() != null) {
            entity.setDateVerification(dto.getDateVerification());
        }
        if (dto.getStatutValidation() != null) {
            entity.setStatutValidation(dto.getStatutValidation());
        }
        if (dto.getCommentaire() != null) {
            entity.setCommentaire(dto.getCommentaire());
        }
        if (entity.getDateCreation() == null) {
            entity.setDateCreation(OffsetDateTime.now());
        }
    }
}
