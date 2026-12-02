package com.onea.abcash.service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.onea.abcash.domain.Commande;
import com.onea.abcash.domain.Livraison;
import com.onea.abcash.domain.Paiement;
import com.onea.abcash.domain.SuiviLivraison;
import com.onea.abcash.domain.Utilisateur;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.CommandeDto;
import com.onea.abcash.presentation.dto.LivraisonStatutRequest;
import com.onea.abcash.presentation.dto.TourneeLivraisonDto;
import com.onea.abcash.repository.CommandeRepository;
import com.onea.abcash.repository.LivraisonRepository;
import com.onea.abcash.repository.PaiementRepository;
import com.onea.abcash.repository.SuiviLivraisonRepository;
import com.onea.abcash.repository.UtilisateurRepository;
import com.onea.abcash.facade.CommandeFacade;
import com.onea.abcash.security.SecurityUtils;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.time.OffsetDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Set;
import java.util.UUID;

@Service
public class LivreurTourneeService {

    private static final Set<String> TERMINES = Set.of("LIVREE", "ECHEC_ABSENT", "ECHEC_ADRESSE");
    private static final Set<String> STATUTS = Set.of(
            "PRISE_EN_CHARGE", "EN_ROUTE", "ARRIVE", "LIVREE", "ECHEC_ABSENT", "ECHEC_ADRESSE");

    private final LivraisonRepository livraisonRepository;
    private final CommandeRepository commandeRepository;
    private final CommandeFacade commandeFacade;
    private final UtilisateurRepository utilisateurRepository;
    private final PaiementRepository paiementRepository;
    private final SuiviLivraisonRepository suiviLivraisonRepository;
    private final ObjectMapper objectMapper;
    private final RealtimePublisher realtimePublisher;

    public LivreurTourneeService(
            LivraisonRepository livraisonRepository,
            CommandeRepository commandeRepository,
            CommandeFacade commandeFacade,
            UtilisateurRepository utilisateurRepository,
            PaiementRepository paiementRepository,
            SuiviLivraisonRepository suiviLivraisonRepository,
            ObjectMapper objectMapper,
            RealtimePublisher realtimePublisher) {
        this.livraisonRepository = livraisonRepository;
        this.commandeRepository = commandeRepository;
        this.commandeFacade = commandeFacade;
        this.utilisateurRepository = utilisateurRepository;
        this.paiementRepository = paiementRepository;
        this.suiviLivraisonRepository = suiviLivraisonRepository;
        this.objectMapper = objectMapper;
        this.realtimePublisher = realtimePublisher;
    }

    @Transactional
    public List<TourneeLivraisonDto> lister() {
        Utilisateur livreur = livreurConnecte();
        assurerLivraisons();
        List<TourneeLivraisonDto> tours = new ArrayList<>();
        for (Livraison livraison : livraisonRepository.findAll()) {
            TourneeLivraisonDto dto = decrire(livraison, livreur);
            if (dto.isMienne() || (!dto.isHistorique() && estLibre(livraison))) {
                tours.add(dto);
            }
        }
        return tours;
    }

    @Transactional
    public TourneeLivraisonDto prendre(UUID idLivraison) {
        Utilisateur livreur = livreurConnecte();
        Livraison livraison = charger(idLivraison);
        if (!estLibre(livraison) && !memeTelephone(livraison.getTelephoneLivreur(), livreur.getTelephone())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Cette course est déjà prise.");
        }
        livraison.setNomLivreur((livreur.getPrenom() + " " + livreur.getNom()).trim());
        livraison.setTelephoneLivreur(livreur.getTelephone());
        livraison.setStatutLivraison("PRISE_EN_CHARGE");
        livraison.setDatePriseEnCharge(OffsetDateTime.now());
        livraisonRepository.save(livraison);
        suivre(livraison, "PRISE_EN_CHARGE", null, null, "Prise en charge");
        majCommande(livraison.getIdCommande(), "EN_PREPARATION");
        publierLivraison(livraison);
        return decrire(livraison, livreur);
    }

    @Transactional
    public TourneeLivraisonDto changerStatut(UUID idLivraison, LivraisonStatutRequest request) {
        Utilisateur livreur = livreurConnecte();
        Livraison livraison = charger(idLivraison);
        if (!memeTelephone(livraison.getTelephoneLivreur(), livreur.getTelephone())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Cette course n'est pas la vôtre.");
        }
        String statut = request.getStatut() == null ? "" : request.getStatut().trim().toUpperCase();
        if (!STATUTS.contains(statut)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Statut de livraison inconnu.");
        }
        livraison.setStatutLivraison(statut);
        if ("LIVREE".equals(statut)) {
            livraison.setDateLivraison(OffsetDateTime.now());
            if (Boolean.TRUE.equals(request.getPaiementEncaisse())) {
                encaisser(livraison.getIdCommande());
            }
        }
        livraisonRepository.save(livraison);
        suivre(livraison, statut, request.getLatitude(), request.getLongitude(), request.getCommentaire());
        majCommande(livraison.getIdCommande(), statutCommande(statut));
        publierLivraison(livraison);
        return decrire(livraison, livreur);
    }

