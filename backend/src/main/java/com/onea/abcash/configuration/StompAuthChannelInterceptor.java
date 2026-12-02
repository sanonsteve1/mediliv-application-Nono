package com.onea.abcash.configuration;

import com.onea.abcash.enums.NomRole;
import com.onea.abcash.security.JwtTokenUtils;
import com.onea.abcash.security.UtilisateurConnecte;
import org.springframework.messaging.Message;
import org.springframework.messaging.MessageChannel;
import org.springframework.messaging.simp.stomp.StompCommand;
import org.springframework.messaging.simp.stomp.StompHeaderAccessor;
import org.springframework.messaging.support.ChannelInterceptor;
import org.springframework.messaging.support.MessageHeaderAccessor;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.stereotype.Component;

import java.util.List;
import java.util.Map;
import java.util.UUID;

@Component
public class StompAuthChannelInterceptor implements ChannelInterceptor {

    private static final String SESSION_USER_ID = "medilivUserId";
    private static final String SESSION_ROLES = "medilivRoles";

    private final JwtTokenUtils jwtTokenUtils;
    private final UserDetailsService userDetailsService;

    public StompAuthChannelInterceptor(JwtTokenUtils jwtTokenUtils, UserDetailsService userDetailsService) {
        this.jwtTokenUtils = jwtTokenUtils;
        this.userDetailsService = userDetailsService;
    }

    @Override
    public Message<?> preSend(Message<?> message, MessageChannel channel) {
        StompHeaderAccessor accessor = MessageHeaderAccessor.getAccessor(message, StompHeaderAccessor.class);
        if (accessor == null) {
            return message;
        }

        if (StompCommand.CONNECT.equals(accessor.getCommand())) {
            String bearer = accessor.getFirstNativeHeader("Authorization");
            if (bearer == null || !bearer.startsWith("Bearer ")) {
                throw new IllegalArgumentException("Jeton d'authentification requis.");
            }
            String jwt = bearer.substring(7).trim();
            UserDetails user;
            try {
                String telephone = jwtTokenUtils.getUsernameFromToken(jwt);
                user = userDetailsService.loadUserByUsername(telephone);
                if (!user.isEnabled() || !jwtTokenUtils.isTokenValid(jwt, user)) {
                    throw new IllegalArgumentException("Session expirée.");
                }
            } catch (IllegalArgumentException e) {
                throw e;
            } catch (RuntimeException e) {
                throw new IllegalArgumentException("Session expirée.");
            }
            // Identité et rôles lus en base, jamais dans le contenu du jeton.
            UUID userId = user instanceof UtilisateurConnecte connecte
                    ? connecte.getIdUtilisateur()
                    : jwtTokenUtils.getUserIdFromToken(jwt);
            List<String> roles = user.getAuthorities().stream().map(GrantedAuthority::getAuthority).toList();
            Map<String, Object> session = accessor.getSessionAttributes();
            if (userId != null && session != null) {
                session.put(SESSION_USER_ID, userId.toString());
                session.put(SESSION_ROLES, roles);
            }
            accessor.setUser(new UsernamePasswordAuthenticationToken(user, null, user.getAuthorities()));
            return message;
        }

        if (StompCommand.SUBSCRIBE.equals(accessor.getCommand())) {
            String destination = accessor.getDestination();
            if (destination == null) {
                throw new IllegalArgumentException("Destination invalide.");
            }
            Map<String, Object> session = accessor.getSessionAttributes();
            if (session == null) {
                throw new IllegalArgumentException("Session WebSocket introuvable.");
            }
            String userId = (String) session.get(SESSION_USER_ID);
            @SuppressWarnings("unchecked")
            List<String> roles = (List<String>) session.get(SESSION_ROLES);
            if (!autorise(destination, userId, roles)) {
                throw new IllegalArgumentException("Abonnement non autorisé.");
            }
        }

        // Le canal ne sert qu'à recevoir : un client ne peut rien publier
        // (sinon il pourrait diffuser de faux événements aux autres abonnés).
        if (StompCommand.SEND.equals(accessor.getCommand())) {
            throw new IllegalArgumentException("Publication non autorisée.");
        }
        return message;
    }

    private boolean autorise(String destination, String userId, List<String> roles) {
        if (userId != null && destination.equals("/topic/user/" + userId)) {
            return true;
        }
        if (destination.equals("/topic/employe")
                && roles != null
                && roles.stream().anyMatch(r -> NomRole.EMPLOYE.equalsIgnoreCase(r) || NomRole.ADMIN.equalsIgnoreCase(r))) {
            return true;
        }
        return destination.equals("/topic/admin")
                && roles != null
                && roles.stream().anyMatch(NomRole.ADMIN::equalsIgnoreCase);
    }
}
