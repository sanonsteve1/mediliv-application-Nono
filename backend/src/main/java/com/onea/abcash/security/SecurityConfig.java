package com.onea.abcash.security;

import com.onea.abcash.enums.NomRole;
import com.onea.abcash.exception.configuration.ExceptionHandlers;
import jakarta.servlet.DispatcherType;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.security.config.Customizer;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.annotation.web.configurers.AbstractHttpConfigurer;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;
import org.springframework.security.web.authentication.logout.LogoutHandler;

/**
 * Politique d'accès : <strong>refus par défaut</strong>.
 *
 * <ol>
 *   <li>quelques routes publiques (connexion, inscription, catalogue en lecture) ;</li>
 *   <li>une liste fermée de routes ouvertes à tout compte connecté — les
 *       contrôleurs y limitent chaque client à ses propres données
 *       ({@link ControleAcces}) ;</li>
 *   <li>tout le reste de l'API est réservé au personnel (ADMIN, EMPLOYE).</li>
 * </ol>
 *
 * Une nouvelle route est donc fermée aux clients tant qu'elle n'est pas
 * ajoutée ici volontairement.
 */
@Configuration
@EnableWebSecurity
@EnableMethodSecurity
public class SecurityConfig {

    private final JwtRequestFilter jwtRequestFilter;
    private final LogoutHandler logoutHandler;

    /** Sans authentification, en lecture. */
    private static final String[] PUBLIC_GET = {
            "/ws/produit/lister",
            "/ws/produit/rechercher/*",
            "/ws/categorie-produit/lister",
            "/ws/marque/lister",
            "/ws/pharmacie/lister",
            "/ws/pharmacie/rechercher/*",
            "/ws/pharmacie-garde/lister",
            "/ws/specialite/lister",
            "/ws/specialiste/lister",
            "/ws/specialiste/rechercher/*",
            "/ws/specialiste-specialite/lister",
            "/ws/disponibilite-specialiste/lister",
            "/ws/etablissement-sante/lister",
            "/ws/etablissement-sante/rechercher/*",
            "/ws/type-etablissement/lister",
            "/ws/mobile-app/update",
            "/fichiers/**"
    };

    /** Sans authentification, en écriture (le webhook vérifie sa signature). */
    private static final String[] PUBLIC_POST = {
            "/ws/securite/auth",
            "/ws/securite/inscription",
            "/ws/paiement/yengapay/webhook"
    };

    /** Poignée de main WebSocket : l'authentification a lieu à la connexion STOMP. */
    private static final String[] WEBSOCKET = {
            "/websocket/**",
            "/ws-sync",
            "/ws-sync/**"
    };

    /** Tout compte connecté — données de l'appelant uniquement, ou référentiels. */
    private static final String[] CONNECTE_GET = {
            "/ws/utilisateur/rechercher/*",
            "/ws/commande/lister",
            "/ws/commande/rechercher/*",
            "/ws/ligne-commande/lister",
            "/ws/paiement/lister",
            "/ws/paiement/yengapay/statut/*",
            "/ws/historique-statut-commande/lister",
            "/ws/adresse-utilisateur/lister",
            "/ws/notification-utilisateur/lister",
            "/ws/notification/lister",
            "/ws/compte-fidelite/lister",
            "/ws/transaction-fidelite/lister",
            "/ws/rendez-vous/lister",
            "/ws/point-vente/lister",
            "/ws/programme-fidelite/lister",
            "/ws/regle-fidelite/lister",
            "/ws/niveau-fidelite/lister",
            "/ws/recompense/lister"
    };

    private static final String[] CONNECTE_POST = {
            "/ws/commande/enregistrer",
            "/ws/ligne-commande/enregistrer",
            "/ws/paiement/enregistrer",
            "/ws/paiement/yengapay/creer",
            "/ws/adresse-utilisateur/enregistrer",
            "/ws/rendez-vous/enregistrer",
            "/ws/appareil-utilisateur/enregistrer"
    };

    private static final String[] CONNECTE_PUT = {
            "/ws/utilisateur/modifier",
            "/ws/commande/modifier",
            "/ws/adresse-utilisateur/modifier",
            "/ws/rendez-vous/modifier",
            "/ws/notification-utilisateur/modifier"
    };

    private static final String[] CONNECTE_DELETE = {
            "/ws/commande/supprimer/*",
            "/ws/adresse-utilisateur/supprimer/*",
            "/ws/notification-utilisateur/supprimer/*"
    };

    public SecurityConfig(JwtRequestFilter jwtRequestFilter, LogoutHandler logoutHandler) {
        this.jwtRequestFilter = jwtRequestFilter;
        this.logoutHandler = logoutHandler;
    }

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http
                .csrf(AbstractHttpConfigurer::disable)
                .cors(Customizer.withDefaults())
                .authorizeHttpRequests(auth -> auth
                        .dispatcherTypeMatchers(DispatcherType.ERROR).permitAll()
                        .requestMatchers(HttpMethod.OPTIONS, "/**").permitAll()
                        .requestMatchers(HttpMethod.GET, PUBLIC_GET).permitAll()
                        .requestMatchers(HttpMethod.POST, PUBLIC_POST).permitAll()
                        .requestMatchers(WEBSOCKET).permitAll()
                        .requestMatchers(HttpMethod.GET, CONNECTE_GET).authenticated()
                        .requestMatchers(HttpMethod.POST, CONNECTE_POST).authenticated()
                        .requestMatchers(HttpMethod.PUT, CONNECTE_PUT).authenticated()
                        .requestMatchers(HttpMethod.DELETE, CONNECTE_DELETE).authenticated()
                        // Attribuer ou retirer un rôle : administrateur uniquement.
                        .requestMatchers(HttpMethod.GET, "/ws/utilisateur-role/**")
                        .hasAnyAuthority(NomRole.ADMIN, NomRole.EMPLOYE)
                        .requestMatchers("/ws/utilisateur-role/**").hasAuthority(NomRole.ADMIN)
                        // Tout le reste de l'API : personnel uniquement.
                        .requestMatchers("/ws/**").hasAnyAuthority(NomRole.ADMIN, NomRole.EMPLOYE)
                        // Hors API (supervision…) : administrateur uniquement.
                        .anyRequest().hasAuthority(NomRole.ADMIN)
                )
                .exceptionHandling(erreurs -> erreurs
                        .authenticationEntryPoint((request, response, ex) -> {
                            response.setStatus(HttpStatus.UNAUTHORIZED.value());
                            ExceptionHandlers.setReponseJson(
                                    ExceptionHandlers.corpsErreur("Session expirée. Reconnectez-vous."), response);
                        })
                        .accessDeniedHandler((request, response, ex) -> {
                            response.setStatus(HttpStatus.FORBIDDEN.value());
                            ExceptionHandlers.setReponseJson(
                                    ExceptionHandlers.corpsErreur(ControleAcces.MESSAGE_REFUS), response);
                        })
                )
                .sessionManagement(sess -> sess.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .addFilterBefore(jwtRequestFilter, UsernamePasswordAuthenticationFilter.class)
                .logout(logout ->
                        logout.logoutUrl("/ws/auth/logout")
                                .addLogoutHandler(logoutHandler)
                                .logoutSuccessHandler((request, response, authentication) -> SecurityContextHolder.clearContext())
                );
        return http.build();
    }
}
