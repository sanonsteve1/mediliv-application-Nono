package com.onea.abcash.facade;

import com.onea.abcash.domain.Role;
import com.onea.abcash.domain.Utilisateur;
import com.onea.abcash.domain.UtilisateurRole;
import com.onea.abcash.enums.NomRole;
import com.onea.abcash.enums.StatutUtilisateur;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.UtilisateurDto;
import com.onea.abcash.repository.RoleRepository;
import com.onea.abcash.repository.UtilisateurRepository;
import com.onea.abcash.repository.UtilisateurRoleRepository;
import com.onea.abcash.service.SecurityService;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class UtilisateurFacade {

	private final UtilisateurRepository utilisateurRepository;
	private final RoleRepository roleRepository;
	private final UtilisateurRoleRepository utilisateurRoleRepository;

	public UtilisateurFacade(UtilisateurRepository utilisateurRepository,
							 RoleRepository roleRepository,
							 UtilisateurRoleRepository utilisateurRoleRepository) {
		this.utilisateurRepository = utilisateurRepository;
		this.roleRepository = roleRepository;
		this.utilisateurRoleRepository = utilisateurRoleRepository;
	}

	@Transactional(readOnly = true)
	public List<UtilisateurDto> lister() {
		return utilisateurRepository.findAll().stream().map(UtilisateurDto::new).toList();
	}

	@Transactional(readOnly = true)
	public List<UtilisateurDto> listerParRole(String nomRole) {
		String role = (nomRole == null || nomRole.isBlank()) ? NomRole.CLIENT : nomRole.trim().toUpperCase();
		return utilisateurRepository.findByNomRole(role).stream().map(UtilisateurDto::new).toList();
	}

	@Transactional(readOnly = true)
	public List<UtilisateurDto> listerClients() {
		return listerParRole(NomRole.CLIENT);
	}

	@Transactional(readOnly = true)
	public UtilisateurDto rechercher(UUID id) {
		return utilisateurRepository.findById(id)
				.map(UtilisateurDto::new)
				.orElseThrow(() -> new EntiteNonConnueException("Utilisateur introuvable", List.of(id.toString())));
	}

	@Transactional
	public UtilisateurDto enregistrer(UtilisateurDto dto) {
		Utilisateur entity = new Utilisateur();
		appliquer(entity, dto);
		if (entity.getStatut() == null || entity.getStatut().isBlank()) {
			entity.setStatut(StatutUtilisateur.ACTIF);
		}
		if (entity.getMotDePasse() == null || entity.getMotDePasse().isBlank()) {
			throw new IllegalArgumentException("Le mot de passe est obligatoire");
		}
		entity.setDateCreation(OffsetDateTime.now());
		entity.setDateModification(OffsetDateTime.now());
		Utilisateur saved = utilisateurRepository.save(entity);
		attribuerRoleSiAbsent(saved.getIdUtilisateur(), NomRole.CLIENT);
		return new UtilisateurDto(saved);
	}

	@Transactional
	public UtilisateurDto inscrireClient(UtilisateurDto dto) {
		String telephone = normaliserTelephone(dto.getTelephone());
		if (telephone.isEmpty()) {
			throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Le numéro de téléphone est obligatoire.");
		}
		dto.setTelephone(telephone);
		if (utilisateurRepository.findByTelephone(telephone).isPresent()) {
			throw new ResponseStatusException(HttpStatus.CONFLICT,
					"Ce numéro a déjà un compte. Connectez-vous.");
		}
		try {
			UtilisateurDto cree = enregistrer(dto);
			// La contrainte d'unicité n'est vérifiée qu'à l'écriture effective.
			utilisateurRepository.flush();
			return cree;
		} catch (DataIntegrityViolationException ex) {
			throw new ResponseStatusException(HttpStatus.CONFLICT,
					"Ce numéro a déjà un compte. Connectez-vous.");
		}
	}

	/** Même forme que l'application : 8 chiffres pour le Burkina, indicatif retiré. */
	private static String normaliserTelephone(String brut) {
		if (brut == null) {
			return "";
		}
		String compact = brut.replaceAll("[\\s-]", "");
		if (compact.startsWith("+226")) {
			return compact.substring(4);
		}
		if (compact.startsWith("226") && compact.length() == 11) {
			return compact.substring(3);
		}
		return compact;
	}

	@Transactional
	public UtilisateurDto modifier(UtilisateurDto dto) {
		Utilisateur entity = utilisateurRepository.findById(dto.getIdUtilisateur())
				.orElseThrow(() -> new EntiteNonConnueException("Utilisateur introuvable", List.of(dto.getIdUtilisateur().toString())));
		appliquer(entity, dto);
		return new UtilisateurDto(utilisateurRepository.save(entity));
	}

	@Transactional
	public void supprimer(UUID id) {
		if (!utilisateurRepository.existsById(id)) {
			throw new EntiteNonConnueException("Utilisateur introuvable", List.of(id.toString()));
		}
		utilisateurRepository.deleteById(id);
	}

	@Transactional
	public void attribuerRole(UUID idUtilisateur, String nomRole) {
		if (!utilisateurRepository.existsById(idUtilisateur)) {
			throw new EntiteNonConnueException("Utilisateur introuvable", List.of(idUtilisateur.toString()));
		}
		attribuerRoleSiAbsent(idUtilisateur, nomRole);
	}

	private void attribuerRoleSiAbsent(UUID idUtilisateur, String nomRole) {
		Role role = roleRepository.findByNomRole(nomRole)
				.orElseThrow(() -> new EntiteNonConnueException("Rôle introuvable", List.of(nomRole)));
		UtilisateurRole ur = new UtilisateurRole();
		ur.setIdUtilisateur(idUtilisateur);
		ur.setIdRole(role.getIdRole());
		ur.setDateAttribution(OffsetDateTime.now());
		utilisateurRoleRepository.save(ur);
	}

	private void appliquer(Utilisateur entity, UtilisateurDto dto) {
		if (dto.getNom() != null) {
			entity.setNom(dto.getNom());
		}
		if (dto.getPrenom() != null) {
			entity.setPrenom(dto.getPrenom());
		}
		if (dto.getTelephone() != null) {
			entity.setTelephone(dto.getTelephone());
		}
		if (dto.getCourriel() != null) {
			entity.setCourriel(dto.getCourriel());
		}
		if (dto.getMotDePasse() != null && !dto.getMotDePasse().isBlank()) {
			entity.setMotDePasse(SecurityService.crypterPassword(dto.getMotDePasse()));
		}
		if (dto.getPhoto() != null) {
			entity.setPhoto(dto.getPhoto());
		}
		if (dto.getDateNaissance() != null) {
			entity.setDateNaissance(dto.getDateNaissance());
		}
		if (dto.getSexe() != null) {
			entity.setSexe(dto.getSexe());
		}
		if (dto.getStatut() != null) {
			entity.setStatut(dto.getStatut());
		}
		entity.setDateModification(OffsetDateTime.now());
	}
}
