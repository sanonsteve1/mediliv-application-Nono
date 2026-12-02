package com.onea.abcash.facade;

import com.onea.abcash.domain.JetonCarteFidelite;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.JetonCarteFideliteDto;
import com.onea.abcash.repository.JetonCarteFideliteRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class JetonCarteFideliteFacade {

    private final JetonCarteFideliteRepository jetonCarteFideliteRepository;

    public JetonCarteFideliteFacade(JetonCarteFideliteRepository jetonCarteFideliteRepository) {
        this.jetonCarteFideliteRepository = jetonCarteFideliteRepository;
    }

    @Transactional(readOnly = true)
    public List<JetonCarteFideliteDto> lister() {
        return jetonCarteFideliteRepository.findAll().stream().map(JetonCarteFideliteDto::new).toList();
    }

    @Transactional(readOnly = true)
    public JetonCarteFideliteDto rechercher(UUID id) {
        return jetonCarteFideliteRepository.findById(id)
                .map(JetonCarteFideliteDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("JetonCarteFidelite introuvable", List.of(id.toString())));
    }

    @Transactional
    public JetonCarteFideliteDto enregistrer(JetonCarteFideliteDto dto) {
        JetonCarteFidelite entity = new JetonCarteFidelite();
        appliquer(entity, dto);

        return new JetonCarteFideliteDto(jetonCarteFideliteRepository.save(entity));
    }

    @Transactional
    public JetonCarteFideliteDto modifier(JetonCarteFideliteDto dto) {
        JetonCarteFidelite entity = jetonCarteFideliteRepository.findById(dto.getIdJetonCarteFidelite())
                .orElseThrow(() -> new EntiteNonConnueException("JetonCarteFidelite introuvable", List.of(dto.getIdJetonCarteFidelite().toString())));
        appliquer(entity, dto);
        return new JetonCarteFideliteDto(jetonCarteFideliteRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!jetonCarteFideliteRepository.existsById(id)) {
            throw new EntiteNonConnueException("JetonCarteFidelite introuvable", List.of(id.toString()));
        }
        jetonCarteFideliteRepository.deleteById(id);
    }

    private void appliquer(JetonCarteFidelite entity, JetonCarteFideliteDto dto) {
        if (dto.getIdCompteFidelite() != null) {
            entity.setIdCompteFidelite(dto.getIdCompteFidelite());
        }
        if (dto.getEmpreinteJeton() != null) {
            entity.setEmpreinteJeton(dto.getEmpreinteJeton());
        }
        if (dto.getDateEmission() != null) {
            entity.setDateEmission(dto.getDateEmission());
        }
        if (dto.getDateExpiration() != null) {
            entity.setDateExpiration(dto.getDateExpiration());
        }
        if (dto.getDateRevocation() != null) {
            entity.setDateRevocation(dto.getDateRevocation());
        }
        if (dto.getStatut() != null) {
            entity.setStatut(dto.getStatut());
        }
    }
}
