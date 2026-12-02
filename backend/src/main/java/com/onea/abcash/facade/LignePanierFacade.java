package com.onea.abcash.facade;

import com.onea.abcash.domain.LignePanier;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.LignePanierDto;
import com.onea.abcash.repository.LignePanierRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.UUID;

@Service
public class LignePanierFacade {

    private final LignePanierRepository lignePanierRepository;

    public LignePanierFacade(LignePanierRepository lignePanierRepository) {
        this.lignePanierRepository = lignePanierRepository;
    }

    @Transactional(readOnly = true)
    public List<LignePanierDto> lister() {
        return lignePanierRepository.findAll().stream().map(LignePanierDto::new).toList();
    }

    @Transactional(readOnly = true)
    public LignePanierDto rechercher(UUID id) {
        return lignePanierRepository.findById(id)
                .map(LignePanierDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("LignePanier introuvable", List.of(id.toString())));
    }

    @Transactional
    public LignePanierDto enregistrer(LignePanierDto dto) {
        LignePanier entity = new LignePanier();
        appliquer(entity, dto);

        return new LignePanierDto(lignePanierRepository.save(entity));
    }

    @Transactional
    public LignePanierDto modifier(LignePanierDto dto) {
        LignePanier entity = lignePanierRepository.findById(dto.getIdLignePanier())
                .orElseThrow(() -> new EntiteNonConnueException("LignePanier introuvable", List.of(dto.getIdLignePanier().toString())));
        appliquer(entity, dto);
        return new LignePanierDto(lignePanierRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!lignePanierRepository.existsById(id)) {
            throw new EntiteNonConnueException("LignePanier introuvable", List.of(id.toString()));
        }
        lignePanierRepository.deleteById(id);
    }

    private void appliquer(LignePanier entity, LignePanierDto dto) {
        if (dto.getIdPanier() != null) {
            entity.setIdPanier(dto.getIdPanier());
        }
        if (dto.getIdProduit() != null) {
            entity.setIdProduit(dto.getIdProduit());
        }
        if (dto.getQuantite() != null) {
            entity.setQuantite(dto.getQuantite());
        }
        if (dto.getPrixUnitaire() != null) {
            entity.setPrixUnitaire(dto.getPrixUnitaire());
        }
    }
}
