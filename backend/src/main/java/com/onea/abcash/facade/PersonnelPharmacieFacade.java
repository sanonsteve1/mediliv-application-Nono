package com.onea.abcash.facade;

import com.onea.abcash.domain.PersonnelPharmacie;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.PersonnelPharmacieDto;
import com.onea.abcash.repository.PersonnelPharmacieRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class PersonnelPharmacieFacade {

    private final PersonnelPharmacieRepository personnelPharmacieRepository;

    public PersonnelPharmacieFacade(PersonnelPharmacieRepository personnelPharmacieRepository) {
        this.personnelPharmacieRepository = personnelPharmacieRepository;
    }

    @Transactional(readOnly = true)
    public List<PersonnelPharmacieDto> lister() {
        return personnelPharmacieRepository.findAll().stream().map(PersonnelPharmacieDto::new).toList();
    }

    @Transactional(readOnly = true)
    public PersonnelPharmacieDto rechercher(UUID id) {
        return personnelPharmacieRepository.findById(id)
                .map(PersonnelPharmacieDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("PersonnelPharmacie introuvable", List.of(id.toString())));
    }

    @Transactional
    public PersonnelPharmacieDto enregistrer(PersonnelPharmacieDto dto) {
        PersonnelPharmacie entity = new PersonnelPharmacie();
        appliquer(entity, dto);
        entity.setDateCreation(OffsetDateTime.now());
        return new PersonnelPharmacieDto(personnelPharmacieRepository.save(entity));
    }

    @Transactional
    public PersonnelPharmacieDto modifier(PersonnelPharmacieDto dto) {
        PersonnelPharmacie entity = personnelPharmacieRepository.findById(dto.getIdPersonnel())
                .orElseThrow(() -> new EntiteNonConnueException("PersonnelPharmacie introuvable", List.of(dto.getIdPersonnel().toString())));
        appliquer(entity, dto);
        return new PersonnelPharmacieDto(personnelPharmacieRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!personnelPharmacieRepository.existsById(id)) {
            throw new EntiteNonConnueException("PersonnelPharmacie introuvable", List.of(id.toString()));
        }
        personnelPharmacieRepository.deleteById(id);
    }

    private void appliquer(PersonnelPharmacie entity, PersonnelPharmacieDto dto) {
        if (dto.getIdUtilisateur() != null) {
            entity.setIdUtilisateur(dto.getIdUtilisateur());
        }
        if (dto.getIdPharmacie() != null) {
            entity.setIdPharmacie(dto.getIdPharmacie());
        }
        if (dto.getIdPointVente() != null) {
            entity.setIdPointVente(dto.getIdPointVente());
        }
        if (dto.getFonction() != null) {
            entity.setFonction(dto.getFonction());
        }
        if (dto.getStatut() != null) {
            entity.setStatut(dto.getStatut());
        }
        if (entity.getDateCreation() == null) {
            entity.setDateCreation(OffsetDateTime.now());
        }
    }
}
