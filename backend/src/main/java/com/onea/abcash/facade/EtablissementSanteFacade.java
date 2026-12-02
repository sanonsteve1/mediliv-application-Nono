package com.onea.abcash.facade;

import com.onea.abcash.domain.EtablissementSante;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.EtablissementSanteDto;
import com.onea.abcash.repository.EtablissementSanteRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class EtablissementSanteFacade {

    private final EtablissementSanteRepository etablissementSanteRepository;

    public EtablissementSanteFacade(EtablissementSanteRepository etablissementSanteRepository) {
        this.etablissementSanteRepository = etablissementSanteRepository;
    }

    @Transactional(readOnly = true)
    public List<EtablissementSanteDto> lister() {
        return etablissementSanteRepository.findAll().stream().map(EtablissementSanteDto::new).toList();
    }

    @Transactional(readOnly = true)
    public EtablissementSanteDto rechercher(UUID id) {
        return etablissementSanteRepository.findById(id)
                .map(EtablissementSanteDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("EtablissementSante introuvable", List.of(id.toString())));
    }

    @Transactional
    public EtablissementSanteDto enregistrer(EtablissementSanteDto dto) {
        EtablissementSante entity = new EtablissementSante();
        appliquer(entity, dto);
        entity.setDateCreation(OffsetDateTime.now());
        return new EtablissementSanteDto(etablissementSanteRepository.save(entity));
    }

    @Transactional
    public EtablissementSanteDto modifier(EtablissementSanteDto dto) {
        EtablissementSante entity = etablissementSanteRepository.findById(dto.getIdEtablissement())
                .orElseThrow(() -> new EntiteNonConnueException("EtablissementSante introuvable", List.of(dto.getIdEtablissement().toString())));
        appliquer(entity, dto);
        return new EtablissementSanteDto(etablissementSanteRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!etablissementSanteRepository.existsById(id)) {
            throw new EntiteNonConnueException("EtablissementSante introuvable", List.of(id.toString()));
        }
        etablissementSanteRepository.deleteById(id);
    }

    private void appliquer(EtablissementSante entity, EtablissementSanteDto dto) {
        if (dto.getIdType() != null) {
            entity.setIdType(dto.getIdType());
        }
        if (dto.getNom() != null) {
            entity.setNom(dto.getNom());
        }
        if (dto.getTelephone() != null) {
            entity.setTelephone(dto.getTelephone());
        }
        if (dto.getCourriel() != null) {
            entity.setCourriel(dto.getCourriel());
        }
        if (dto.getAdresse() != null) {
            entity.setAdresse(dto.getAdresse());
        }
        if (dto.getVille() != null) {
            entity.setVille(dto.getVille());
        }
        if (dto.getCommune() != null) {
            entity.setCommune(dto.getCommune());
        }
        if (dto.getCoordonnees() != null && !dto.getCoordonnees().isBlank()) {
            String coords = dto.getCoordonnees().trim();
            // Accepte EWKT (SRID=4326;POINT(...)) ou WKT POINT(...).
            if (coords.toUpperCase().startsWith("SRID=")) {
                entity.setCoordonnees(coords);
            } else if (coords.toUpperCase().startsWith("POINT")) {
                entity.setCoordonnees("SRID=4326;" + coords);
            }
        }
        if (dto.getHoraires() != null) {
            entity.setHoraires(dto.getHoraires());
        }
        if (dto.getServices() != null) {
            entity.setServices(dto.getServices());
        }
        if (dto.getStatutValidation() != null) {
            entity.setStatutValidation(dto.getStatutValidation());
        }
        if (dto.getDateVerification() != null) {
            entity.setDateVerification(dto.getDateVerification());
        }
        if (entity.getDateCreation() == null) {
            entity.setDateCreation(OffsetDateTime.now());
        }
    }
}
