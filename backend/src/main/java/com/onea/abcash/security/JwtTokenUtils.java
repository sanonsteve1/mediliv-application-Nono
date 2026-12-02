package com.onea.abcash.security;

import com.onea.abcash.domain.Utilisateur;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.SignatureAlgorithm;
import io.jsonwebtoken.io.Decoders;
import jakarta.annotation.PostConstruct;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.stereotype.Component;

import javax.crypto.SecretKey;
import javax.crypto.spec.SecretKeySpec;
import java.security.SecureRandom;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.function.Function;

@Component
public class JwtTokenUtils {

	private static final Logger log = LoggerFactory.getLogger(JwtTokenUtils.class);

	/**
	 * Ancienne clé d'exemple, publique (elle figurait dans le dépôt). Elle est
	 * refusée : n'importe qui pouvait fabriquer un jeton valide avec.
	 */
	private static final String CLE_EXEMPLE_PUBLIQUE =
			"404E635266556A586E3272357538782F413F4428472B4B6250645367566B5970";

	private static final int TAILLE_MIN_OCTETS = 32;

	/** Clé en Base64, fournie par APPLICATION_SECURITY_JWT_SECRET_KEY. */
	@Value("${application.security.jwt.secret-key:}")
	private String secret;

	@Value("${application.security.jwt.expiration}")
	private long jwtTokenExpiration;

	private SecretKey cle;

	@PostConstruct
	void initialiserCle() {
		byte[] octets = null;
		String valeur = secret == null ? "" : secret.trim();
		if (!valeur.isEmpty() && !CLE_EXEMPLE_PUBLIQUE.equalsIgnoreCase(valeur)) {
			try {
				octets = Decoders.BASE64.decode(valeur);
			} catch (RuntimeException e) {
				log.error("La clé JWT configurée n'est pas du Base64 valide : elle est ignorée.");
			}
		}
		if (octets == null || octets.length < TAILLE_MIN_OCTETS) {
			// Sûr par défaut : jamais de clé connue. Les sessions ne survivent
			// simplement pas à un redémarrage tant qu'aucune clé n'est fournie.
			octets = new byte[48];
			new SecureRandom().nextBytes(octets);
			log.warn("Aucune clé JWT sûre n'est configurée (APPLICATION_SECURITY_JWT_SECRET_KEY, Base64, "
					+ "{} octets minimum) : clé aléatoire générée, les sessions seront invalidées à chaque redémarrage.",
					TAILLE_MIN_OCTETS);
		}
		this.cle = new SecretKeySpec(octets, SignatureAlgorithm.HS256.getJcaName());
		this.secret = null;
	}

	public String getUsernameFromToken(String token) {
		return getClaimFromToken(token, Claims::getSubject);
	}

	public UUID getUserIdFromToken(String token) {
		String id = getClaimFromToken(token, claims -> claims.get("id", String.class));
		if (id == null || id.isBlank()) {
			return null;
		}
		return UUID.fromString(id);
	}

	public List<String> getRolesFromToken(String token) {
		Object raw = getAllClaimsFromToken(token).get("roles");
		if (raw instanceof List<?> liste) {
			return liste.stream().map(Object::toString).toList();
		}
		return List.of();
	}

	public Date getExpirationDateFromToken(String token) {
		return getClaimFromToken(token, Claims::getExpiration);
	}

	public <T> T getClaimFromToken(String token, Function<Claims, T> claimsResolver) {
		final Claims claims = getAllClaimsFromToken(token);
		return claimsResolver.apply(claims);
	}

	/** Vérifie la signature et l'expiration ; lève une JwtException sinon. */
	private Claims getAllClaimsFromToken(String token) {
		return Jwts.parserBuilder().setSigningKey(cle).build().parseClaimsJws(token).getBody();
	}

	public boolean isTokenExpired(String token) {
		final Date expiration = getExpirationDateFromToken(token);
		return expiration == null || expiration.before(new Date());
	}

	public boolean isTokenValid(String token, UserDetails userDetails) {
		final String telephone = getUsernameFromToken(token);
		return telephone != null && telephone.equals(userDetails.getUsername()) && !isTokenExpired(token);
	}

	public String generateToken(Utilisateur utilisateur, List<String> roles) {
		Map<String, Object> claims = new HashMap<>();
		claims.put("id", utilisateur.getIdUtilisateur());
		claims.put("nom", utilisateur.getNom());
		claims.put("prenom", utilisateur.getPrenom());
		claims.put("telephone", utilisateur.getTelephone());
		claims.put("roles", roles);
		claims.put("statut", utilisateur.getStatut());
		return doGenerateToken(claims, utilisateur.getTelephone());
	}

	private String doGenerateToken(Map<String, Object> claims, String subject) {
		return Jwts.builder()
				.setClaims(claims)
				.setSubject(subject)
				.setIssuedAt(new Date(System.currentTimeMillis()))
				.setExpiration(new Date(System.currentTimeMillis() + this.jwtTokenExpiration))
				.signWith(cle, SignatureAlgorithm.HS256)
				.compact();
	}
}