    private void assurerLivraisons() {
        boolean nouvelles = false;
        for (Commande commande : commandeRepository.findAll()) {
            if (!"LIVRAISON".equalsIgnoreCase(commande.getModeReception())) {
                continue;
            }
            if (livraisonRepository.findByIdCommande(commande.getIdCommande()).isPresent()) {
                continue;
            }
            Livraison livraison = new Livraison();
            livraison.setIdCommande(commande.getIdCommande());
            livraison.setAdresseLivraison(adresse(commande));
            livraison.setFrais(commande.getFraisLivraison() == null ? 0L : commande.getFraisLivraison());
            livraison.setStatutLivraison("EN_PREPARATION");
            livraison.setDateCreation(OffsetDateTime.now());
            livraisonRepository.save(livraison);
            nouvelles = true;
        }
        if (nouvelles) {
            realtimePublisher.livreur("COURIER_TOURS");
        }
    }

    private void publierLivraison(Livraison livraison) {
        realtimePublisher.livreur("COURIER_TOURS");
        commandeRepository.findById(livraison.getIdCommande())
                .ifPresent(commande -> realtimePublisher.utilisateur(commande.getIdUtilisateur(), "ORDERS"));
        realtimePublisher.admin("ADMIN_SYNC");
    }

    private TourneeLivraisonDto decrire(Livraison livraison, Utilisateur livreur) {
        Commande commande = commandeRepository.findById(livraison.getIdCommande()).orElse(null);
        TourneeLivraisonDto dto = new TourneeLivraisonDto();
        dto.setIdLivraison(livraison.getIdLivraison());
        dto.setIdCommande(livraison.getIdCommande());
        dto.setStatutLivraison(livraison.getStatutLivraison());
        dto.setAdresse(livraison.getAdresseLivraison());
        boolean mienne = memeTelephone(livraison.getTelephoneLivreur(), livreur.getTelephone());
        dto.setMienne(mienne);
        dto.setHistorique(mienne && TERMINES.contains(livraison.getStatutLivraison()));
        if (commande == null) {
            dto.setMontantTotal(0L);
            return dto;
        }
        dto.setNumeroCommande(commande.getNumeroCommande());
        dto.setMontantTotal(commande.getMontantTotal() == null ? 0L : commande.getMontantTotal());
        remplirClient(dto, commande);
        remplirPaiement(dto, commande.getIdCommande());
        return dto;
    }

    private void remplirClient(TourneeLivraisonDto dto, Commande commande) {
        JsonNode livraison = noeud(commande.getCommentaire(), "livraison");
        JsonNode client = noeud(commande.getCommentaire(), "client");
        if (livraison != null) {
            dto.setQuartier(texte(livraison, "quartier"));
            String rue = texte(livraison, "rue");
            if (rue != null && !rue.isBlank()) {
                dto.setAdresse(rue);
            }
            dto.setLatitude(nombre(livraison, "latitude"));
            dto.setLongitude(nombre(livraison, "longitude"));
        }
        String prenom = client == null ? null : texte(client, "prenom");
        String nom = client == null ? null : texte(client, "nom");
        String telephone = client == null ? null : texte(client, "telephone");
        if ((prenom == null || nom == null || telephone == null) && commande.getIdUtilisateur() != null) {
            utilisateurRepository.findById(commande.getIdUtilisateur()).ifPresent(user -> {
                if (dto.getClientNom() == null) {
                    dto.setClientNom((user.getPrenom() + " " + user.getNom()).trim());
                }
                if (dto.getClientTelephone() == null) {
                    dto.setClientTelephone(user.getTelephone());
                }
            });
        }
        if (prenom != null || nom != null) {
            dto.setClientNom(((prenom == null ? "" : prenom) + " " + (nom == null ? "" : nom)).trim());
        }
        if (telephone != null) {
            dto.setClientTelephone(telephone);
        }
    }

    private void remplirPaiement(TourneeLivraisonDto dto, UUID idCommande) {
        List<Paiement> paiements = paiementRepository.findByIdCommande(idCommande);
        boolean regle = paiements.stream().anyMatch(p -> "PAYE".equalsIgnoreCase(p.getStatut()));
        boolean livraison = paiements.stream()
                .anyMatch(p -> "PAIEMENT_LIVRAISON".equalsIgnoreCase(p.getModePaiement()));
        dto.setPaiementRegle(regle);
        dto.setPaiementALaLivraison(livraison || !regle);
    }

