package com.onea.abcash.service;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ArrayNode;
import com.fasterxml.jackson.databind.node.ObjectNode;
import com.onea.abcash.configuration.YengaPayProperties;
import com.onea.abcash.domain.Commande;
import com.onea.abcash.domain.HistoriqueStatutCommande;
import com.onea.abcash.domain.LigneCommande;
import com.onea.abcash.domain.Paiement;
import com.onea.abcash.domain.Produit;
import com.onea.abcash.domain.Utilisateur;
import com.onea.abcash.exception.YengaPayException;
import com.onea.abcash.presentation.dto.YengaPayCheckoutResponse;
import com.onea.abcash.presentation.dto.YengaPayStatusResponse;
import com.onea.abcash.repository.CommandeRepository;
import com.onea.abcash.repository.HistoriqueStatutCommandeRepository;
import com.onea.abcash.repository.LigneCommandeRepository;
import com.onea.abcash.repository.PaiementRepository;
import com.onea.abcash.repository.ProduitRepository;
import com.onea.abcash.repository.UtilisateurRepository;
import com.onea.abcash.security.SecurityUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.support.TransactionTemplate;
import org.springframework.web.server.ResponseStatusException;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.time.Duration;
import java.time.OffsetDateTime;
import java.time.format.DateTimeFormatter;
import java.util.HexFormat;
import java.util.List;
import java.util.Locale;
import java.util.Optional;
import java.util.UUID;

@Service
public class YengaPayService {

    private static final Logger log = LoggerFactory.getLogger(YengaPayService.class);
    private static final DateTimeFormatter STAMP = DateTimeFormatter.ofPattern("yyyyMMddHHmmss");

