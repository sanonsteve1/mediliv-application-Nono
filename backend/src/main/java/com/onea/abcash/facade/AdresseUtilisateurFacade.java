package com.onea.abcash.facade;

import com.onea.abcash.domain.AdresseUtilisateur;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.AdresseUtilisateurDto;
import com.onea.abcash.repository.AdresseUtilisateurRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class AdresseUtilisateurFacade {

    private final AdresseUtilisateurRepository adresseUtilisateurRepository;

    public AdresseUtilisateurFacade(AdresseUtilisateurRepository adresseUtilisateurRepository) {
        this.adresseUtilisateurRepository = adresseUtilisateurRepository;
    }

    @Transactional(readOnly = true)
    public List<AdresseUtilisateurDto> lister() {
        return adresseUtilisateurRepository.findAll().stream().map(AdresseUtilisateurDto::new).toList();
    }

    @Transactional(readOnly = true)
    public AdresseUtilisateurDto rechercher(UUID id) {
        return adresseUtilisateurRepository.findById(id)
                .map(AdresseUtilisateurDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("AdresseUtilisateur introuvable", List.of(id.toString())));
    }

    @Transactional
    public AdresseUtilisateurDto enregistrer(AdresseUtilisateurDto dto) {
        AdresseUtilisateur entity = new AdresseUtilisateur();
        appliquer(entity, dto);
        entity.setDateCreation(OffsetDateTime.now());
        entity.setDateModification(OffsetDateTime.now());
        return new AdresseUtilisateurDto(adresseUtilisateurRepository.save(entity));
    }

    @Transactional
    public AdresseUtilisateurDto modifier(AdresseUtilisateurDto dto) {
        AdresseUtilisateur entity = adresseUtilisateurRepository.findById(dto.getIdAdresse())
                .orElseThrow(() -> new EntiteNonConnueException("AdresseUtilisateur introuvable", List.of(dto.getIdAdresse().toString())));
        appliquer(entity, dto);
        return new AdresseUtilisateurDto(adresseUtilisateurRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!adresseUtilisateurRepository.existsById(id)) {
            throw new EntiteNonConnueException("AdresseUtilisateur introuvable", List.of(id.toString()));
        }
        adresseUtilisateurRepository.deleteById(id);
    }

    private void appliquer(AdresseUtilisateur entity, AdresseUtilisateurDto dto) {
        if (dto.getIdUtilisateur() != null) {
            entity.setIdUtilisateur(dto.getIdUtilisateur());
        }
        if (dto.getLibelle() != null) {
            entity.setLibelle(dto.getLibelle());
        }
        if (dto.getNomDestinataire() != null) {
            entity.setNomDestinataire(dto.getNomDestinataire());
        }
        if (dto.getTelephone() != null) {
            entity.setTelephone(dto.getTelephone());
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
        if (dto.getRue() != null) {
            entity.setRue(dto.getRue());
        }
        if (dto.getIndication() != null) {
            entity.setIndication(dto.getIndication());
        }
        if (dto.getCoordonnees() != null) {
            entity.setCoordonnees(dto.getCoordonnees());
        }
        if (dto.getEstAdressePrincipale() != null) {
            entity.setEstAdressePrincipale(dto.getEstAdressePrincipale());
        }
        if (entity.getDateCreation() == null) {
            entity.setDateCreation(OffsetDateTime.now());
        }
        entity.setDateModification(OffsetDateTime.now());
    }
}
