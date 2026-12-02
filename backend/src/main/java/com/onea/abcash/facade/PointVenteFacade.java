package com.onea.abcash.facade;

import com.onea.abcash.domain.PointVente;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.PointVenteDto;
import com.onea.abcash.repository.PointVenteRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class PointVenteFacade {

    private final PointVenteRepository pointVenteRepository;

    public PointVenteFacade(PointVenteRepository pointVenteRepository) {
        this.pointVenteRepository = pointVenteRepository;
    }

    @Transactional(readOnly = true)
    public List<PointVenteDto> lister() {
        return pointVenteRepository.findAll().stream().map(PointVenteDto::new).toList();
    }

    @Transactional(readOnly = true)
    public PointVenteDto rechercher(UUID id) {
        return pointVenteRepository.findById(id)
                .map(PointVenteDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("PointVente introuvable", List.of(id.toString())));
    }

    @Transactional
    public PointVenteDto enregistrer(PointVenteDto dto) {
        PointVente entity = new PointVente();
        appliquer(entity, dto);
        entity.setDateCreation(OffsetDateTime.now());
        return new PointVenteDto(pointVenteRepository.save(entity));
    }

    @Transactional
    public PointVenteDto modifier(PointVenteDto dto) {
        PointVente entity = pointVenteRepository.findById(dto.getIdPointVente())
                .orElseThrow(() -> new EntiteNonConnueException("PointVente introuvable", List.of(dto.getIdPointVente().toString())));
        appliquer(entity, dto);
        return new PointVenteDto(pointVenteRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!pointVenteRepository.existsById(id)) {
            throw new EntiteNonConnueException("PointVente introuvable", List.of(id.toString()));
        }
        pointVenteRepository.deleteById(id);
    }

    private void appliquer(PointVente entity, PointVenteDto dto) {
        if (dto.getIdPharmacie() != null) {
            entity.setIdPharmacie(dto.getIdPharmacie());
        }
        if (dto.getNom() != null) {
            entity.setNom(dto.getNom());
        }
        if (dto.getAdresse() != null) {
            entity.setAdresse(dto.getAdresse());
        }
        if (dto.getCoordonnees() != null) {
            entity.setCoordonnees(dto.getCoordonnees());
        }
        if (dto.getTelephone() != null) {
            entity.setTelephone(dto.getTelephone());
        }
        if (dto.getEstActif() != null) {
            entity.setEstActif(dto.getEstActif());
        }
        if (entity.getDateCreation() == null) {
            entity.setDateCreation(OffsetDateTime.now());
        }
    }
}