    private final YengaPayProperties properties;
    private final CommandeRepository commandeRepository;
    private final LigneCommandeRepository ligneCommandeRepository;
    private final PaiementRepository paiementRepository;
    private final ProduitRepository produitRepository;
    private final UtilisateurRepository utilisateurRepository;
    private final HistoriqueStatutCommandeRepository historiqueRepository;
    private final ObjectMapper objectMapper;
    private final IntegriteCommandeService integriteCommandeService;
    private final TransactionTemplate tx;
    private final HttpClient httpClient = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(15))
            .build();

    public YengaPayService(YengaPayProperties properties,
                           CommandeRepository commandeRepository,
                           LigneCommandeRepository ligneCommandeRepository,
                           PaiementRepository paiementRepository,
                           ProduitRepository produitRepository,
                           UtilisateurRepository utilisateurRepository,
                           HistoriqueStatutCommandeRepository historiqueRepository,
                           ObjectMapper objectMapper,
                           PlatformTransactionManager transactionManager,
                           IntegriteCommandeService integriteCommandeService) {
        this.integriteCommandeService = integriteCommandeService;
        this.properties = properties;
        this.commandeRepository = commandeRepository;
        this.ligneCommandeRepository = ligneCommandeRepository;
        this.paiementRepository = paiementRepository;
        this.produitRepository = produitRepository;
        this.utilisateurRepository = utilisateurRepository;
        this.historiqueRepository = historiqueRepository;
        this.objectMapper = objectMapper;
        this.tx = new TransactionTemplate(transactionManager);
    }

    public YengaPayCheckoutResponse creer(UUID idCommande, String modePaiement) {
        exigerConfiguration();
        String mode = normaliserMode(modePaiement);
        Commande commande = tx.execute(status -> chargerCommandeDuClient(idCommande));
        if (commande == null) {
            throw new YengaPayException(HttpStatus.NOT_FOUND, "Commande introuvable");
        }
        // Le montant envoyé au prestataire doit couvrir les articles au prix
        // de vente en vigueur : il n'est pas cru sur la seule foi du client.
        try {
            integriteCommandeService.verifierMontants(commande);
        } catch (ResponseStatusException e) {
            throw new YengaPayException(HttpStatus.BAD_REQUEST,
                    e.getReason() == null ? "Montant de commande invalide." : e.getReason());
        }

        List<LigneCommande> lignes = tx.execute(status -> ligneCommandeRepository.findByIdCommande(commande.getIdCommande()));
        if (lignes == null) {
            lignes = List.of();
        }

        String reference = "MEDILIV-" + commande.getIdCommande().toString().substring(0, 8) + "-" + STAMP.format(OffsetDateTime.now());
        ObjectNode body = objectMapper.createObjectNode();
        body.put("paymentAmount", commande.getMontantTotal() == null ? 0L : commande.getMontantTotal());
        body.put("reference", reference);
        body.set("articles", articles(commande, lignes));

        String url = trimBase() + "/api/v1/groups/" + properties.getGroupId()
                + "/payment-intent/" + properties.getProjectId();
        log.info("YengaPay create reference={} montant={}", reference, commande.getMontantTotal());

        JsonNode remote = postJson(url, body);
        String checkoutUrl = text(remote, "checkoutPageUrlWithPaymentToken");
        if (checkoutUrl == null || checkoutUrl.isBlank()) {
            String message = text(remote, "message");
            if (message == null) {
                message = text(remote, "error");
            }
            throw new YengaPayException(HttpStatus.BAD_GATEWAY,
                    message == null ? "YengaPay n'a pas renvoyé de page de paiement." : message);
        }
        String intentId = firstText(remote, "id", "paymentIntentId", "transactionId");

        Paiement paiement = tx.execute(status -> enregistrerIntention(commande, mode, reference, intentId));
        if (paiement == null) {
            throw new YengaPayException(HttpStatus.INTERNAL_SERVER_ERROR, "Impossible d'enregistrer le paiement.");
        }

        YengaPayCheckoutResponse response = new YengaPayCheckoutResponse();
        response.setPaiementId(paiement.getIdPaiement());
        response.setIdCommande(commande.getIdCommande());
        response.setCheckoutUrl(checkoutUrl);
        response.setReference(reference);
        response.setTransactionId(intentId);
        response.setStatut(paiement.getStatut());
        return response;
    }

    public YengaPayStatusResponse statut(UUID paiementId) {
        Paiement paiement = tx.execute(status -> paiementDuClient(paiementId));
        if (paiement == null) {
            throw new YengaPayException(HttpStatus.NOT_FOUND, "Paiement introuvable");
        }
        if (estOuvert(paiement.getStatut()) && notBlank(paiement.getReferenceExterne()) && properties.isConfigured()) {
            UUID paiementIdOuvert = paiement.getIdPaiement();
            JsonNode remote = getJson(statusUrl(paiement.getReferenceExterne()));
            if (remote != null) {
                String distant = firstText(remote, "status", "paymentStatus");
                String txId = firstText(remote, "transactionId", "id");
                Paiement misAJour = tx.execute(s -> appliquerStatut(paiementIdOuvert, distant, txId));
                if (misAJour != null) {
                    paiement = misAJour;
                }
            }
        }
        return toStatus(paiement);
    }

    public YengaPayStatusResponse webhook(String rawBody, String receivedHash) {
        if (!notBlank(properties.getWebhookSecret())) {
            throw new YengaPayException(HttpStatus.SERVICE_UNAVAILABLE, "Webhook YengaPay non configuré.");
        }
        String expected = hmacSha256(properties.getWebhookSecret(), rawBody == null ? "" : rawBody);
        if (!constantTimeEquals(expected, receivedHash)) {
            throw new YengaPayException(HttpStatus.UNAUTHORIZED, "Signature du webhook invalide.");
        }
        JsonNode data;
        try {
            data = objectMapper.readTree(rawBody);
        } catch (Exception e) {
            throw new YengaPayException(HttpStatus.BAD_REQUEST, "JSON invalide.");
        }
        String reference = text(data, "reference");
        if (!notBlank(reference)) {
            throw new YengaPayException(HttpStatus.BAD_REQUEST, "Référence manquante.");
        }
        String paymentStatus = text(data, "paymentStatus");
        String transactionId = text(data, "transactionId");
        Paiement paiement = tx.execute(status -> {
            Paiement found = paiementRepository.findByReferencePaiement(reference)
                    .orElseThrow(() -> new YengaPayException(HttpStatus.NOT_FOUND, "Paiement non trouvé"));
            return appliquerStatut(found.getIdPaiement(), paymentStatus, transactionId);
        });
        log.info("Webhook YengaPay reference={} statut={}", reference, paiement == null ? null : paiement.getStatut());
        return toStatus(paiement);
    }

    private Paiement enregistrerIntention(Commande commande, String mode, String reference, String intentId) {
        List<Paiement> existants = paiementRepository.findByIdCommande(commande.getIdCommande());
        boolean dejaPaye = existants.stream().anyMatch(p -> "PAYE".equals(p.getStatut()));
        if (dejaPaye) {
            throw new YengaPayException(HttpStatus.BAD_REQUEST, "Cette commande a déjà été payée.");
        }
        Paiement paiement = existants.stream()
                .filter(p -> estOuvert(p.getStatut()))
                .findFirst()
                .orElseGet(Paiement::new);
        if (paiement.getIdPaiement() == null) {
            paiement.setDateCreation(OffsetDateTime.now());
        }
        paiement.setIdCommande(commande.getIdCommande());
        paiement.setReferencePaiement(reference);
        paiement.setModePaiement(mode);
        paiement.setMontant(commande.getMontantTotal() == null ? 0L : commande.getMontantTotal());
        paiement.setStatut("EN_COURS");
        paiement.setReferenceExterne(limit(intentId, 150));
        return paiementRepository.save(paiement);
    }

    private Paiement appliquerStatut(UUID paiementId, String yengaStatus, String transactionId) {
        Paiement paiement = paiementRepository.findById(paiementId)
                .orElseThrow(() -> new YengaPayException(HttpStatus.NOT_FOUND, "Paiement introuvable"));
        String local = mapperStatut(yengaStatus);
        if ("PAYE".equals(local) && !"PAYE".equals(paiement.getStatut())) {
            paiement.setStatut("PAYE");
            paiement.setDatePaiement(OffsetDateTime.now());
            confirmerCommande(paiement.getIdCommande());
        } else if ("ECHEC".equals(local) && estOuvert(paiement.getStatut())) {
            paiement.setStatut("ECHEC");
        }
        if (notBlank(transactionId) && !notBlank(paiement.getReferenceExterne())) {
            paiement.setReferenceExterne(limit(transactionId, 150));
        }
        return paiementRepository.save(paiement);
    }

    private void confirmerCommande(UUID idCommande) {
        Commande commande = commandeRepository.findById(idCommande).orElse(null);
        if (commande == null || "CONFIRMEE".equals(commande.getStatutCommande())) {
            return;
        }
        String ancien = commande.getStatutCommande();
        commande.setStatutCommande("CONFIRMEE");
        commandeRepository.save(commande);
        HistoriqueStatutCommande hist = new HistoriqueStatutCommande();
        hist.setIdCommande(idCommande);
        hist.setAncienStatut(ancien);
        hist.setNouveauStatut("CONFIRMEE");
        hist.setCommentaire("Paiement YengaPay confirmé");
        hist.setIdUtilisateur(commande.getIdUtilisateur());
        hist.setDateChangement(OffsetDateTime.now());
        historiqueRepository.save(hist);
    }

    private Commande chargerCommandeDuClient(UUID idCommande) {
        if (idCommande == null) {
            throw new YengaPayException(HttpStatus.BAD_REQUEST, "idCommande est requis.");
        }
        Utilisateur client = clientConnecte();
        Commande commande = commandeRepository.findById(idCommande)
                .orElseThrow(() -> new YengaPayException(HttpStatus.NOT_FOUND, "Commande introuvable"));
        if (!client.getIdUtilisateur().equals(commande.getIdUtilisateur())) {
            throw new YengaPayException(HttpStatus.FORBIDDEN, "Cette commande ne vous appartient pas.");
        }
        return commande;
    }

    private Paiement paiementDuClient(UUID paiementId) {
        Utilisateur client = clientConnecte();
        Paiement paiement = paiementRepository.findById(paiementId)
                .orElseThrow(() -> new YengaPayException(HttpStatus.NOT_FOUND, "Paiement introuvable"));
        Commande commande = commandeRepository.findById(paiement.getIdCommande())
                .orElseThrow(() -> new YengaPayException(HttpStatus.NOT_FOUND, "Commande introuvable"));
        if (!client.getIdUtilisateur().equals(commande.getIdUtilisateur())) {
            throw new YengaPayException(HttpStatus.FORBIDDEN, "Ce paiement ne vous appartient pas.");
        }
        return paiement;
    }

    private Utilisateur clientConnecte() {
        String login = SecurityUtils.lireLoginUtilisateurConnecte();
        return utilisateurRepository.findByTelephone(login)
                .orElseThrow(() -> new YengaPayException(HttpStatus.UNAUTHORIZED, "Session expirée. Reconnectez-vous."));
    }

    private ArrayNode articles(Commande commande, List<LigneCommande> lignes) {
        ArrayNode articles = objectMapper.createArrayNode();
        long total = 0L;
        for (LigneCommande ligne : lignes) {
            int qty = ligne.getQuantite() == null || ligne.getQuantite() < 1 ? 1 : ligne.getQuantite();
            long lineTotal = ligne.getMontantLigne() == null ? 0L : ligne.getMontantLigne();
            String nom = ligne.getDesignationProduit() == null ? "Produit" : ligne.getDesignationProduit();
            ObjectNode article = articles.addObject();
            article.put("title", limit(nom + " × " + qty, 180));
            article.put("description", limit(nom + " - quantité : " + qty, 500));
            article.put("price", lineTotal);
            ArrayNode pictures = article.putArray("pictures");
            imageProduit(ligne.getIdProduit()).ifPresent(pictures::add);
            total += lineTotal;
        }
        long frais = "LIVRAISON".equalsIgnoreCase(commande.getModeReception()) && commande.getFraisLivraison() != null
                ? commande.getFraisLivraison()
                : 0L;
        if (frais > 0) {
            ObjectNode livraison = articles.addObject();
            livraison.put("title", "Frais de livraison");
            livraison.put("description", "Livraison à domicile");
            livraison.put("price", frais);
            livraison.putArray("pictures");
            total += frais;
        }
        long attendu = commande.getMontantTotal() == null ? 0L : commande.getMontantTotal();
        if (articles.isEmpty()) {
            ObjectNode seul = articles.addObject();
            seul.put("title", "Commande " + commande.getNumeroCommande());
            seul.put("description", "Commande Mediliv");
            seul.put("price", attendu);
            seul.putArray("pictures");
        } else if (attendu != total) {
            log.warn("YengaPay écart articles={} commande={}", total, attendu);
            if (attendu > total) {
                ObjectNode ajustement = articles.addObject();
                ajustement.put("title", "Complément commande");
                ajustement.put("description", "Ajustement du montant à payer");
                ajustement.put("price", attendu - total);
                ajustement.putArray("pictures");
            }
        }
        return articles;
    }

    private Optional<String> imageProduit(UUID idProduit) {
        if (idProduit == null) {
            return Optional.empty();
        }
        return produitRepository.findById(idProduit)
                .map(Produit::getImagePrincipale)
                .filter(YengaPayService::notBlank)
                .filter(url -> url.startsWith("http://") || url.startsWith("https://"));
    }

    private JsonNode postJson(String url, JsonNode body) {
        try {
            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create(url))
                    .timeout(Duration.ofSeconds(30))
                    .header("Content-Type", "application/json")
                    .header("x-api-key", properties.getApiKey())
                    .POST(HttpRequest.BodyPublishers.ofString(objectMapper.writeValueAsString(body)))
                    .build();
            HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());
            if (response.statusCode() < 200 || response.statusCode() >= 300) {
                log.warn("YengaPay HTTP {} {}", response.statusCode(), limit(response.body(), 300));
                throw new YengaPayException(HttpStatus.BAD_GATEWAY, "YengaPay a refusé la création du paiement.");
            }
            return objectMapper.readTree(response.body());
        } catch (YengaPayException e) {
            throw e;
        } catch (Exception e) {
            log.warn("Appel YengaPay impossible: {}", e.getMessage());
            throw new YengaPayException(HttpStatus.BAD_GATEWAY, "Impossible de joindre YengaPay.");
        }
    }

    private JsonNode getJson(String url) {
        try {
            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create(url))
                    .timeout(Duration.ofSeconds(15))
                    .header("x-api-key", properties.getApiKey())
                    .GET()
                    .build();
            HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());
            if (response.statusCode() != 200) {
                log.info("Statut YengaPay indisponible HTTP {}", response.statusCode());
                return null;
            }
            return objectMapper.readTree(response.body());
        } catch (Exception e) {
            log.info("Statut YengaPay indisponible: {}", e.getMessage());
            return null;
        }
    }

    private String statusUrl(String paymentIntentId) {
        return trimBase() + "/api/v1/groups/" + properties.getGroupId()
                + "/projects/" + properties.getProjectId()
                + "/direct-payment/status/" + paymentIntentId;
    }

    private void exigerConfiguration() {
        if (!properties.isConfigured()) {
            throw new YengaPayException(HttpStatus.SERVICE_UNAVAILABLE,
                    "YengaPay n'est pas configuré sur le serveur.");
        }
    }

    private String trimBase() {
        String base = properties.getBaseUrl() == null ? "https://api.yengapay.com" : properties.getBaseUrl().trim();
        if (base.endsWith("/")) {
            return base.substring(0, base.length() - 1);
        }
        return base;
    }

    private static String normaliserMode(String mode) {
        String value = mode == null ? "" : mode.trim().toUpperCase(Locale.ROOT);
        if ("ORANGE_MONEY".equals(value) || "MOOV_MONEY".equals(value)) {
            return value;
        }
        return "YENGAPAY";
    }

    private static String mapperStatut(String yengaStatus) {
        String value = yengaStatus == null ? "" : yengaStatus.trim().toUpperCase(Locale.ROOT);
        if ("DONE".equals(value) || "SUCCESS".equals(value) || "PAID".equals(value) || "SUCCESSFUL".equals(value)) {
            return "PAYE";
        }
        if ("FAILED".equals(value) || "CANCELLED".equals(value) || "CANCELED".equals(value) || "ERROR".equals(value)) {
            return "ECHEC";
        }
        return "EN_COURS";
    }

    private static boolean estOuvert(String statut) {
        return "EN_ATTENTE".equals(statut) || "EN_COURS".equals(statut);
    }

    private static YengaPayStatusResponse toStatus(Paiement paiement) {
        if (paiement == null) {
            throw new YengaPayException(HttpStatus.NOT_FOUND, "Paiement introuvable");
        }
        return new YengaPayStatusResponse(
                paiement.getIdPaiement(),
                paiement.getIdCommande(),
                paiement.getStatut(),
                paiement.getReferencePaiement(),
                paiement.getReferenceExterne()
        );
    }

    private static String text(JsonNode node, String field) {
        if (node == null || node.get(field) == null || node.get(field).isNull()) {
            return null;
        }
        String value = node.get(field).asText();
        return value == null || value.isBlank() ? null : value;
    }

    private static String firstText(JsonNode node, String... fields) {
        for (String field : fields) {
            String value = text(node, field);
            if (value != null) {
                return value;
            }
        }
        return null;
    }

    private static String hmacSha256(String secret, String payload) {
        try {
            Mac mac = Mac.getInstance("HmacSHA256");
            mac.init(new SecretKeySpec(secret.getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
            return HexFormat.of().formatHex(mac.doFinal(payload.getBytes(StandardCharsets.UTF_8)));
        } catch (Exception e) {
            throw new YengaPayException(HttpStatus.INTERNAL_SERVER_ERROR, "Vérification du webhook impossible.");
        }
    }

    private static boolean constantTimeEquals(String expected, String received) {
        byte[] a = expected.getBytes(StandardCharsets.UTF_8);
        byte[] b = (received == null ? "" : received).getBytes(StandardCharsets.UTF_8);
        return MessageDigest.isEqual(a, b);
    }

    private static boolean notBlank(String value) {
        return value != null && !value.isBlank();
    }

    private static String limit(String value, int max) {
        if (value == null) {
            return null;
        }
        return value.length() <= max ? value : value.substring(0, max);
    }
}
