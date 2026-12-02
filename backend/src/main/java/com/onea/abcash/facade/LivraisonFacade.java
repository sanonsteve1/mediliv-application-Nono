package com.onea.abcash.facade;

import com.onea.abcash.domain.Livraison;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.LivraisonDto;
import com.onea.abcash.repository.LivraisonRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class LivraisonFacade {

    private final LivraisonRepository livraisonRepository;

    public LivraisonFacade(LivraisonRepository livraisonRepository) {
        this.livraisonRepository = livraisonRepository;
    }

    @Transactional(readOnly = true)
    public List<LivraisonDto> lister() {
        return livraisonRepository.findAll().stream().map(LivraisonDto::new).toList();
    }

    @Transactional(readOnly = true)
    public LivraisonDto rechercher(UUID id) {
        return livraisonRepository.findById(id)
                .map(LivraisonDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("Livraison introuvable", List.of(id.toString())));
    }

    @Transactional
    public LivraisonDto enregistrer(LivraisonDto dto) {
        Livraison entity = new Livraison();
        appliquer(entity, dto);
        entity.setDateCreation(OffsetDateTime.now());
        return new LivraisonDto(livraisonRepository.save(entity));
    }

    @Transactional
    public LivraisonDto modifier(LivraisonDto dto) {
        Livraison entity = livraisonRepository.findById(dto.getIdLivraison())
                .orElseThrow(() -> new EntiteNonConnueException("Livraison introuvable", List.of(dto.getIdLivraison().toString())));
        appliquer(entity, dto);
        return new LivraisonDto(livraisonRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!livraisonRepository.existsById(id)) {
            throw new EntiteNonConnueException("Livraison introuvable", List.of(id.toString()));
        }
        livraisonRepository.deleteById(id);
    }

    private void appliquer(Livraison entity, LivraisonDto dto) {
        if (dto.getIdCommande() != null) {
            entity.setIdCommande(dto.getIdCommande());
        }
        if (dto.getNomLivreur() != null) {
            entity.setNomLivreur(dto.getNomLivreur());
        }
        if (dto.getTelephoneLivreur() != null) {
            entity.setTelephoneLivreur(dto.getTelephoneLivreur());
        }
        if (dto.getAdresseLivraison() != null) {
            entity.setAdresseLivraison(dto.getAdresseLivraison());
        }
        if (dto.getCoordonneesDestination() != null) {
            entity.setCoordonneesDestination(dto.getCoordonneesDestination());
        }
        if (dto.getFrais() != null) {
            entity.setFrais(dto.getFrais());
        }
        if (dto.getStatutLivraison() != null) {
            entity.setStatutLivraison(dto.getStatutLivraison());
        }
        if (dto.getDatePriseEnCharge() != null) {
            entity.setDatePriseEnCharge(dto.getDatePriseEnCharge());
        }
        if (dto.getDateLivraison() != null) {
            entity.setDateLivraison(dto.getDateLivraison());
        }
        if (entity.getDateCreation() == null) {
            entity.setDateCreation(OffsetDateTime.now());
        }
    }
}
