package com.onea.abcash.facade;

import com.onea.abcash.domain.Commande;
import com.onea.abcash.domain.HistoriqueStatutCommande;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.CommandeDto;
import com.onea.abcash.repository.CommandeRepository;
import com.onea.abcash.repository.HistoriqueStatutCommandeRepository;
import com.onea.abcash.service.RealtimePublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class CommandeFacade {

	private final CommandeRepository commandeRepository;
	private final HistoriqueStatutCommandeRepository historiqueStatutCommandeRepository;
	private final RealtimePublisher realtimePublisher;

	public CommandeFacade(CommandeRepository commandeRepository,
						  HistoriqueStatutCommandeRepository historiqueStatutCommandeRepository,
						  RealtimePublisher realtimePublisher) {
		this.commandeRepository = commandeRepository;
		this.historiqueStatutCommandeRepository = historiqueStatutCommandeRepository;
		this.realtimePublisher = realtimePublisher;
	}

	@Transactional(readOnly = true)
	public List<CommandeDto> lister() {
		return commandeRepository.findAll().stream().map(CommandeDto::new).toList();
	}

	@Transactional(readOnly = true)
	public CommandeDto rechercher(UUID id) {
		return commandeRepository.findById(id)
				.map(CommandeDto::new)
				.orElseThrow(() -> new EntiteNonConnueException("Commande introuvable", List.of(id.toString())));
	}

	@Transactional
	public CommandeDto enregistrer(CommandeDto dto) {
		Commande entity = new Commande();
		appliquer(entity, dto);
		if (entity.getDateCommande() == null) {
			entity.setDateCommande(OffsetDateTime.now());
		}
		if (entity.getStatutCommande() == null || entity.getStatutCommande().isBlank()) {
			entity.setStatutCommande("EN_ATTENTE");
		}
		Commande saved = commandeRepository.save(entity);
		enregistrerHistorique(saved.getIdCommande(), null, saved.getStatutCommande(), "Création commande", saved.getIdUtilisateur());
		publierCommande(saved);
		return new CommandeDto(saved);
	}

	@Transactional
	public CommandeDto modifier(CommandeDto dto) {
		Commande entity = commandeRepository.findById(dto.getIdCommande())
				.orElseThrow(() -> new EntiteNonConnueException("Commande introuvable", List.of(dto.getIdCommande().toString())));
		String ancienStatut = entity.getStatutCommande();
		appliquer(entity, dto);
		Commande saved = commandeRepository.save(entity);
		if (dto.getStatutCommande() != null && !dto.getStatutCommande().equals(ancienStatut)) {
			enregistrerHistorique(saved.getIdCommande(), ancienStatut, saved.getStatutCommande(), "Changement de statut", saved.getIdUtilisateur());
		}
		publierCommande(saved);
		return new CommandeDto(saved);
	}

	@Transactional
	public void supprimer(UUID id) {
		if (!commandeRepository.existsById(id)) {
			throw new EntiteNonConnueException("Commande introuvable", List.of(id.toString()));
		}
		commandeRepository.deleteById(id);
	}

	private void publierCommande(Commande commande) {
		realtimePublisher.utilisateur(commande.getIdUtilisateur(), "ORDERS");
		if ("LIVRAISON".equalsIgnoreCase(commande.getModeReception())) {
			realtimePublisher.livreur("COURIER_TOURS");
		}
		realtimePublisher.admin("ADMIN_SYNC");
	}

	private void enregistrerHistorique(UUID idCommande, String ancien, String nouveau, String commentaire, UUID idUtilisateur) {
		HistoriqueStatutCommande hist = new HistoriqueStatutCommande();
		hist.setIdCommande(idCommande);
		hist.setAncienStatut(ancien);
		hist.setNouveauStatut(nouveau);
		hist.setCommentaire(commentaire);
		hist.setIdUtilisateur(idUtilisateur);
		hist.setDateChangement(OffsetDateTime.now());
		historiqueStatutCommandeRepository.save(hist);
	}

	private void appliquer(Commande entity, CommandeDto dto) {
		if (dto.getNumeroCommande() != null) {
			entity.setNumeroCommande(dto.getNumeroCommande());
		}
		if (dto.getIdUtilisateur() != null) {
			entity.setIdUtilisateur(dto.getIdUtilisateur());
		}
		if (dto.getIdAdresse() != null) {
			entity.setIdAdresse(dto.getIdAdresse());
		}
		if (dto.getIdPointVente() != null) {
			entity.setIdPointVente(dto.getIdPointVente());
		}
		if (dto.getDateCommande() != null) {
			entity.setDateCommande(dto.getDateCommande());
		}
		if (dto.getSousTotal() != null) {
			entity.setSousTotal(dto.getSousTotal());
		}
		if (dto.getMontantReduction() != null) {
			entity.setMontantReduction(dto.getMontantReduction());
		}
		if (dto.getFraisLivraison() != null) {
			entity.setFraisLivraison(dto.getFraisLivraison());
		}
		if (dto.getMontantTotal() != null) {
			entity.setMontantTotal(dto.getMontantTotal());
		}
		if (dto.getModeReception() != null) {
			entity.setModeReception(dto.getModeReception());
		}
		if (dto.getStatutCommande() != null) {
			entity.setStatutCommande(dto.getStatutCommande());
		}
		if (dto.getCommentaire() != null) {
			entity.setCommentaire(dto.getCommentaire());
		}
	}
}
