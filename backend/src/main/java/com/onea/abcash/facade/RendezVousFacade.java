package com.onea.abcash.facade;

import com.onea.abcash.domain.RendezVous;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.RendezVousDto;
import com.onea.abcash.repository.RendezVousRepository;
import com.onea.abcash.service.RealtimePublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class RendezVousFacade {

	private final RendezVousRepository rendezVousRepository;
	private final RealtimePublisher realtimePublisher;

	public RendezVousFacade(RendezVousRepository rendezVousRepository, RealtimePublisher realtimePublisher) {
		this.rendezVousRepository = rendezVousRepository;
		this.realtimePublisher = realtimePublisher;
	}

	@Transactional(readOnly = true)
	public List<RendezVousDto> lister() {
		return rendezVousRepository.findAll().stream().map(RendezVousDto::new).toList();
	}

	@Transactional(readOnly = true)
	public RendezVousDto rechercher(UUID id) {
		return rendezVousRepository.findById(id)
				.map(RendezVousDto::new)
				.orElseThrow(() -> new EntiteNonConnueException("RendezVous introuvable", List.of(id.toString())));
	}

	@Transactional
	public RendezVousDto enregistrer(RendezVousDto dto) {
		verifierCreneauLibre(dto.getIdSpecialiste(), dto.getDateRendezVous(), dto.getHeureDebut(), null);
		RendezVous entity = new RendezVous();
		appliquer(entity, dto);
		entity.setDateCreation(OffsetDateTime.now());
		entity.setDateModification(OffsetDateTime.now());
		if (entity.getStatut() == null || entity.getStatut().isBlank()) {
			entity.setStatut("EN_ATTENTE");
		}
		RendezVous saved = rendezVousRepository.save(entity);
		publierRendezVous(saved);
		return new RendezVousDto(saved);
	}

	@Transactional
	public RendezVousDto modifier(RendezVousDto dto) {
		RendezVous entity = rendezVousRepository.findById(dto.getIdRendezVous())
				.orElseThrow(() -> new EntiteNonConnueException("RendezVous introuvable", List.of(dto.getIdRendezVous().toString())));
		UUID specialiste = dto.getIdSpecialiste() != null ? dto.getIdSpecialiste() : entity.getIdSpecialiste();
		var date = dto.getDateRendezVous() != null ? dto.getDateRendezVous() : entity.getDateRendezVous();
		var heure = dto.getHeureDebut() != null ? dto.getHeureDebut() : entity.getHeureDebut();
		verifierCreneauLibre(specialiste, date, heure, entity.getIdRendezVous());
		appliquer(entity, dto);
		RendezVous saved = rendezVousRepository.save(entity);
		publierRendezVous(saved);
		return new RendezVousDto(saved);
	}

	@Transactional
	public void supprimer(UUID id) {
		if (!rendezVousRepository.existsById(id)) {
			throw new EntiteNonConnueException("RendezVous introuvable", List.of(id.toString()));
		}
		rendezVousRepository.deleteById(id);
	}

	private void verifierCreneauLibre(UUID idSpecialiste, java.time.LocalDate date, java.time.LocalTime heure, UUID idExclu) {
		if (idSpecialiste == null || date == null || heure == null) {
			return;
		}
		boolean pris = rendezVousRepository.existsByIdSpecialisteAndDateRendezVousAndHeureDebut(idSpecialiste, date, heure);
		if (pris && idExclu != null) {
			RendezVous existant = rendezVousRepository.findAll().stream()
					.filter(r -> idSpecialiste.equals(r.getIdSpecialiste())
							&& date.equals(r.getDateRendezVous())
							&& heure.equals(r.getHeureDebut()))
					.findFirst()
					.orElse(null);
			if (existant != null && existant.getIdRendezVous().equals(idExclu)) {
				return;
			}
		}
		if (pris) {
			throw new IllegalArgumentException("Créneau déjà réservé pour ce spécialiste");
		}
	}

	private void appliquer(RendezVous entity, RendezVousDto dto) {
		if (dto.getNumeroRendezVous() != null) {
			entity.setNumeroRendezVous(dto.getNumeroRendezVous());
		}
		if (dto.getIdUtilisateur() != null) {
			entity.setIdUtilisateur(dto.getIdUtilisateur());
		}
		if (dto.getIdSpecialiste() != null) {
			entity.setIdSpecialiste(dto.getIdSpecialiste());
		}
		if (dto.getDateRendezVous() != null) {
			entity.setDateRendezVous(dto.getDateRendezVous());
		}
		if (dto.getHeureDebut() != null) {
			entity.setHeureDebut(dto.getHeureDebut());
		}
		if (dto.getHeureFin() != null) {
			entity.setHeureFin(dto.getHeureFin());
		}
		if (dto.getMotif() != null) {
			entity.setMotif(dto.getMotif());
		}
		if (dto.getModeConsultation() != null) {
			entity.setModeConsultation(dto.getModeConsultation());
		}
		if (dto.getStatut() != null) {
			entity.setStatut(dto.getStatut());
		}
		if (dto.getMontant() != null) {
			entity.setMontant(dto.getMontant());
		}
		entity.setDateModification(OffsetDateTime.now());
	}

	private void publierRendezVous(RendezVous rendezVous) {
		realtimePublisher.utilisateur(rendezVous.getIdUtilisateur(), "APPOINTMENTS");
		realtimePublisher.admin("ADMIN_SYNC");
	}
}
