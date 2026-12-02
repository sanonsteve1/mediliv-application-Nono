package com.onea.abcash.facade;

import com.onea.abcash.domain.Pharmacie;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.PharmacieDto;
import com.onea.abcash.repository.PharmacieRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class PharmacieFacade {

    private final PharmacieRepository pharmacieRepository;

    public PharmacieFacade(PharmacieRepository pharmacieRepository) {
        this.pharmacieRepository = pharmacieRepository;
    }

    @Transactional(readOnly = true)
    public List<PharmacieDto> lister() {
        return pharmacieRepository.findAll().stream().map(PharmacieDto::new).toList();
    }

    @Transactional(readOnly = true)
    public PharmacieDto rechercher(UUID id) {
        return pharmacieRepository.findById(id)
                .map(PharmacieDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("Pharmacie introuvable", List.of(id.toString())));
    }

    @Transactional
    public PharmacieDto enregistrer(PharmacieDto dto) {
        Pharmacie entity = new Pharmacie();
        appliquer(entity, dto);
        entity.setDateCreation(OffsetDateTime.now());
        return new PharmacieDto(pharmacieRepository.save(entity));
    }

    @Transactional
    public PharmacieDto modifier(PharmacieDto dto) {
        Pharmacie entity = pharmacieRepository.findById(dto.getIdPharmacie())
                .orElseThrow(() -> new EntiteNonConnueException("Pharmacie introuvable", List.of(dto.getIdPharmacie().toString())));
        appliquer(entity, dto);
        return new PharmacieDto(pharmacieRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!pharmacieRepository.existsById(id)) {
            throw new EntiteNonConnueException("Pharmacie introuvable", List.of(id.toString()));
        }
        pharmacieRepository.deleteById(id);
    }

    private void appliquer(Pharmacie entity, PharmacieDto dto) {
        if (dto.getNomPharmacie() != null) {
            entity.setNomPharmacie(dto.getNomPharmacie());
        }
        if (dto.getNumeroAgrement() != null) {
            entity.setNumeroAgrement(dto.getNumeroAgrement());
        }
        if (dto.getTelephone() != null) {
            entity.setTelephone(dto.getTelephone());
        }
        if (dto.getCourriel() != null) {
            entity.setCourriel(dto.getCourriel());
        }
        if (dto.getPays() != null) {
            entity.setPays(dto.getPays());
        }
        if (dto.getVille() != null) {
            entity.setVille(dto.getVille());
        }
        if (dto.getCommune() != null) {
            entity.setCommune(dto.getCommune());
        }
        if (dto.getQuartier() != null) {
            entity.setQuartier(dto.getQuartier());
        }
        if (dto.getAdresse() != null) {
            entity.setAdresse(dto.getAdresse());
        }
        if (dto.getCoordonnees() != null) {
            entity.setCoordonnees(dto.getCoordonnees());
        }
        if (dto.getHoraires() != null) {
            entity.setHoraires(dto.getHoraires());
        }
        if (dto.getStatut() != null) {
            entity.setStatut(dto.getStatut());
        }
        if (entity.getDateCreation() == null) {
            entity.setDateCreation(OffsetDateTime.now());
        }
    }
}
