package com.onea.abcash.service.onpbf;

import org.springframework.stereotype.Component;

import java.io.IOException;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;

@Component
public class OnpbfClient {

    private final HttpClient http = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(15))
            .followRedirects(HttpClient.Redirect.NORMAL)
            .build();

    public String lire(String url) {
        if (url == null || !url.startsWith("https://ordrepharmacien.bf/")) {
            throw new IllegalArgumentException("Adresse refusée pour la synchronisation des gardes : " + url);
        }
        HttpRequest requete = HttpRequest.newBuilder(URI.create(url))
                .timeout(Duration.ofSeconds(30))
                .header("User-Agent", "Mediliv/1.0 (pharmacies de garde)")
                .header("Accept", "text/html")
                .GET()
                .build();
        try {
            HttpResponse<String> reponse = http.send(requete, HttpResponse.BodyHandlers.ofString());
            if (reponse.statusCode() < 200 || reponse.statusCode() >= 300) {
                throw new IllegalStateException("Le site de l'Ordre a répondu " + reponse.statusCode() + " pour " + url);
            }
            return reponse.body();
        } catch (IOException ex) {
            throw new IllegalStateException("Impossible de joindre le site de l'Ordre des pharmaciens.", ex);
        } catch (InterruptedException ex) {
            Thread.currentThread().interrupt();
            throw new IllegalStateException("Lecture du site de l'Ordre interrompue.", ex);
        }
    }
}
