package com.onea.abcash.security;

import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.userdetails.User;

import java.util.Collection;
import java.util.UUID;

/**
 * Utilisateur authentifié, avec son identifiant en base : les contrôles de
 * propriété n'ont pas à relire l'utilisateur à chaque requête.
 */
public class UtilisateurConnecte extends User {

    private static final long serialVersionUID = 1L;

    private final UUID idUtilisateur;

    public UtilisateurConnecte(UUID idUtilisateur,
                               String telephone,
                               String motDePasse,
                               boolean actif,
                               Collection<? extends GrantedAuthority> authorities) {
        super(telephone, motDePasse, actif, true, true, true, authorities);
        this.idUtilisateur = idUtilisateur;
    }

    public UUID getIdUtilisateur() {
        return idUtilisateur;
    }

    @Override
    public boolean equals(Object autre) {
        return super.equals(autre);
    }

    @Override
    public int hashCode() {
        return super.hashCode();
    }
}
