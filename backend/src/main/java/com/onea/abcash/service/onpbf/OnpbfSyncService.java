package com.onea.abcash.service.onpbf;

import com.onea.abcash.domain.Pharmacie;
import com.onea.abcash.domain.PharmacieGarde;
import com.onea.abcash.presentation.dto.OnpbfSyncResultat;
import com.onea.abcash.repository.PharmacieGardeRepository;
import com.onea.abcash.repository.PharmacieRepository;
import com.onea.abcash.service.onpbf.OnpbfParser.PeriodeGarde;
import com.onea.abcash.service.onpbf.OnpbfParser.PharmaciePubliee;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.support.TransactionTemplate;

import java.text.Normalizer;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.OffsetDateTime;
import java.time.ZoneId;
import java.time.ZoneOffset;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

@Service
public class OnpbfSyncService {

    static final String SOURCE = "Ordre national des pharmaciens du Burkina Faso";

    private final OnpbfClient client;
    private final OnpbfParser parser = new OnpbfParser();
    private final PharmacieRepository pharmacieRepository;
    private final PharmacieGardeRepository pharmacieGardeRepository;
    private final TransactionTemplate transactions;
    private final String programmeUrl;
    private final ZoneId zone;

    public OnpbfSyncService(
            OnpbfClient client,
            PharmacieRepository pharmacieRepository,
            PharmacieGardeRepository pharmacieGardeRepository,
            PlatformTransactionManager transactions,
            @Value("${mediliv.onpbf.programme-url}") String programmeUrl,
            @Value("${mediliv.onpbf.zone:Africa/Ouagadougou}") String zone
    ) {
        this.client = client;
        this.pharmacieRepository = pharmacieRepository;
        this.pharmacieGardeRepository = pharmacieGardeRepository;
        this.transactions = new TransactionTemplate(transactions);
        this.programmeUrl = programmeUrl;
        this.zone = ZoneId.of(zone);
    }

    public synchronized OnpbfSyncResultat synchroniser() {
        String programme = client.lire(programmeUrl);
        LocalDate aujourdhui = LocalDate.now(zone);
        List<PeriodeGarde> periodes = parser.lireProgramme(programme).stream()
                .filter(periode -> !periode.fin().isBefore(aujourdhui))
                .toList();

        Map<String, List<PharmaciePubliee>> groupes = new LinkedHashMap<>();
        for (PeriodeGarde periode : periodes) {
            if (periode.pageGroupe() != null && !groupes.containsKey(periode.pageGroupe())) {
                groupes.put(periode.pageGroupe(), parser.lireGroupe(client.lire(periode.pageGroupe())));
            }
        }

        return transactions.execute(statut -> enregistrer(periodes, groupes));
    }

    private OnpbfSyncResultat enregistrer(List<PeriodeGarde> periodes, Map<String, List<PharmaciePubliee>> groupes) {
        OnpbfSyncResultat resultat = new OnpbfSyncResultat();
        resultat.setPeriodes(periodes.size());
        if (periodes.isEmpty()) {
            resultat.setMessage("Aucune période en cours sur le site de l'Ordre.");
            return resultat;
        }

        Map<String, Pharmacie> pharmacies = indexerPharmacies();
        Map<String, PharmacieGarde> gardes = indexerGardes();
        OffsetDateTime maintenant = OffsetDateTime.now(ZoneOffset.UTC);

        for (PeriodeGarde periode : periodes) {
            List<PharmaciePubliee> publiees = periode.pageGroupe() == null
                    ? periode.noms().stream().map(nom -> new PharmaciePubliee(nom, "", "")).toList()
                    : groupes.getOrDefault(periode.pageGroupe(), List.of());
            OffsetDateTime debut = periode.debut().atTime(LocalTime.MIN).atOffset(ZoneOffset.UTC);
            OffsetDateTime fin = periode.fin().atTime(LocalTime.of(23, 59, 59)).atOffset(ZoneOffset.UTC);
            String commentaire = periode.pageGroupe() == null
                    ? "Programme de l'Ordre, " + periode.ville()
                    : "Groupe " + periode.groupe() + " — " + periode.pageGroupe();

            for (PharmaciePubliee publiee : publiees) {
                String cle = cle(periode.ville(), publiee.nom());
                Pharmacie pharmacie = pharmacies.get(cle);
                if (pharmacie == null) {
                    pharmacie = creer(periode.ville(), publiee, maintenant);
                    pharmacies.put(cle, pharmacie);
                    resultat.setPharmaciesCreees(resultat.getPharmaciesCreees() + 1);
                } else if (mettreAJour(pharmacie, publiee)) {
                    resultat.setPharmaciesMisesAJour(resultat.getPharmaciesMisesAJour() + 1);
                }

                String cleGarde = pharmacie.getIdPharmacie() + "|" + periode.debut();
                PharmacieGarde garde = gardes.get(cleGarde);
                if (garde == null) {
                    garde = new PharmacieGarde();
                    garde.setIdPharmacie(pharmacie.getIdPharmacie());
                    garde.setDateDebut(debut);
                    garde.setDateFin(fin);
                    garde.setDateCreation(maintenant);
                    garde.setSourceInformation(SOURCE);
                    garde.setStatutValidation("VALIDEE");
                    garde.setDateVerification(maintenant);
                    garde.setCommentaire(limite(commentaire, 2000));
                    pharmacieGardeRepository.save(garde);
                    gardes.put(cleGarde, garde);
                    resultat.setGardesCreees(resultat.getGardesCreees() + 1);
                } else {
                    garde.setDateFin(fin);
                    garde.setSourceInformation(SOURCE);
                    garde.setStatutValidation("VALIDEE");
                    garde.setDateVerification(maintenant);
                    garde.setCommentaire(limite(commentaire, 2000));
                    pharmacieGardeRepository.save(garde);
                    resultat.setGardesMisesAJour(resultat.getGardesMisesAJour() + 1);
                }
            }
        }

        resultat.setMessage("Gardes synchronisées depuis l'Ordre national des pharmaciens.");
        return resultat;
    }

