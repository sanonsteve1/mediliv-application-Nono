package com.onea.abcash.facade;

import com.onea.abcash.domain.CategorieProduit;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.CategorieProduitDto;
import com.onea.abcash.repository.CategorieProduitRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class CategorieProduitFacade {

    private final CategorieProduitRepository categorieProduitRepository;

    public CategorieProduitFacade(CategorieProduitRepository categorieProduitRepository) {
        this.categorieProduitRepository = categorieProduitRepository;
    }

    @Transactional(readOnly = true)
    public List<CategorieProduitDto> lister() {
        return categorieProduitRepository.findAll().stream().map(CategorieProduitDto::new).toList();
    }

    @Transactional(readOnly = true)
    public CategorieProduitDto rechercher(UUID id) {
        return categorieProduitRepository.findById(id)
                .map(CategorieProduitDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("CategorieProduit introuvable", List.of(id.toString())));
    }

    @Transactional
    public CategorieProduitDto enregistrer(CategorieProduitDto dto) {
        CategorieProduit entity = new CategorieProduit();
        appliquer(entity, dto);
        entity.setDateCreation(OffsetDateTime.now());
        return new CategorieProduitDto(categorieProduitRepository.save(entity));
    }

    @Transactional
    public CategorieProduitDto modifier(CategorieProduitDto dto) {
        CategorieProduit entity = categorieProduitRepository.findById(dto.getIdCategorie())
                .orElseThrow(() -> new EntiteNonConnueException("CategorieProduit introuvable", List.of(dto.getIdCategorie().toString())));
        appliquer(entity, dto);
        return new CategorieProduitDto(categorieProduitRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!categorieProduitRepository.existsById(id)) {
            throw new EntiteNonConnueException("CategorieProduit introuvable", List.of(id.toString()));
        }
        categorieProduitRepository.deleteById(id);
    }

    private void appliquer(CategorieProduit entity, CategorieProduitDto dto) {
        if (dto.getIdCategorieParent() != null) {
            entity.setIdCategorieParent(dto.getIdCategorieParent());
        }
        if (dto.getNom() != null) {
            entity.setNom(dto.getNom());
        }
        if (dto.getDescription() != null) {
            entity.setDescription(dto.getDescription());
        }
        if (dto.getImage() != null) {
            entity.setImage(dto.getImage());
        }
        if (dto.getEstActive() != null) {
            entity.setEstActive(dto.getEstActive());
        }
        if (entity.getDateCreation() == null) {
            entity.setDateCreation(OffsetDateTime.now());
        }
    }
}
