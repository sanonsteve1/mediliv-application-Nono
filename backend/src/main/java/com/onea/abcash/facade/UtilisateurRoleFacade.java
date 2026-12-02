package com.onea.abcash.facade;

import com.onea.abcash.domain.UtilisateurRole;
import com.onea.abcash.domain.UtilisateurRoleId;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.UtilisateurRoleDto;
import com.onea.abcash.repository.UtilisateurRoleRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class UtilisateurRoleFacade {

    private final UtilisateurRoleRepository utilisateurRoleRepository;

    public UtilisateurRoleFacade(UtilisateurRoleRepository utilisateurRoleRepository) {
        this.utilisateurRoleRepository = utilisateurRoleRepository;
    }

    @Transactional(readOnly = true)
    public List<UtilisateurRoleDto> lister() {
        return utilisateurRoleRepository.findAll().stream().map(UtilisateurRoleDto::new).toList();
    }

    @Transactional(readOnly = true)
    public UtilisateurRoleDto rechercher(UtilisateurRoleId id) {
        return utilisateurRoleRepository.findById(id)
                .map(UtilisateurRoleDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("UtilisateurRole introuvable", List.of(String.valueOf(id))));
    }

    @Transactional
    public UtilisateurRoleDto enregistrer(UtilisateurRoleDto dto) {
        UtilisateurRole entity = new UtilisateurRole();
        appliquer(entity, dto);
        if (entity.getDateAttribution() == null) {
            entity.setDateAttribution(OffsetDateTime.now());
        }
        return new UtilisateurRoleDto(utilisateurRoleRepository.save(entity));
    }

    @Transactional
    public UtilisateurRoleDto modifier(UtilisateurRoleDto dto) {
        UtilisateurRoleId id = new UtilisateurRoleId(dto.getIdUtilisateur(), dto.getIdRole());
        UtilisateurRole entity = utilisateurRoleRepository.findById(id)
                .orElseThrow(() -> new EntiteNonConnueException("UtilisateurRole introuvable", List.of(String.valueOf(id))));
        appliquer(entity, dto);
        return new UtilisateurRoleDto(utilisateurRoleRepository.save(entity));
    }

    @Transactional
    public void supprimer(UtilisateurRoleId id) {
        if (!utilisateurRoleRepository.existsById(id)) {
            throw new EntiteNonConnueException("UtilisateurRole introuvable", List.of(String.valueOf(id)));
        }
        utilisateurRoleRepository.deleteById(id);
    }

    private void appliquer(UtilisateurRole entity, UtilisateurRoleDto dto) {
        if (dto.getIdUtilisateur() != null) {
            entity.setIdUtilisateur(dto.getIdUtilisateur());
        }
        if (dto.getIdRole() != null) {
            entity.setIdRole(dto.getIdRole());
        }
        if (dto.getDateAttribution() != null) {
            entity.setDateAttribution(dto.getDateAttribution());
        }
    }
}
