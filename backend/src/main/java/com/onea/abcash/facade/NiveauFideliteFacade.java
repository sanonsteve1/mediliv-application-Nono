package com.onea.abcash.facade;

import com.onea.abcash.domain.NiveauFidelite;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.NiveauFideliteDto;
import com.onea.abcash.repository.NiveauFideliteRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.UUID;

@Service
public class NiveauFideliteFacade {

    private final NiveauFideliteRepository niveauFideliteRepository;

    public NiveauFideliteFacade(NiveauFideliteRepository niveauFideliteRepository) {
        this.niveauFideliteRepository = niveauFideliteRepository;
    }

    @Transactional(readOnly = true)
    public List<NiveauFideliteDto> lister() {
        return niveauFideliteRepository.findAll().stream().map(NiveauFideliteDto::new).toList();
    }

    @Transactional(readOnly = true)
    public NiveauFideliteDto rechercher(UUID id) {
        return niveauFideliteRepository.findById(id)
                .map(NiveauFideliteDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("NiveauFidelite introuvable", List.of(id.toString())));
    }

    @Transactional
    public NiveauFideliteDto enregistrer(NiveauFideliteDto dto) {
        NiveauFidelite entity = new NiveauFidelite();
        appliquer(entity, dto);

        return new NiveauFideliteDto(niveauFideliteRepository.save(entity));
    }

    @Transactional
    public NiveauFideliteDto modifier(NiveauFideliteDto dto) {
        NiveauFidelite entity = niveauFideliteRepository.findById(dto.getIdNiveauFidelite())
                .orElseThrow(() -> new EntiteNonConnueException("NiveauFidelite introuvable", List.of(dto.getIdNiveauFidelite().toString())));
        appliquer(entity, dto);
        return new NiveauFideliteDto(niveauFideliteRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!niveauFideliteRepository.existsById(id)) {
            throw new EntiteNonConnueException("NiveauFidelite introuvable", List.of(id.toString()));
        }
        niveauFideliteRepository.deleteById(id);
    }

    private void appliquer(NiveauFidelite entity, NiveauFideliteDto dto) {
        if (dto.getIdProgrammeFidelite() != null) {
            entity.setIdProgrammeFidelite(dto.getIdProgrammeFidelite());
        }
        if (dto.getNom() != null) {
            entity.setNom(dto.getNom());
        }
        if (dto.getSeuilMinimum() != null) {
            entity.setSeuilMinimum(dto.getSeuilMinimum());
        }
        if (dto.getAvantages() != null) {
            entity.setAvantages(dto.getAvantages());
        }
        if (dto.getTauxBonus() != null) {
            entity.setTauxBonus(dto.getTauxBonus());
        }
        if (dto.getOrdreAffichage() != null) {
            entity.setOrdreAffichage(dto.getOrdreAffichage());
        }
        if (dto.getEstActif() != null) {
            entity.setEstActif(dto.getEstActif());
        }
    }
}
