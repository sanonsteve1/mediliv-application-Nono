package com.onea.abcash.facade;

import com.onea.abcash.domain.Panier;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.PanierDto;
import com.onea.abcash.repository.PanierRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class PanierFacade {

    private final PanierRepository panierRepository;

    public PanierFacade(PanierRepository panierRepository) {
        this.panierRepository = panierRepository;
    }

    @Transactional(readOnly = true)
    public List<PanierDto> lister() {
        return panierRepository.findAll().stream().map(PanierDto::new).toList();
    }

    @Transactional(readOnly = true)
    public PanierDto rechercher(UUID id) {
        return panierRepository.findById(id)
                .map(PanierDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("Panier introuvable", List.of(id.toString())));
    }

    @Transactional
    public PanierDto enregistrer(PanierDto dto) {
        Panier entity = new Panier();
        appliquer(entity, dto);
        entity.setDateCreation(OffsetDateTime.now());
        entity.setDateModification(OffsetDateTime.now());
        return new PanierDto(panierRepository.save(entity));
    }

    @Transactional
    public PanierDto modifier(PanierDto dto) {
        Panier entity = panierRepository.findById(dto.getIdPanier())
                .orElseThrow(() -> new EntiteNonConnueException("Panier introuvable", List.of(dto.getIdPanier().toString())));
        appliquer(entity, dto);
        return new PanierDto(panierRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!panierRepository.existsById(id)) {
            throw new EntiteNonConnueException("Panier introuvable", List.of(id.toString()));
        }
        panierRepository.deleteById(id);
    }

    private void appliquer(Panier entity, PanierDto dto) {
        if (dto.getIdUtilisateur() != null) {
            entity.setIdUtilisateur(dto.getIdUtilisateur());
        }
        if (dto.getStatut() != null) {
            entity.setStatut(dto.getStatut());
        }
        if (entity.getDateCreation() == null) {
            entity.setDateCreation(OffsetDateTime.now());
        }
        entity.setDateModification(OffsetDateTime.now());
    }
}