    private void encaisser(UUID idCommande) {
        List<Paiement> paiements = paiementRepository.findByIdCommande(idCommande);
        boolean touche = false;
        for (Paiement paiement : paiements) {
            if ("PAYE".equalsIgnoreCase(paiement.getStatut())) {
                continue;
            }
            paiement.setStatut("PAYE");
            paiement.setDatePaiement(OffsetDateTime.now());
            paiementRepository.save(paiement);
            touche = true;
        }
        if (!touche && paiements.isEmpty()) {
            Commande commande = commandeRepository.findById(idCommande).orElse(null);
            if (commande == null) {
                return;
            }
            Paiement paiement = new Paiement();
            paiement.setIdCommande(idCommande);
            paiement.setReferencePaiement("LIV-" + UUID.randomUUID().toString().substring(0, 8));
            paiement.setModePaiement("PAIEMENT_LIVRAISON");
            paiement.setMontant(commande.getMontantTotal() == null ? 0L : commande.getMontantTotal());
            paiement.setStatut("PAYE");
            paiement.setDatePaiement(OffsetDateTime.now());
            paiement.setDateCreation(OffsetDateTime.now());
            paiementRepository.save(paiement);
        }
    }

    private void suivre(Livraison livraison, String statut, Double latitude, Double longitude, String commentaire) {
        SuiviLivraison suivi = new SuiviLivraison();
        suivi.setIdLivraison(livraison.getIdLivraison());
        suivi.setStatut(statut);
        String note = commentaire == null ? "" : commentaire.trim();
        if (latitude != null && longitude != null) {
            // WKT PostGIS : POINT(longitude latitude)
            suivi.setCoordonnees("POINT(" + longitude + " " + latitude + ")");
            String gps = latitude + "," + longitude;
            note = note.isEmpty() ? gps : note + " | " + gps;
        }
        suivi.setCommentaire(note.isEmpty() ? null : note);
        suivi.setDateSuivi(OffsetDateTime.now());
        suiviLivraisonRepository.save(suivi);
    }

    private void majCommande(UUID idCommande, String statut) {
        if (statut == null) {
            return;
        }
        CommandeDto dto = new CommandeDto();
        dto.setIdCommande(idCommande);
        dto.setStatutCommande(statut);
        commandeFacade.modifier(dto);
    }

    private String statutCommande(String statutLivraison) {
        return switch (statutLivraison) {
            case "PRISE_EN_CHARGE" -> "EN_PREPARATION";
            case "EN_ROUTE", "ARRIVE" -> "EN_COURS_DE_LIVRAISON";
            case "LIVREE" -> "LIVREE";
            default -> null;
        };
    }

    private Livraison charger(UUID id) {
        return livraisonRepository.findById(id)
                .orElseThrow(() -> new EntiteNonConnueException("Livraison introuvable", List.of(id.toString())));
    }

    private Utilisateur livreurConnecte() {
        String telephone = SecurityUtils.lireLoginUtilisateurConnecte();
        return utilisateurRepository.findByTelephone(telephone)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Session livreur introuvable."));
    }

    private boolean estLibre(Livraison livraison) {
        return livraison.getTelephoneLivreur() == null || livraison.getTelephoneLivreur().isBlank();
    }

    private boolean memeTelephone(String a, String b) {
        String gauche = chiffres(a);
        String droite = chiffres(b);
        return !gauche.isEmpty() && gauche.equals(droite);
    }

    private String chiffres(String valeur) {
        if (valeur == null) {
            return "";
        }
        return valeur.replaceAll("\\D", "");
    }

    private String adresse(Commande commande) {
        JsonNode livraison = noeud(commande.getCommentaire(), "livraison");
        if (livraison == null) {
            return "Adresse à confirmer auprès du client";
        }
        String rue = texte(livraison, "rue");
        String quartier = texte(livraison, "quartier");
        if (rue != null && !rue.isBlank()) {
            if (quartier != null && !quartier.isBlank() && !rue.toLowerCase().contains(quartier.toLowerCase())) {
                return rue + " · " + quartier;
            }
            return rue;
        }
        if (quartier != null && !quartier.isBlank()) {
            return quartier;
        }
        return "Adresse à confirmer auprès du client";
    }

    private JsonNode noeud(String json, String champ) {
        if (json == null || json.isBlank()) {
            return null;
        }
        try {
            JsonNode root = objectMapper.readTree(json);
            JsonNode node = root.get(champ);
            return node != null && node.isObject() ? node : null;
        } catch (Exception e) {
            return null;
        }
    }

    private String texte(JsonNode node, String champ) {
        JsonNode value = node.get(champ);
        if (value == null || value.isNull()) {
            return null;
        }
        String text = value.asText();
        return text == null || text.isBlank() ? null : text;
    }

    private Double nombre(JsonNode node, String champ) {
        JsonNode value = node.get(champ);
        if (value == null || value.isNull() || !value.isNumber()) {
            return null;
        }
        return value.asDouble();
    }
}
