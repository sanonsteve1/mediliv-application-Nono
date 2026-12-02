package com.onea.abcash.facade;

import com.onea.abcash.domain.Produit;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.ProduitDto;
import com.onea.abcash.repository.ProduitRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class ProduitFacade {

    private final ProduitRepository produitRepository;

    public ProduitFacade(ProduitRepository produitRepository) {
        this.produitRepository = produitRepository;
    }

    @Transactional(readOnly = true)
    public List<ProduitDto> lister() {
        return produitRepository.findAll().stream().map(ProduitDto::new).toList();
    }

    @Transactional(readOnly = true)
    public ProduitDto rechercher(UUID id) {
        return produitRepository.findById(id)
                .map(ProduitDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("Produit introuvable", List.of(id.toString())));
    }

    @Transactional
    public ProduitDto enregistrer(ProduitDto dto) {
        Produit entity = new Produit();
        appliquer(entity, dto);
        entity.setDateCreation(OffsetDateTime.now());
        entity.setDateModification(OffsetDateTime.now());
        return new ProduitDto(produitRepository.save(entity));
    }

    @Transactional
    public ProduitDto modifier(ProduitDto dto) {
        Produit entity = produitRepository.findById(dto.getIdProduit())
                .orElseThrow(() -> new EntiteNonConnueException("Produit introuvable", List.of(dto.getIdProduit().toString())));
        appliquer(entity, dto);
        return new ProduitDto(produitRepository.save(entity));
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!produitRepository.existsById(id)) {
            throw new EntiteNonConnueException("Produit introuvable", List.of(id.toString()));
        }
        produitRepository.deleteById(id);
    }

    private void appliquer(Produit entity, ProduitDto dto) {
        if (dto.getIdCategorie() != null) {
            entity.setIdCategorie(dto.getIdCategorie());
        }
        if (dto.getIdMarque() != null) {
            entity.setIdMarque(dto.getIdMarque());
        }
        if (dto.getReference() != null) {
            entity.setReference(dto.getReference());
        }
        if (dto.getCodeBarres() != null) {
            entity.setCodeBarres(dto.getCodeBarres());
        }
        if (dto.getNom() != null) {
            entity.setNom(dto.getNom());
        }
        if (dto.getDescription() != null) {
            entity.setDescription(dto.getDescription());
        }
        if (dto.getComposition() != null) {
            entity.setComposition(dto.getComposition());
        }
        if (dto.getConseilsUtilisation() != null) {
            entity.setConseilsUtilisation(dto.getConseilsUtilisation());
        }
        if (dto.getPrixVente() != null) {
            entity.setPrixVente(dto.getPrixVente());
        }
        if (dto.getUnite() != null) {
            entity.setUnite(dto.getUnite());
        }
        if (dto.getImagePrincipale() != null) {
            entity.setImagePrincipale(dto.getImagePrincipale());
        }
        if (dto.getEstActif() != null) {
            entity.setEstActif(dto.getEstActif());
        }
        if (entity.getDateCreation() == null) {
            entity.setDateCreation(OffsetDateTime.now());
        }
        entity.setDateModification(OffsetDateTime.now());
    }
}
