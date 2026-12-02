package com.onea.abcash.facade;

import com.onea.abcash.domain.TypeEtablissement;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.TypeEtablissementDto;
import com.onea.abcash.repository.TypeEtablissementRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.UUID;

@Service
public class TypeEtablissementFacade {

    private final TypeEtablissementRepository typeEtablissementRepository;

    public TypeEtablissementFacade(TypeEtablissementRepository typeEtablissementRepository) {
        this.typeEtablissementRepository = typeEtablissementRepository;
    }

    @Transactional(readOnly = true)
    public List<TypeEtablissementDto> lister() {
        return typeEtablissementRepository.findAll().stream().map(TypeEtablissementDto::new).toList();
    }

    @Transactional(readOnly = true)
    public TypeEtablissementDto rechercher(UUID id) {
        return typeEtablissementRepository.findById(id)
                .map(TypeEtablissementDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("TypeEtablissement introuvable", List.of(id.toString())));
    }

    @Transactional
    public TypeEtablissementDto enregistrer(TypeEtablissementDto dto) {
        TypeEtablissement entity = new TypeEtablissement();
        appliquer(entity, dto);

        return new TypeEtablissementDto(typeEtablissementRepository.save(entity));
    }

    @Transactional
    public TypeEtablissementDto modifier(TypeEtablissementDto dto) {
        TypeEtablissement entity = typeEtablissementRepository.findById(dto.getIdType())
                .orElseThrow(() -> new EntiteNonConnueException("TypeEtablissement introuvable", List.of(dto.getIdType().toString())));
        appliquer(entity, dto);
        return new TypeEtablissementDto(typeEtablissementRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!typeEtablissementRepository.existsById(id)) {
            throw new EntiteNonConnueException("TypeEtablissement introuvable", List.of(id.toString()));
        }
        typeEtablissementRepository.deleteById(id);
    }

    private void appliquer(TypeEtablissement entity, TypeEtablissementDto dto) {
        if (dto.getNom() != null) {
            entity.setNom(dto.getNom());
        }
        if (dto.getDescription() != null) {
            entity.setDescription(dto.getDescription());
        }
    }
}
