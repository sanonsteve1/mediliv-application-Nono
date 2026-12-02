package com.onea.abcash.service;

import com.onea.abcash.domain.Utilisateur;
import com.onea.abcash.enums.NomRole;
import com.onea.abcash.enums.StatutUtilisateur;
import com.onea.abcash.presentation.dto.auth.AuthDto;
import com.onea.abcash.presentation.dto.auth.TokenDto;
import com.onea.abcash.repository.UtilisateurRepository;
import com.onea.abcash.repository.UtilisateurRoleRepository;
import com.onea.abcash.security.JwtTokenUtils;
import com.onea.abcash.security.LimiteurConnexion;
import com.onea.abcash.security.UtilisateurConnecte;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.security.SecureRandom;
import java.util.List;
import java.util.UUID;

import static com.onea.abcash.exception.UtilisateurException.utiilisateurInconnu;

@Service
public class SecurityService implements UserDetailsService {

	/**
	 * Empreinte factice, comparée quand le numéro est inconnu : la réponse
	 * prend le même temps que pour un compte existant.
	 */
	private static final String EMPREINTE_FACTICE = crypterPassword(UUID.randomUUID().toString());

	private final JwtTokenUtils jwtTokenUtils;
	private final UtilisateurRepository utilisateurRepository;
	private final UtilisateurRoleRepository utilisateurRoleRepository;
	private final LimiteurConnexion limiteurConnexion;

	public SecurityService(JwtTokenUtils jwtTokenUtils,
						   UtilisateurRepository utilisateurRepository,
						   UtilisateurRoleRepository utilisateurRoleRepository,
						   LimiteurConnexion limiteurConnexion) {
		this.jwtTokenUtils = jwtTokenUtils;
		this.utilisateurRepository = utilisateurRepository;
		this.utilisateurRoleRepository = utilisateurRoleRepository;
		this.limiteurConnexion = limiteurConnexion;
	}

	@Override
	@Transactional(readOnly = true)
	public UserDetails loadUserByUsername(String telephone) throws UsernameNotFoundException {
		Utilisateur utilisateur = utilisateurRepository.findByTelephone(telephone.trim())
				.orElseThrow(() -> utiilisateurInconnu(telephone));
		return buildUserDetails(utilisateur);
	}

	/**
	 * Les rôles viennent de la base à chaque requête (jamais du jeton) : un
	 * rôle retiré ou un compte désactivé prend effet immédiatement.
	 */
	@Transactional(readOnly = true)
	public UserDetails buildUserDetails(Utilisateur utilisateur) {
		List<SimpleGrantedAuthority> authorities = utilisateurRoleRepository
				.findNomRolesByIdUtilisateur(utilisateur.getIdUtilisateur())
				.stream()
				.map(SimpleGrantedAuthority::new)
				.toList();
		if (authorities.isEmpty()) {
			authorities = List.of(new SimpleGrantedAuthority(NomRole.CLIENT));
		}
		boolean actif = !StatutUtilisateur.INACTIF.equalsIgnoreCase(utilisateur.getStatut());
		String motDePasse = utilisateur.getMotDePasse() == null ? "" : utilisateur.getMotDePasse();
		return new UtilisateurConnecte(
				utilisateur.getIdUtilisateur(), utilisateur.getTelephone(), motDePasse, actif, authorities);
	}

	/**
	 * Connexion. Numéro inconnu et mot de passe faux donnent la même réponse
	 * (401), pour ne pas révéler quels numéros ont un compte.
	 */
	@Transactional(readOnly = true)
	public TokenDto autentifier(AuthDto authDto) {
		String telephone = authDto == null || authDto.getTelephone() == null ? "" : authDto.getTelephone().trim();
		String motDePasse = authDto == null ? null : authDto.getMotDePasse();
		limiteurConnexion.verifier(telephone);

		Utilisateur utilisateur = telephone.isEmpty() ? null : utilisateurRepository.findByTelephone(telephone).orElse(null);
		String empreinte = utilisateur == null || utilisateur.getMotDePasse() == null
				? EMPREINTE_FACTICE
				: utilisateur.getMotDePasse();
		boolean correct = motDePasse != null && !motDePasse.isEmpty()
				&& comparerPassword(motDePasse, empreinte)
				&& utilisateur != null;
		if (!correct) {
			limiteurConnexion.echec(telephone);
			throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Numéro ou mot de passe incorrect.");
		}
		limiteurConnexion.succes(telephone);
		if (StatutUtilisateur.INACTIF.equalsIgnoreCase(utilisateur.getStatut())) {
			throw new ResponseStatusException(HttpStatus.FORBIDDEN,
					"Ce compte est désactivé. Contactez l'administrateur.");
		}
		List<String> roles = utilisateurRoleRepository.findNomRolesByIdUtilisateur(utilisateur.getIdUtilisateur());
		SecurityContextHolder.clearContext();
		return new TokenDto(jwtTokenUtils.generateToken(utilisateur, roles));
	}

	private static boolean comparerPassword(String password, String encodePassword) {
		try {
			BCryptPasswordEncoder encoder = new BCryptPasswordEncoder(10, new SecureRandom());
			return encoder.matches(password, encodePassword);
		} catch (RuntimeException e) {
			return false;
		}
	}

	public static String crypterPassword(String password) {
		BCryptPasswordEncoder encoder = new BCryptPasswordEncoder(10, new SecureRandom());
		return encoder.encode(password);
	}
}
