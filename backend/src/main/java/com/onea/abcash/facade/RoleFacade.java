package com.onea.abcash.facade;

import com.onea.abcash.domain.Role;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.RoleDto;
import com.onea.abcash.repository.RoleRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.UUID;

@Service
public class RoleFacade {

    private final RoleRepository roleRepository;

    public RoleFacade(RoleRepository roleRepository) {
        this.roleRepository = roleRepository;
    }

    @Transactional(readOnly = true)
    public List<RoleDto> lister() {
        return roleRepository.findAll().stream().map(RoleDto::new).toList();
    }

    @Transactional(readOnly = true)
    public RoleDto rechercher(UUID id) {
        return roleRepository.findById(id)
                .map(RoleDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("Role introuvable", List.of(id.toString())));
    }

    @Transactional
    public RoleDto enregistrer(RoleDto dto) {
        Role entity = new Role();
        appliquer(entity, dto);

        return new RoleDto(roleRepository.save(entity));
    }

    @Transactional
    public RoleDto modifier(RoleDto dto) {
        Role entity = roleRepository.findById(dto.getIdRole())
                .orElseThrow(() -> new EntiteNonConnueException("Role introuvable", List.of(dto.getIdRole().toString())));
        appliquer(entity, dto);
        return new RoleDto(roleRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!roleRepository.existsById(id)) {
            throw new EntiteNonConnueException("Role introuvable", List.of(id.toString()));
        }
        roleRepository.deleteById(id);
    }

    private void appliquer(Role entity, RoleDto dto) {
        if (dto.getNomRole() != null) {
            entity.setNomRole(dto.getNomRole());
        }
        if (dto.getDescription() != null) {
            entity.setDescription(dto.getDescription());
        }
    }
}
