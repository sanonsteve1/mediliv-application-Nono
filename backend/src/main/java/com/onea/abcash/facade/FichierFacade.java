package com.onea.abcash.facade;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;

@Service
public class FichierFacade {

    private static final Set<String> EXTENSIONS_AUTORISEES = Set.of(
            "jpg", "jpeg", "png", "gif", "webp", "bmp"
    );

    private static final java.util.regex.Pattern DOSSIER_VALIDE =
            java.util.regex.Pattern.compile("^[a-z0-9][a-z0-9_-]{0,39}$");

    @Value("${photo.windows_base_path}")
    private String windowsBasePath;

    @Value("${photo.linux_base_path}")
    private String linuxBasePath;

    public String enregistrerImage(MultipartFile fichier, String sousDossier) {
        if (fichier == null || fichier.isEmpty()) {
            throw new IllegalArgumentException("Aucun fichier fourni");
        }

        String original = fichier.getOriginalFilename() == null ? "" : fichier.getOriginalFilename();
        String extension = extension(original);
        if (!EXTENSIONS_AUTORISEES.contains(extension)) {
            throw new IllegalArgumentException("Format d'image non supporté");
        }

        String dossier = (sousDossier == null || sousDossier.isBlank()) ? "produits" : sousDossier.trim();
        // Un seul niveau, sans séparateur ni "..": le fichier ne peut pas
        // être écrit en dehors du répertoire des images.
        if (!DOSSIER_VALIDE.matcher(dossier).matches()) {
            throw new IllegalArgumentException("Dossier invalide");
        }
        Path base = Paths.get(basePath()).toAbsolutePath().normalize();
        Path repertoire = base.resolve(dossier).normalize();
        if (!repertoire.startsWith(base)) {
            throw new IllegalArgumentException("Dossier invalide");
        }
        try {
            Files.createDirectories(repertoire);
            String nom = UUID.randomUUID() + "." + extension;
            Path destination = repertoire.resolve(nom);
            fichier.transferTo(destination.toFile());
            return "/fichiers/" + dossier + "/" + nom;
        } catch (IOException ex) {
            throw new IllegalStateException("Impossible d'enregistrer le fichier", ex);
        }
    }

    private String basePath() {
        return System.getProperty("os.name").startsWith("Windows") ? windowsBasePath : linuxBasePath;
    }

    private String extension(String nomFichier) {
        int index = nomFichier.lastIndexOf('.');
        if (index < 0 || index == nomFichier.length() - 1) {
            return "";
        }
        return nomFichier.substring(index + 1).toLowerCase(Locale.ROOT);
    }
}
