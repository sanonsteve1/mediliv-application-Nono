package com.onea.abcash.service;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.google.auth.oauth2.GoogleCredentials;
import com.onea.abcash.configuration.FirebaseProperties;
import com.onea.abcash.domain.AppareilUtilisateur;
import com.onea.abcash.domain.Notification;
import com.onea.abcash.domain.NotificationUtilisateur;
import com.onea.abcash.repository.AppareilUtilisateurRepository;
import com.onea.abcash.repository.NotificationRepository;
import com.onea.abcash.repository.NotificationUtilisateurRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.Duration;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
public class FcmPushService {

    private static final Logger LOG = LoggerFactory.getLogger(FcmPushService.class);
    private static final String SCOPE = "https://www.googleapis.com/auth/firebase.messaging";

    private final FirebaseProperties properties;
    private final AppareilUtilisateurRepository appareilRepository;
    private final NotificationRepository notificationRepository;
    private final NotificationUtilisateurRepository lienRepository;
    private final ObjectMapper objectMapper;
    private final HttpClient httpClient = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(10))
            .build();

    private GoogleCredentials credentials;
    private boolean absenceDejaSignalee;

    public FcmPushService(
            FirebaseProperties properties,
            AppareilUtilisateurRepository appareilRepository,
            NotificationRepository notificationRepository,
            NotificationUtilisateurRepository lienRepository,
            ObjectMapper objectMapper) {
        this.properties = properties;
        this.appareilRepository = appareilRepository;
        this.notificationRepository = notificationRepository;
        this.lienRepository = lienRepository;
        this.objectMapper = objectMapper;
    }

    public void planifier(Runnable action) {
        if (TransactionSynchronizationManager.isSynchronizationActive()) {
            TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
                @Override
                public void afterCommit() {
                    executer(action);
                }
            });
        } else {
            executer(action);
        }
    }

    public void envoyerEnAttente(UUID idUtilisateur) {
        if (idUtilisateur == null || !pret()) {
            return;
        }
        List<NotificationUtilisateur> liens =
                lienRepository.findByIdUtilisateurAndEstEnvoyeeFalse(idUtilisateur);
        for (NotificationUtilisateur lien : liens) {
            Notification notification = notificationRepository
                    .findById(lien.getIdNotification())
                    .orElse(null);
            if (notification == null) {
                continue;
            }
            if (envoyerAuxAppareils(idUtilisateur, notification.getTitre(), notification.getContenu())) {
                lien.setEstEnvoyee(true);
                lienRepository.save(lien);
            }
        }
    }

    private boolean envoyerAuxAppareils(UUID idUtilisateur, String titre, String contenu) {
        List<AppareilUtilisateur> appareils =
                appareilRepository.findByIdUtilisateurAndEstActifTrue(idUtilisateur);
        if (appareils.isEmpty()) {
            return false;
        }
        boolean auMoinsUn = false;
        for (AppareilUtilisateur appareil : appareils) {
            if (envoyerJeton(appareil, titre, contenu)) {
                auMoinsUn = true;
            }
        }
        return auMoinsUn;
    }

    private boolean envoyerJeton(AppareilUtilisateur appareil, String titre, String contenu) {
        try {
            String accessToken = jetonAcces();
            Map<String, Object> notification = new LinkedHashMap<>();
            notification.put("title", titre == null ? "Mediliv" : titre);
            notification.put("body", contenu == null ? "" : contenu);

            Map<String, Object> message = new LinkedHashMap<>();
            message.put("token", appareil.getJetonNotification());
            message.put("notification", notification);

            Map<String, Object> corps = Map.of("message", message);
            HttpRequest request = HttpRequest.newBuilder()
                    .uri(URI.create("https://fcm.googleapis.com/v1/projects/"
                            + properties.getProjectId() + "/messages:send"))
                    .timeout(Duration.ofSeconds(15))
                    .header("Authorization", "Bearer " + accessToken)
                    .header("Content-Type", "application/json; charset=UTF-8")
                    .POST(HttpRequest.BodyPublishers.ofString(objectMapper.writeValueAsString(corps)))
                    .build();
            HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());
            if (response.statusCode() >= 200 && response.statusCode() < 300) {
                return true;
            }
            String body = response.body() == null ? "" : response.body();
            LOG.warn("FCM a refusé le jeton {} : HTTP {} {}", appareil.getIdAppareil(), response.statusCode(), body);
            if (jetonInvalide(response.statusCode(), body)) {
                appareil.setEstActif(false);
                appareilRepository.save(appareil);
            }
            return false;
        } catch (Exception e) {
            LOG.warn("Envoi FCM impossible pour l'appareil {} : {}", appareil.getIdAppareil(), e.getMessage());
            return false;
        }
    }

    private boolean pret() {
        String chemin = properties.getCredentialsFile();
        if (chemin == null || chemin.isBlank() || !Files.isRegularFile(resoudre(chemin))) {
            if (!absenceDejaSignalee) {
                absenceDejaSignalee = true;
                LOG.warn("FCM inactif : renseignez firebase.credentials-file dans firebase-local.properties");
            }
            return false;
        }
        return properties.getProjectId() != null && !properties.getProjectId().isBlank();
    }

    private String jetonAcces() throws Exception {
        if (credentials == null) {
            Path fichier = resoudre(properties.getCredentialsFile());
            try (var in = Files.newInputStream(fichier)) {
                credentials = GoogleCredentials.fromStream(in).createScoped(List.of(SCOPE));
            }
        }
        credentials.refreshIfExpired();
        return credentials.getAccessToken().getTokenValue();
    }

    private Path resoudre(String chemin) {
        Path path = Path.of(chemin.trim());
        if (path.isAbsolute()) {
            return path;
        }
        return Path.of(System.getProperty("user.dir")).resolve(path);
    }

    private boolean jetonInvalide(int status, String body) {
        String texte = body.toUpperCase();
        return status == 404
                || texte.contains("UNREGISTERED")
                || texte.contains("NOT_FOUND")
                || texte.contains("INVALID_ARGUMENT");
    }

    private void executer(Runnable action) {
        try {
            action.run();
        } catch (Exception e) {
            LOG.warn("Envoi FCM différé impossible : {}", e.getMessage());
        }
    }
}
