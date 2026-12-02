package com.onea.abcash.security;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;
import org.springframework.web.server.ResponseStatusException;

import java.util.Locale;
import java.util.concurrent.ConcurrentHashMap;

/**
 * Frein aux attaques par force brute sur la connexion : au-delà de
 * {@value #ECHECS_MAX} mots de passe faux en {@value #FENETRE_MINUTES} minutes
 * pour un même numéro, les tentatives sont refusées jusqu'à la fin de la fenêtre.
 *
 * <p>En mémoire (une seule instance de l'API). nginx limite en plus le débit
 * par adresse IP sur /ws/securite/.</p>
 */
@Component
public class LimiteurConnexion {

    static final int ECHECS_MAX = 8;
    static final int FENETRE_MINUTES = 15;
    private static final long FENETRE_MS = FENETRE_MINUTES * 60_000L;
    private static final int TAILLE_MAX = 50_000;

    private static final class Compteur {
        long debut;
        int echecs;
    }

    private final ConcurrentHashMap<String, Compteur> compteurs = new ConcurrentHashMap<>();

    /** Refuse (HTTP 429) si le numéro est temporairement bloqué. */
    public void verifier(String telephone) {
        Compteur compteur = compteurs.get(cle(telephone));
        if (compteur == null) {
            return;
        }
        synchronized (compteur) {
            if (expire(compteur)) {
                return;
            }
            if (compteur.echecs >= ECHECS_MAX) {
                throw new ResponseStatusException(HttpStatus.TOO_MANY_REQUESTS,
                        "Trop de tentatives. Réessayez dans quelques minutes.");
            }
        }
    }

    public void echec(String telephone) {
        if (compteurs.size() > TAILLE_MAX) {
            compteurs.values().removeIf(this::expire);
            if (compteurs.size() > TAILLE_MAX) {
                compteurs.clear();
            }
        }
        Compteur compteur = compteurs.computeIfAbsent(cle(telephone), k -> new Compteur());
        synchronized (compteur) {
            long maintenant = System.currentTimeMillis();
            if (compteur.debut == 0 || maintenant - compteur.debut > FENETRE_MS) {
                compteur.debut = maintenant;
                compteur.echecs = 0;
            }
            compteur.echecs++;
        }
    }

    public void succes(String telephone) {
        compteurs.remove(cle(telephone));
    }

    private boolean expire(Compteur compteur) {
        return System.currentTimeMillis() - compteur.debut > FENETRE_MS;
    }

    private static String cle(String telephone) {
        return telephone == null ? "" : telephone.trim().toLowerCase(Locale.ROOT);
    }
}