    private Pharmacie creer(String ville, PharmaciePubliee publiee, OffsetDateTime maintenant) {
        Pharmacie pharmacie = new Pharmacie();
        pharmacie.setNomPharmacie(limite(nomAffiche(publiee.nom()), 150));
        pharmacie.setTelephone(telephone(publiee.telephone()));
        pharmacie.setAdresse(vide(publiee.adresse()));
        pharmacie.setVille(limite(ville, 100));
        pharmacie.setPays("Burkina Faso");
        pharmacie.setStatut("ACTIF");
        pharmacie.setDateCreation(maintenant);
        return pharmacieRepository.save(pharmacie);
    }

    private boolean mettreAJour(Pharmacie pharmacie, PharmaciePubliee publiee) {
        boolean change = false;
        String telephone = telephone(publiee.telephone());
        if (telephone != null && !telephone.equals(pharmacie.getTelephone())) {
            pharmacie.setTelephone(telephone);
            change = true;
        }
        String adresse = vide(publiee.adresse());
        if (adresse != null && !adresse.equals(pharmacie.getAdresse())) {
            pharmacie.setAdresse(adresse);
            change = true;
        }
        if (change) {
            pharmacieRepository.save(pharmacie);
        }
        return change;
    }

    private Map<String, Pharmacie> indexerPharmacies() {
        Map<String, Pharmacie> index = new HashMap<>();
        for (Pharmacie pharmacie : pharmacieRepository.findAll()) {
            index.putIfAbsent(cle(pharmacie.getVille(), pharmacie.getNomPharmacie()), pharmacie);
        }
        return index;
    }

    private Map<String, PharmacieGarde> indexerGardes() {
        Map<String, PharmacieGarde> index = new HashMap<>();
        for (PharmacieGarde garde : pharmacieGardeRepository.findAll()) {
            if (SOURCE.equals(garde.getSourceInformation()) && garde.getDateDebut() != null) {
                index.put(garde.getIdPharmacie() + "|" + garde.getDateDebut().toLocalDate(), garde);
            }
        }
        return index;
    }

    static String cle(String ville, String nom) {
        return plier(ville) + "|" + plier(nom).replaceFirst("^pharmacie\\s+", "");
    }

    static String nomAffiche(String nom) {
        String propre = nom.trim().replaceAll("\\s+", " ");
        if (plier(propre).startsWith("pharmacie")) {
            return propre;
        }
        return "Pharmacie " + propre;
    }

    private static String telephone(String brut) {
        if (brut == null || brut.isBlank()) {
            return null;
        }
        String compact = brut.replaceAll("\\s+", " ").trim();
        if (compact.length() <= 20) {
            return compact;
        }
        String chiffres = compact.replaceAll("\\D", "");
        return chiffres.isEmpty() ? null : chiffres.substring(0, Math.min(20, chiffres.length()));
    }

    private static String vide(String valeur) {
        if (valeur == null || valeur.isBlank()) {
            return null;
        }
        return valeur.trim();
    }

    private static String limite(String valeur, int max) {
        if (valeur == null || valeur.length() <= max) {
            return valeur;
        }
        return valeur.substring(0, max);
    }

    static String plier(String valeur) {
        if (valeur == null) {
            return "";
        }
        String sansAccent = Normalizer.normalize(valeur, Normalizer.Form.NFD)
                .replaceAll("\\p{M}", "");
        return sansAccent.toLowerCase(Locale.ROOT).replaceAll("[^a-z0-9]+", " ").trim();
    }
}
