package com.onea.abcash.service.onpbf;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Lit le programme publié par l'Ordre national des pharmaciens du Burkina Faso.
 * Deux présentations existent : un groupe (lien vers la liste) ou les noms écrits dans la cellule.
 */
public class OnpbfParser {

    private static final Pattern TABLE = Pattern.compile("(?is)<table\\b[^>]*>(.*?)</table>");
    private static final Pattern ROW = Pattern.compile("(?is)<tr\\b[^>]*>(.*?)</tr>");
    private static final Pattern CELL = Pattern.compile("(?is)<t[dh]\\b[^>]*>(.*?)</t[dh]>");
    private static final Pattern HREF = Pattern.compile("(?is)href\\s*=\\s*[\"']([^\"']+)[\"']");
    private static final Pattern TITRE = Pattern.compile("(?is)<span class=\"sp-main\">(.*?)</span>");
    private static final Pattern PERIODE = Pattern.compile("(\\d{2})/(\\d{2})/(\\d{4})\\s+au\\s+(\\d{2})/(\\d{2})/(\\d{4})");
    private static final DateTimeFormatter JOUR = DateTimeFormatter.ofPattern("dd/MM/yyyy");

    public List<PeriodeGarde> lireProgramme(String html) {
        List<PeriodeGarde> periodes = new ArrayList<>();
        Matcher titres = TITRE.matcher(html);
        List<Integer> debuts = new ArrayList<>();
        List<String> noms = new ArrayList<>();
        while (titres.find()) {
            debuts.add(titres.start());
            noms.add(texte(titres.group(1)));
        }
        if (debuts.isEmpty()) {
            periodes.addAll(lireTables(html, ""));
            return periodes;
        }
        for (int i = 0; i < debuts.size(); i++) {
            int fin = i + 1 < debuts.size() ? debuts.get(i + 1) : html.length();
            periodes.addAll(lireTables(html.substring(debuts.get(i), fin), noms.get(i)));
        }
        return periodes;
    }

    public List<PharmaciePubliee> lireGroupe(String html) {
        List<PharmaciePubliee> pharmacies = new ArrayList<>();
        Matcher tables = TABLE.matcher(html);
        while (tables.find()) {
            Matcher lignes = ROW.matcher(tables.group(1));
            while (lignes.find()) {
                List<String> cellules = cellules(lignes.group(1));
                if (cellules.size() < 3 || !cellules.get(0).matches("\\d+")) {
                    continue;
                }
                String nom = cellules.get(1);
                if (nom.isBlank()) {
                    continue;
                }
                String telephone = cellules.size() > 2 ? cellules.get(2) : "";
                String adresse = cellules.size() > 3 ? cellules.get(3) : "";
                pharmacies.add(new PharmaciePubliee(nom, telephone, adresse));
            }
        }
        return pharmacies;
    }

    private List<PeriodeGarde> lireTables(String fragment, String titre) {
        List<PeriodeGarde> periodes = new ArrayList<>();
        Matcher tables = TABLE.matcher(fragment);
        while (tables.find()) {
            Matcher lignes = ROW.matcher(tables.group(1));
            while (lignes.find()) {
                String ligne = lignes.group(1);
                List<String> cellules = cellules(ligne);
                if (cellules.isEmpty()) {
                    continue;
                }
                Matcher periode = PERIODE.matcher(cellules.get(0));
                if (!periode.find()) {
                    continue;
                }
                LocalDate debut = LocalDate.parse(periode.group(1) + "/" + periode.group(2) + "/" + periode.group(3), JOUR);
                LocalDate fin = LocalDate.parse(periode.group(4) + "/" + periode.group(5) + "/" + periode.group(6), JOUR);
                String lien = premierLien(ligne);
                if (lien != null && lien.contains("ordrepharmacien.bf")) {
                    String ville = cellules.size() > 2 ? cellules.get(2) : titre;
                    String groupe = cellules.size() > 1 ? cellules.get(1) : "";
                    periodes.add(new PeriodeGarde(debut, fin, villePropre(ville), groupe, lien, List.of()));
                } else if (cellules.size() >= 3) {
                    String ville = cellules.get(1);
                    periodes.add(new PeriodeGarde(debut, fin, villePropre(ville), "", null, noms(cellules.get(2))));
                }
            }
        }
        return periodes;
    }

    private static List<String> cellules(String ligne) {
        List<String> cellules = new ArrayList<>();
        Matcher matcher = CELL.matcher(ligne);
        while (matcher.find()) {
            cellules.add(texte(matcher.group(1)));
        }
        return cellules;
    }

    private static String premierLien(String ligne) {
        Matcher matcher = HREF.matcher(ligne);
        if (!matcher.find()) {
            return null;
        }
        return matcher.group(1).replace("&amp;", "&");
    }

    static List<String> noms(String brut) {
        List<String> noms = new ArrayList<>();
        for (String part : brut.split("\\s*,\\s*")) {
            String nom = part.trim();
            if (!nom.isBlank()) {
                noms.add(nom);
            }
        }
        return noms;
    }

    static String texte(String html) {
        String sansBalises = html.replaceAll("(?is)<[^>]+>", " ");
        return unescape(sansBalises).replace('\u00a0', ' ').replaceAll("\\s+", " ").trim();
    }

    static String villePropre(String brut) {
        String[] mots = brut.toLowerCase(java.util.Locale.ROOT).split("\\s+");
        StringBuilder ville = new StringBuilder();
        for (String mot : mots) {
            if (mot.isBlank()) {
                continue;
            }
            if (ville.length() > 0) {
                ville.append(' ');
            }
            ville.append(Character.toUpperCase(mot.charAt(0)));
            if (mot.length() > 1) {
                ville.append(mot.substring(1));
            }
        }
        return ville.toString();
    }

    private static String unescape(String valeur) {
        StringBuilder resultat = new StringBuilder();
        int i = 0;
        while (i < valeur.length()) {
            if (valeur.charAt(i) != '&') {
                resultat.append(valeur.charAt(i));
                i++;
                continue;
            }
            int fin = valeur.indexOf(';', i);
            if (fin < 0 || fin - i > 10) {
                resultat.append('&');
                i++;
                continue;
            }
            String entite = valeur.substring(i + 1, fin);
            if (entite.startsWith("#")) {
                try {
                    int code = entite.startsWith("#x") || entite.startsWith("#X")
                            ? Integer.parseInt(entite.substring(2), 16)
                            : Integer.parseInt(entite.substring(1));
                    resultat.append((char) code);
                } catch (NumberFormatException ex) {
                    resultat.append('&').append(entite).append(';');
                }
            } else {
                resultat.append(switch (entite) {
                    case "amp" -> "&";
                    case "lt" -> "<";
                    case "gt" -> ">";
                    case "quot" -> "\"";
                    case "apos", "#039" -> "'";
                    case "nbsp" -> " ";
                    default -> "&" + entite + ";";
                });
            }
            i = fin + 1;
        }
        return resultat.toString();
    }

    public record PeriodeGarde(
            LocalDate debut,
            LocalDate fin,
            String ville,
            String groupe,
            String pageGroupe,
            List<String> noms
    ) {
    }

    public record PharmaciePubliee(String nom, String telephone, String adresse) {
    }
}
