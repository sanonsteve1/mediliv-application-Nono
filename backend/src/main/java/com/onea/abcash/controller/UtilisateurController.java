package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.enums.NomRole;
import com.onea.abcash.facade.UtilisateurFacade;
import com.onea.abcash.presentation.dto.UtilisateurDto;
import com.onea.abcash.security.ControleAcces;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.server.ResponseStatusException;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("${api.prefix}/utilisateur")
@SecurityRequirement(name = "Authorization")
public class UtilisateurController {

	private final UtilisateurFacade utilisateurFacade;
	private final ControleAcces acces;

	public UtilisateurController(UtilisateurFacade utilisateurFacade, ControleAcces acces) {
		this.utilisateurFacade = utilisateurFacade;
		this.acces = acces;
	}

	@GetMapping("/lister")
	@PreAuthorize("hasAuthority('ADMIN')")
	@Logged
	public List<UtilisateurDto> lister() {
		return utilisateurFacade.lister();
	}

	@GetMapping("/lister-clients")
	@PreAuthorize("hasAnyAuthority('ADMIN','EMPLOYE')")
	@Logged
	public List<UtilisateurDto> listerClients() {
		return utilisateurFacade.listerClients();
	}

	@GetMapping("/lister-par-role/{nomRole}")
	@PreAuthorize("hasAuthority('ADMIN')")
	@Logged
	public List<UtilisateurDto> listerParRole(@PathVariable String nomRole) {
		return utilisateurFacade.listerParRole(nomRole);
	}

	@GetMapping("/rechercher/{id}")
	@Logged
	public UtilisateurDto rechercher(@PathVariable UUID id) {
		// Chacun lit son propre profil ; le personnel peut lire celui des autres.
		acces.exigerProprietaire(id);
		return utilisateurFacade.rechercher(id);
	}

	@PostMapping("/enregistrer")
	@PreAuthorize("hasAuthority('ADMIN')")
	@Logged
	public UtilisateurDto enregistrer(@RequestBody UtilisateurDto dto) {
		return utilisateurFacade.enregistrer(dto);
	}

	@PutMapping("/modifier")
	@Logged
	public UtilisateurDto modifier(@RequestBody UtilisateurDto dto) {
		if (dto.getIdUtilisateur() == null) {
			throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Utilisateur manquant.");
		}
		// Seul l'administrateur modifie le compte d'un autre (sinon n'importe
		// qui pourrait changer le mot de passe ou le numéro d'autrui).
		acces.exigerSoiOuAdmin(dto.getIdUtilisateur());
		if (!acces.estAdmin()) {
			// On ne s'active ni ne se désactive soi-même.
			dto.setStatut(null);
		}
		return utilisateurFacade.modifier(dto);
	}

	@DeleteMapping("/supprimer/{id}")
	@PreAuthorize("hasAuthority('ADMIN')")
	@Logged
	public void supprimer(@PathVariable UUID id) {
		utilisateurFacade.supprimer(id);
	}

	@PostMapping("/attribuer-role")
	@PreAuthorize("hasAuthority('ADMIN')")
	@Logged
	public void attribuerRole(@RequestBody Map<String, String> body) {
		utilisateurFacade.attribuerRole(UUID.fromString(body.get("idUtilisateur")), body.getOrDefault("nomRole", NomRole.CLIENT));
	}
}
