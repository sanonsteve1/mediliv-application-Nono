package com.onea.abcash.facade;

import com.onea.abcash.domain.ImageProduit;
import com.onea.abcash.domain.Produit;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.ImageProduitDto;
import com.onea.abcash.repository.ImageProduitRepository;
import com.onea.abcash.repository.ProduitRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class ImageProduitFacade {

    private final ImageProduitRepository imageProduitRepository;
    private final ProduitRepository produitRepository;

    public ImageProduitFacade(ImageProduitRepository imageProduitRepository, ProduitRepository produitRepository) {
        this.imageProduitRepository = imageProduitRepository;
        this.produitRepository = produitRepository;
    }

    @Transactional(readOnly = true)
    public List<ImageProduitDto> lister() {
        return imageProduitRepository.findAll().stream().map(ImageProduitDto::new).toList();
    }

    @Transactional(readOnly = true)
    public ImageProduitDto rechercher(UUID id) {
        return imageProduitRepository.findById(id)
                .map(ImageProduitDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("ImageProduit introuvable", List.of(id.toString())));
    }

    @Transactional
    public ImageProduitDto enregistrer(ImageProduitDto dto) {
        ImageProduit entity = new ImageProduit();
        appliquer(entity, dto);
        ImageProduit sauvee = imageProduitRepository.save(entity);
        synchroniserImagePrincipale(sauvee);
        return new ImageProduitDto(sauvee);
    }

    @Transactional
    public ImageProduitDto modifier(ImageProduitDto dto) {
        ImageProduit entity = imageProduitRepository.findById(dto.getIdImage())
                .orElseThrow(() -> new EntiteNonConnueException("ImageProduit introuvable", List.of(dto.getIdImage().toString())));
        UUID ancienProduit = entity.getIdProduit();
        appliquer(entity, dto);
        ImageProduit sauvee = imageProduitRepository.save(entity);
        if (ancienProduit != null && !ancienProduit.equals(sauvee.getIdProduit())) {
            recalculerImagePrincipale(ancienProduit);
        }
        synchroniserImagePrincipale(sauvee);
        return new ImageProduitDto(sauvee);
    }

    @Transactional
    public void supprimer(UUID id) {
        ImageProduit entity = imageProduitRepository.findById(id)
                .orElseThrow(() -> new EntiteNonConnueException("ImageProduit introuvable", List.of(id.toString())));
        UUID idProduit = entity.getIdProduit();
        imageProduitRepository.delete(entity);
        if (idProduit != null) {
            recalculerImagePrincipale(idProduit);
        }
    }

    private void appliquer(ImageProduit entity, ImageProduitDto dto) {
        if (dto.getIdProduit() != null) {
            entity.setIdProduit(dto.getIdProduit());
        }
        if (dto.getUrlImage() != null) {
            entity.setUrlImage(dto.getUrlImage());
        }
        if (dto.getOrdreAffichage() != null) {
            entity.setOrdreAffichage(dto.getOrdreAffichage());
        }
        if (dto.getEstPrincipale() != null) {
            entity.setEstPrincipale(dto.getEstPrincipale());
        }
        if (entity.getOrdreAffichage() == null) {
            entity.setOrdreAffichage(0);
        }
        if (entity.getEstPrincipale() == null) {
            entity.setEstPrincipale(false);
        }
    }

    private void synchroniserImagePrincipale(ImageProduit image) {
        if (image.getIdProduit() == null || image.getUrlImage() == null || image.getUrlImage().isBlank()) {
            return;
        }

        Produit produit = chargerProduit(image.getIdProduit());
        boolean produitSansImage = produit.getImagePrincipale() == null || produit.getImagePrincipale().isBlank();
        boolean doitDevenirPrincipale = Boolean.TRUE.equals(image.getEstPrincipale()) || produitSansImage;

        if (!doitDevenirPrincipale) {
            if (image.getUrlImage().equals(produit.getImagePrincipale())) {
                recalculerImagePrincipale(image.getIdProduit());
            }
            return;
        }

        if (!Boolean.TRUE.equals(image.getEstPrincipale())) {
            image.setEstPrincipale(true);
            imageProduitRepository.save(image);
        }

        demoterAutresImagesPrincipales(image);
        produit.setImagePrincipale(image.getUrlImage());
        produit.setDateModification(OffsetDateTime.now());
        produitRepository.save(produit);
    }

    private void demoterAutresImagesPrincipales(ImageProduit imagePrincipale) {
        List<ImageProduit> images = imageProduitRepository.findByIdProduitOrderByOrdreAffichageAsc(imagePrincipale.getIdProduit());
        for (ImageProduit autre : images) {
            if (autre.getIdImage().equals(imagePrincipale.getIdImage())) {
                continue;
            }
            if (Boolean.TRUE.equals(autre.getEstPrincipale())) {
                autre.setEstPrincipale(false);
                imageProduitRepository.save(autre);
            }
        }
    }

    private void recalculerImagePrincipale(UUID idProduit) {
        Produit produit = chargerProduit(idProduit);
        ImageProduit suivante = imageProduitRepository.findFirstByIdProduitAndEstPrincipaleTrue(idProduit)
                .orElseGet(() -> imageProduitRepository.findByIdProduitOrderByOrdreAffichageAsc(idProduit).stream()
                        .findFirst()
                        .orElse(null));

        if (suivante == null) {
            produit.setImagePrincipale(null);
        } else {
            if (!Boolean.TRUE.equals(suivante.getEstPrincipale())) {
                suivante.setEstPrincipale(true);
                imageProduitRepository.save(suivante);
            }
            demoterAutresImagesPrincipales(suivante);
            produit.setImagePrincipale(suivante.getUrlImage());
        }
        produit.setDateModification(OffsetDateTime.now());
        produitRepository.save(produit);
    }

    private Produit chargerProduit(UUID idProduit) {
        return produitRepository.findById(idProduit)
                .orElseThrow(() -> new EntiteNonConnueException("Produit introuvable", List.of(idProduit.toString())));
    }
}
