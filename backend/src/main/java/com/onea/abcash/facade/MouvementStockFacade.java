package com.onea.abcash.facade;

import com.onea.abcash.domain.MouvementStock;
import com.onea.abcash.domain.StockProduit;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.MouvementStockDto;
import com.onea.abcash.repository.MouvementStockRepository;
import com.onea.abcash.repository.StockProduitRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class MouvementStockFacade {

	private final MouvementStockRepository mouvementStockRepository;
	private final StockProduitRepository stockProduitRepository;

	public MouvementStockFacade(MouvementStockRepository mouvementStockRepository,
								StockProduitRepository stockProduitRepository) {
		this.mouvementStockRepository = mouvementStockRepository;
		this.stockProduitRepository = stockProduitRepository;
	}

	@Transactional(readOnly = true)
	public List<MouvementStockDto> lister() {
		return mouvementStockRepository.findAll().stream().map(MouvementStockDto::new).toList();
	}

	@Transactional(readOnly = true)
	public MouvementStockDto rechercher(UUID id) {
		return mouvementStockRepository.findById(id)
				.map(MouvementStockDto::new)
				.orElseThrow(() -> new EntiteNonConnueException("MouvementStock introuvable", List.of(id.toString())));
	}

	@Transactional
	public MouvementStockDto enregistrer(MouvementStockDto dto) {
		StockProduit stock = stockProduitRepository.findById(dto.getIdStock())
				.orElseThrow(() -> new EntiteNonConnueException("StockProduit introuvable", List.of(String.valueOf(dto.getIdStock()))));

		String type = dto.getTypeMouvement() == null ? "" : dto.getTypeMouvement().toUpperCase();
		int qte = dto.getQuantite() == null ? 0 : dto.getQuantite();
		int dispo = stock.getQuantiteDisponible() == null ? 0 : stock.getQuantiteDisponible();
		int reservee = stock.getQuantiteReservee() == null ? 0 : stock.getQuantiteReservee();

		switch (type) {
			case "ENTREE" -> stock.setQuantiteDisponible(dispo + qte);
			case "SORTIE" -> stock.setQuantiteDisponible(Math.max(0, dispo - qte));
			case "RESERVATION" -> {
				stock.setQuantiteDisponible(Math.max(0, dispo - qte));
				stock.setQuantiteReservee(reservee + qte);
			}
			case "AJUSTEMENT" -> stock.setQuantiteDisponible(qte);
			default -> throw new IllegalArgumentException("Type de mouvement inconnu: " + type);
		}
		stock.setDateModification(OffsetDateTime.now());
		stockProduitRepository.save(stock);

		MouvementStock entity = new MouvementStock();
		appliquer(entity, dto);
		if (entity.getDateMouvement() == null) {
			entity.setDateMouvement(OffsetDateTime.now());
		}
		return new MouvementStockDto(mouvementStockRepository.save(entity));
	}

	@Transactional
	public MouvementStockDto modifier(MouvementStockDto dto) {
		MouvementStock entity = mouvementStockRepository.findById(dto.getIdMouvement())
				.orElseThrow(() -> new EntiteNonConnueException("MouvementStock introuvable", List.of(dto.getIdMouvement().toString())));
		appliquer(entity, dto);
		return new MouvementStockDto(mouvementStockRepository.save(entity));
	}

	@Transactional
	public void supprimer(UUID id) {
		if (!mouvementStockRepository.existsById(id)) {
			throw new EntiteNonConnueException("MouvementStock introuvable", List.of(id.toString()));
		}
		mouvementStockRepository.deleteById(id);
	}

	private void appliquer(MouvementStock entity, MouvementStockDto dto) {
		if (dto.getIdStock() != null) {
			entity.setIdStock(dto.getIdStock());
		}
		if (dto.getTypeMouvement() != null) {
			entity.setTypeMouvement(dto.getTypeMouvement());
		}
		if (dto.getQuantite() != null) {
			entity.setQuantite(dto.getQuantite());
		}
		if (dto.getReference() != null) {
			entity.setReference(dto.getReference());
		}
		if (dto.getMotif() != null) {
			entity.setMotif(dto.getMotif());
		}
		if (dto.getIdUtilisateur() != null) {
			entity.setIdUtilisateur(dto.getIdUtilisateur());
		}
		if (dto.getDateMouvement() != null) {
			entity.setDateMouvement(dto.getDateMouvement());
		}
	}
}
