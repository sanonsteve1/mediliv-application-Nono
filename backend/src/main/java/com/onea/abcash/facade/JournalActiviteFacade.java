package com.onea.abcash.facade;

import com.onea.abcash.domain.JournalActivite;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.JournalActiviteDto;
import com.onea.abcash.repository.JournalActiviteRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class JournalActiviteFacade {

    private final JournalActiviteRepository journalActiviteRepository;

    public JournalActiviteFacade(JournalActiviteRepository journalActiviteRepository) {
        this.journalActiviteRepository = journalActiviteRepository;
    }

    @Transactional(readOnly = true)
    public List<JournalActiviteDto> lister() {
        return journalActiviteRepository.findAll().stream().map(JournalActiviteDto::new).toList();
    }

    @Transactional(readOnly = true)
    public JournalActiviteDto rechercher(UUID id) {
        return journalActiviteRepository.findById(id)
                .map(JournalActiviteDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("JournalActivite introuvable", List.of(id.toString())));
    }

    @Transactional
    public JournalActiviteDto enregistrer(JournalActiviteDto dto) {
        JournalActivite entity = new JournalActivite();
        appliquer(entity, dto);

        return new JournalActiviteDto(journalActiviteRepository.save(entity));
    }

    @Transactional
    public JournalActiviteDto modifier(JournalActiviteDto dto) {
        JournalActivite entity = journalActiviteRepository.findById(dto.getIdJournal())
                .orElseThrow(() -> new EntiteNonConnueException("JournalActivite introuvable", List.of(dto.getIdJournal().toString())));
        appliquer(entity, dto);
        return new JournalActiviteDto(journalActiviteRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!journalActiviteRepository.existsById(id)) {
            throw new EntiteNonConnueException("JournalActivite introuvable", List.of(id.toString()));
        }
        journalActiviteRepository.deleteById(id);
    }

    private void appliquer(JournalActivite entity, JournalActiviteDto dto) {
        if (dto.getIdUtilisateur() != null) {
            entity.setIdUtilisateur(dto.getIdUtilisateur());
        }
        if (dto.getAction() != null) {
            entity.setAction(dto.getAction());
        }
        if (dto.getEntite() != null) {
            entity.setEntite(dto.getEntite());
        }
        if (dto.getIdentifiantEntite() != null) {
            entity.setIdentifiantEntite(dto.getIdentifiantEntite());
        }
        if (dto.getAnciennesValeurs() != null) {
            entity.setAnciennesValeurs(dto.getAnciennesValeurs());
        }
        if (dto.getNouvellesValeurs() != null) {
            entity.setNouvellesValeurs(dto.getNouvellesValeurs());
        }
        if (dto.getAdresseIp() != null) {
            entity.setAdresseIp(dto.getAdresseIp());
        }
        if (dto.getDateAction() != null) {
            entity.setDateAction(dto.getDateAction());
        }
    }
}
