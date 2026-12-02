package com.onea.abcash.security;

import com.onea.abcash.domain.Commande;
import com.onea.abcash.domain.CompteFidelite;
import com.onea.abcash.domain.NotificationUtilisateur;
import com.onea.abcash.enums.NomRole;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.repository.CommandeRepository;
import com.onea.abcash.repository.CompteFideliteRepository;
import com.onea.abcash.repository.NotificationUtilisateurRepository;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;

import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;

/**
 * Contrôle d'accès par propriétaire.
 *
 * <p>Le personnel (ADMIN, EMPLOYE) voit et gère toutes les données. Tout autre
 * compte (client, spécialiste) n'accède qu'à ce qui lui appartient. Les règles
 * par URL de {@link SecurityConfig} décident <em>quels</em> points d'entrée un
 * client peut appeler ; cette classe décide <em>sur quelles lignes</em>.</p>
 */
@Component
public class ControleAcces {

    public static final String MESSAGE_REFUS = "Vous n'avez pas l'autorisation pour cette action.";

    private final CommandeRepository commandeRepository;
    private final CompteFideliteRepository compteFideliteRepository;
    private final NotificationUtilisateurRepository notificationUtilisateurRepository;

    public ControleAcces(CommandeRepository commandeRepository,
                         CompteFideliteRepository compteFideliteRepository,
                         NotificationUtilisateurRepository notificationUtilisateurRepository) {
        this.commandeRepository = commandeRepository;
        this.compteFideliteRepository = compteFideliteRepository;
        this.notificationUtilisateurRepository = notificationUtilisateurRepository;
    }

    public static AccessDeniedException refus() {
        return new AccessDeniedException(MESSAGE_REFUS);
    }

    public static AccessDeniedException refus(String message) {
        return new AccessDeniedException(message);
    }

    public boolean estAdmin() {
        return aRole(NomRole.ADMIN);
    }

    /** ADMIN ou EMPLOYE. */
    public boolean estPersonnel() {
        return aRole(NomRole.ADMIN) || aRole(NomRole.EMPLOYE);
    }

    /** Identifiant de l'utilisateur authentifié ; refus s'il n'y en a pas. */
    public UUID idUtilisateur() {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth != null && auth.getPrincipal() instanceof UtilisateurConnecte connecte
                && connecte.getIdUtilisateur() != null) {
            return connecte.getIdUtilisateur();
        }
        throw refus();
    }

    public boolean estProprietaire(UUID idProprietaire) {
        return idProprietaire != null && idProprietaire.equals(idUtilisateur());
    }

    /** Le personnel passe ; sinon la donnée doit appartenir à l'appelant. */
    public void exigerProprietaire(UUID idProprietaire) {
        if (estPersonnel()) {
            return;
        }
        if (!estProprietaire(idProprietaire)) {
            throw refus();
        }
    }

    /** L'administrateur passe ; sinon il faut agir sur son propre compte. */
    public void exigerSoiOuAdmin(UUID idUtilisateurCible) {
        if (estAdmin()) {
            return;
        }
        if (!estProprietaire(idUtilisateurCible)) {
            throw refus();
        }
    }

    /** Liste complète pour le personnel, sinon les seules lignes de l'appelant. */
    public <T> List<T> restreindre(List<T> tous, Function<T, UUID> proprietaire) {
        if (estPersonnel()) {
            return tous;
        }
        UUID moi = idUtilisateur();
        return tous.stream().filter(ligne -> moi.equals(proprietaire.apply(ligne))).toList();
    }

    /** Données rattachées à une commande (lignes, paiements, historique). */
    public <T> List<T> restreindreParCommande(List<T> tous, Function<T, UUID> idCommande) {
        if (estPersonnel()) {
            return tous;
        }
        Set<UUID> miennes = commandeRepository.findByIdUtilisateur(idUtilisateur()).stream()
                .map(Commande::getIdCommande)
                .collect(Collectors.toSet());
        return tous.stream().filter(ligne -> miennes.contains(idCommande.apply(ligne))).toList();
    }

    /** Données rattachées à un compte de fidélité (transactions). */
    public <T> List<T> restreindreParCompteFidelite(List<T> tous, Function<T, UUID> idCompte) {
        if (estPersonnel()) {
            return tous;
        }
        Set<UUID> miens = compteFideliteRepository.findByIdUtilisateur(idUtilisateur()).stream()
                .map(CompteFidelite::getIdCompteFidelite)
                .collect(Collectors.toSet());
        return tous.stream().filter(ligne -> miens.contains(idCompte.apply(ligne))).toList();
    }

    /** Notifications dont l'appelant est destinataire. */
    public <T> List<T> restreindreParNotification(List<T> toutes, Function<T, UUID> idNotification) {
        if (estPersonnel()) {
            return toutes;
        }
        Set<UUID> miennes = notificationUtilisateurRepository.findByIdUtilisateur(idUtilisateur()).stream()
                .map(NotificationUtilisateur::getIdNotification)
                .collect(Collectors.toSet());
        return toutes.stream().filter(ligne -> miennes.contains(idNotification.apply(ligne))).toList();
    }

    /** Charge une commande en vérifiant qu'elle est accessible à l'appelant. */
    public Commande commandeAccessible(UUID idCommande) {
        if (idCommande == null) {
            throw refus();
        }
        Commande commande = commandeRepository.findById(idCommande)
                .orElseThrow(() -> new EntiteNonConnueException("Commande introuvable", List.of(idCommande.toString())));
        exigerProprietaire(commande.getIdUtilisateur());
        return commande;
    }

    private boolean aRole(String role) {
        Authentication auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth == null || !auth.isAuthenticated()) {
            return false;
        }
        for (GrantedAuthority autorite : auth.getAuthorities()) {
            if (role.equals(autorite.getAuthority())) {
                return true;
            }
        }
        return false;
    }
}
