package com.onea.abcash.facade;

import com.onea.abcash.domain.LigneCommande;
import com.onea.abcash.domain.Produit;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.LigneCommandeDto;
import com.onea.abcash.repository.LigneCommandeRepository;
import com.onea.abcash.repository.ProduitRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.UUID;

@Service
public class LigneCommandeFacade {

	private final LigneCommandeRepository ligneCommandeRepository;
	private final ProduitRepository produitRepository;

	public LigneCommandeFacade(LigneCommandeRepository ligneCommandeRepository,
							   ProduitRepository produitRepository) {
		this.ligneCommandeRepository = ligneCommandeRepository;
		this.produitRepository = produitRepository;
	}

	@Transactional(readOnly = true)
	public List<LigneCommandeDto> lister() {
		return ligneCommandeRepository.findAll().stream().map(LigneCommandeDto::new).toList();
	}

	@Transactional(readOnly = true)
	public LigneCommandeDto rechercher(UUID id) {
		return ligneCommandeRepository.findById(id)
				.map(LigneCommandeDto::new)
				.orElseThrow(() -> new EntiteNonConnueException("LigneCommande introuvable", List.of(id.toString())));
	}

	@Transactional
	public LigneCommandeDto enregistrer(LigneCommandeDto dto) {
		LigneCommande entity = new LigneCommande();
		appliquer(entity, dto);
		figerProduit(entity, dto);
		return new LigneCommandeDto(ligneCommandeRepository.save(entity));
	}

	@Transactional
	public LigneCommandeDto modifier(LigneCommandeDto dto) {
		LigneCommande entity = ligneCommandeRepository.findById(dto.getIdLigneCommande())
				.orElseThrow(() -> new EntiteNonConnueException("LigneCommande introuvable", List.of(dto.getIdLigneCommande().toString())));
		appliquer(entity, dto);
		return new LigneCommandeDto(ligneCommandeRepository.save(entity));
	}

	@Transactional
	public void supprimer(UUID id) {
		if (!ligneCommandeRepository.existsById(id)) {
			throw new EntiteNonConnueException("LigneCommande introuvable", List.of(id.toString()));
		}
		ligneCommandeRepository.deleteById(id);
	}

	private void figerProduit(LigneCommande entity, LigneCommandeDto dto) {
		if (entity.getDesignationProduit() != null && entity.getPrixUnitaire() != null) {
			if (entity.getMontantLigne() == null && entity.getQuantite() != null) {
				entity.setMontantLigne(entity.getPrixUnitaire() * entity.getQuantite());
			}
			return;
		}
		Produit produit = produitRepository.findById(dto.getIdProduit())
				.orElseThrow(() -> new EntiteNonConnueException("Produit introuvable", List.of(String.valueOf(dto.getIdProduit()))));
		if (entity.getDesignationProduit() == null) {
			entity.setDesignationProduit(produit.getNom());
		}
		if (entity.getPrixUnitaire() == null) {
			entity.setPrixUnitaire(produit.getPrixVente());
		}
		if (entity.getQuantite() != null && entity.getPrixUnitaire() != null) {
			entity.setMontantLigne(entity.getPrixUnitaire() * entity.getQuantite());
		}
	}

	private void appliquer(LigneCommande entity, LigneCommandeDto dto) {
		if (dto.getIdCommande() != null) {
			entity.setIdCommande(dto.getIdCommande());
		}
		if (dto.getIdProduit() != null) {
			entity.setIdProduit(dto.getIdProduit());
		}
		if (dto.getDesignationProduit() != null) {
			entity.setDesignationProduit(dto.getDesignationProduit());
		}
		if (dto.getQuantite() != null) {
			entity.setQuantite(dto.getQuantite());
		}
		if (dto.getPrixUnitaire() != null) {
			entity.setPrixUnitaire(dto.getPrixUnitaire());
		}
		if (dto.getMontantLigne() != null) {
			entity.setMontantLigne(dto.getMontantLigne());
		}
	}
}
