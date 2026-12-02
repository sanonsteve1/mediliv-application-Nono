package com.onea.abcash.facade;

import com.onea.abcash.domain.HistoriqueStatutCommande;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.HistoriqueStatutCommandeDto;
import com.onea.abcash.repository.HistoriqueStatutCommandeRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class HistoriqueStatutCommandeFacade {

    private final HistoriqueStatutCommandeRepository historiqueStatutCommandeRepository;

    public HistoriqueStatutCommandeFacade(HistoriqueStatutCommandeRepository historiqueStatutCommandeRepository) {
        this.historiqueStatutCommandeRepository = historiqueStatutCommandeRepository;
    }

    @Transactional(readOnly = true)
    public List<HistoriqueStatutCommandeDto> lister() {
        return historiqueStatutCommandeRepository.findAll().stream().map(HistoriqueStatutCommandeDto::new).toList();
    }

    @Transactional(readOnly = true)
    public HistoriqueStatutCommandeDto rechercher(UUID id) {
        return historiqueStatutCommandeRepository.findById(id)
                .map(HistoriqueStatutCommandeDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("HistoriqueStatutCommande introuvable", List.of(id.toString())));
    }

    @Transactional
    public HistoriqueStatutCommandeDto enregistrer(HistoriqueStatutCommandeDto dto) {
        HistoriqueStatutCommande entity = new HistoriqueStatutCommande();
        appliquer(entity, dto);

        return new HistoriqueStatutCommandeDto(historiqueStatutCommandeRepository.save(entity));
    }

    @Transactional
    public HistoriqueStatutCommandeDto modifier(HistoriqueStatutCommandeDto dto) {
        HistoriqueStatutCommande entity = historiqueStatutCommandeRepository.findById(dto.getIdHistorique())
                .orElseThrow(() -> new EntiteNonConnueException("HistoriqueStatutCommande introuvable", List.of(dto.getIdHistorique().toString())));
        appliquer(entity, dto);
        return new HistoriqueStatutCommandeDto(historiqueStatutCommandeRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!historiqueStatutCommandeRepository.existsById(id)) {
            throw new EntiteNonConnueException("HistoriqueStatutCommande introuvable", List.of(id.toString()));
        }
        historiqueStatutCommandeRepository.deleteById(id);
    }

    private void appliquer(HistoriqueStatutCommande entity, HistoriqueStatutCommandeDto dto) {
        if (dto.getIdCommande() != null) {
            entity.setIdCommande(dto.getIdCommande());
        }
        if (dto.getAncienStatut() != null) {
            entity.setAncienStatut(dto.getAncienStatut());
        }
        if (dto.getNouveauStatut() != null) {
            entity.setNouveauStatut(dto.getNouveauStatut());
        }
        if (dto.getCommentaire() != null) {
            entity.setCommentaire(dto.getCommentaire());
        }
        if (dto.getIdUtilisateur() != null) {
            entity.setIdUtilisateur(dto.getIdUtilisateur());
        }
        if (dto.getDateChangement() != null) {
            entity.setDateChangement(dto.getDateChangement());
        }
    }
}
