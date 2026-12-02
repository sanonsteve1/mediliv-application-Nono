package com.onea.abcash.controller;

import com.onea.abcash.configuration.logger.Logged;
import com.onea.abcash.facade.UtilisateurFacade;
import com.onea.abcash.presentation.dto.UtilisateurDto;
import com.onea.abcash.presentation.dto.auth.AuthDto;
import com.onea.abcash.presentation.dto.auth.TokenDto;
import com.onea.abcash.service.SecurityService;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("${api.prefix}/securite")
public class SecurityController {

	private final SecurityService securityService;
	private final UtilisateurFacade utilisateurFacade;

	public SecurityController(SecurityService securityService, UtilisateurFacade utilisateurFacade) {
		this.securityService = securityService;
		this.utilisateurFacade = utilisateurFacade;
	}

	@PostMapping("/auth")
	@Logged
	public TokenDto authentification(@RequestBody AuthDto authDto) {
		return securityService.autentifier(authDto);
	}

	@PostMapping("/inscription")
	@Logged
	public UtilisateurDto inscription(@RequestBody UtilisateurDto dto) {
		// Inscription publique : toujours un nouveau compte client actif,
		// quels que soient l'identifiant ou le statut envoyés.
		dto.setIdUtilisateur(null);
		dto.setStatut(null);
		return utilisateurFacade.inscrireClient(dto);
	}
}
