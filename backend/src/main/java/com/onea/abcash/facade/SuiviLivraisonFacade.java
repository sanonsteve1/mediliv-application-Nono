package com.onea.abcash.facade;

import com.onea.abcash.domain.SuiviLivraison;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.SuiviLivraisonDto;
import com.onea.abcash.repository.SuiviLivraisonRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class SuiviLivraisonFacade {

    private final SuiviLivraisonRepository suiviLivraisonRepository;

    public SuiviLivraisonFacade(SuiviLivraisonRepository suiviLivraisonRepository) {
        this.suiviLivraisonRepository = suiviLivraisonRepository;
    }

    @Transactional(readOnly = true)
    public List<SuiviLivraisonDto> lister() {
        return suiviLivraisonRepository.findAll().stream().map(SuiviLivraisonDto::new).toList();
    }

    @Transactional(readOnly = true)
    public SuiviLivraisonDto rechercher(UUID id) {
        return suiviLivraisonRepository.findById(id)
                .map(SuiviLivraisonDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("SuiviLivraison introuvable", List.of(id.toString())));
    }

    @Transactional
    public SuiviLivraisonDto enregistrer(SuiviLivraisonDto dto) {
        SuiviLivraison entity = new SuiviLivraison();
        appliquer(entity, dto);

        return new SuiviLivraisonDto(suiviLivraisonRepository.save(entity));
    }

    @Transactional
    public SuiviLivraisonDto modifier(SuiviLivraisonDto dto) {
        SuiviLivraison entity = suiviLivraisonRepository.findById(dto.getIdSuivi())
                .orElseThrow(() -> new EntiteNonConnueException("SuiviLivraison introuvable", List.of(dto.getIdSuivi().toString())));
        appliquer(entity, dto);
        return new SuiviLivraisonDto(suiviLivraisonRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!suiviLivraisonRepository.existsById(id)) {
            throw new EntiteNonConnueException("SuiviLivraison introuvable", List.of(id.toString()));
        }
        suiviLivraisonRepository.deleteById(id);
    }

    private void appliquer(SuiviLivraison entity, SuiviLivraisonDto dto) {
        if (dto.getIdLivraison() != null) {
            entity.setIdLivraison(dto.getIdLivraison());
        }
        if (dto.getStatut() != null) {
            entity.setStatut(dto.getStatut());
        }
        if (dto.getCoordonnees() != null) {
            entity.setCoordonnees(dto.getCoordonnees());
        }
        if (dto.getCommentaire() != null) {
            entity.setCommentaire(dto.getCommentaire());
        }
        if (dto.getDateSuivi() != null) {
            entity.setDateSuivi(dto.getDateSuivi());
        }
    }
}
