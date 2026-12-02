package com.onea.abcash.facade;

import com.onea.abcash.domain.MouvementStock;
import com.onea.abcash.domain.StockProduit;
import com.onea.abcash.domain.Utilisateur;
import com.onea.abcash.exception.configuration.EntiteNonConnueException;
import com.onea.abcash.presentation.dto.StockProduitDto;
import com.onea.abcash.repository.MouvementStockRepository;
import com.onea.abcash.repository.StockProduitRepository;
import com.onea.abcash.repository.UtilisateurRepository;
import com.onea.abcash.security.SecurityUtils;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class StockProduitFacade {

    private final StockProduitRepository stockProduitRepository;
    private final MouvementStockRepository mouvementStockRepository;
    private final UtilisateurRepository utilisateurRepository;

    public StockProduitFacade(StockProduitRepository stockProduitRepository,
                              MouvementStockRepository mouvementStockRepository,
                              UtilisateurRepository utilisateurRepository) {
        this.stockProduitRepository = stockProduitRepository;
        this.mouvementStockRepository = mouvementStockRepository;
        this.utilisateurRepository = utilisateurRepository;
    }

    @Transactional(readOnly = true)
    public List<StockProduitDto> lister() {
        return stockProduitRepository.findAll().stream().map(StockProduitDto::new).toList();
    }

    @Transactional(readOnly = true)
    public StockProduitDto rechercher(UUID id) {
        return stockProduitRepository.findById(id)
                .map(StockProduitDto::new)
                .orElseThrow(() -> new EntiteNonConnueException("StockProduit introuvable", List.of(id.toString())));
    }

    @Transactional
    public StockProduitDto enregistrer(StockProduitDto dto) {
        StockProduit entity = new StockProduit();
        appliquer(entity, dto);
        if (entity.getQuantiteDisponible() == null) {
            entity.setQuantiteDisponible(0);
        }
        if (entity.getQuantiteReservee() == null) {
            entity.setQuantiteReservee(0);
        }
        if (entity.getSeuilAlerte() == null) {
            entity.setSeuilAlerte(0);
        }
        entity.setDateModification(OffsetDateTime.now());
        StockProduit sauve = stockProduitRepository.save(entity);

        int dispo = nvl(sauve.getQuantiteDisponible());
        int reservee = nvl(sauve.getQuantiteReservee());
        if (dispo > 0) {
            creerMouvement(sauve.getIdStock(), "ENTREE", dispo, "Stock initial", "Création de la ligne de stock");
        }
        if (reservee > 0) {
            creerMouvement(sauve.getIdStock(), "RESERVATION", reservee, "Stock initial", "Quantité réservée à la création");
        }

        return new StockProduitDto(sauve);
    }

    @Transactional
    public StockProduitDto modifier(StockProduitDto dto) {
        StockProduit entity = stockProduitRepository.findById(dto.getIdStock())
                .orElseThrow(() -> new EntiteNonConnueException("StockProduit introuvable", List.of(dto.getIdStock().toString())));

        int ancienneDispo = nvl(entity.getQuantiteDisponible());
        int ancienneReservee = nvl(entity.getQuantiteReservee());

        appliquer(entity, dto);
        StockProduit sauve = stockProduitRepository.save(entity);

        int nouvelleDispo = nvl(sauve.getQuantiteDisponible());
        int nouvelleReservee = nvl(sauve.getQuantiteReservee());

        int deltaDispo = nouvelleDispo - ancienneDispo;
        if (deltaDispo > 0) {
            creerMouvement(sauve.getIdStock(), "ENTREE", deltaDispo, "Ajustement manuel", "Augmentation de la quantité disponible");
        } else if (deltaDispo < 0) {
            creerMouvement(sauve.getIdStock(), "SORTIE", Math.abs(deltaDispo), "Ajustement manuel", "Diminution de la quantité disponible");
        }

        int deltaReservee = nouvelleReservee - ancienneReservee;
        if (deltaReservee > 0) {
            creerMouvement(sauve.getIdStock(), "RESERVATION", deltaReservee, "Ajustement manuel", "Augmentation de la quantité réservée");
        }

        return new StockProduitDto(sauve);
    }

    @Transactional
    public void supprimer(UUID id) {
        if (!stockProduitRepository.existsById(id)) {
            throw new EntiteNonConnueException("StockProduit introuvable", List.of(id.toString()));
        }
        stockProduitRepository.deleteById(id);
    }

    private void appliquer(StockProduit entity, StockProduitDto dto) {
        if (dto.getIdProduit() != null) {
            entity.setIdProduit(dto.getIdProduit());
        }
        if (dto.getIdPointVente() != null) {
            entity.setIdPointVente(dto.getIdPointVente());
        }
        if (dto.getQuantiteDisponible() != null) {
            entity.setQuantiteDisponible(dto.getQuantiteDisponible());
        }
        if (dto.getQuantiteReservee() != null) {
            entity.setQuantiteReservee(dto.getQuantiteReservee());
        }
        if (dto.getSeuilAlerte() != null) {
            entity.setSeuilAlerte(dto.getSeuilAlerte());
        }
        entity.setDateModification(OffsetDateTime.now());
    }

    private void creerMouvement(UUID idStock, String type, int quantite, String reference, String motif) {
        if (idStock == null || quantite <= 0) {
            return;
        }
        MouvementStock mouvement = new MouvementStock();
        mouvement.setIdStock(idStock);
        mouvement.setTypeMouvement(type);
        mouvement.setQuantite(quantite);
        mouvement.setReference(reference);
        mouvement.setMotif(motif);
        mouvement.setIdUtilisateur(idUtilisateurConnecte());
        mouvement.setDateMouvement(OffsetDateTime.now());
        mouvementStockRepository.save(mouvement);
    }

    private UUID idUtilisateurConnecte() {
        String login = SecurityUtils.lireLoginUtilisateurConnecte();
        if (login == null || login.isBlank() || SecurityUtils.DEFAULT_LOGIN.equals(login)) {
            return null;
        }
        return utilisateurRepository.findByTelephone(login)
                .map(Utilisateur::getIdUtilisateur)
                .orElse(null);
    }

    private int nvl(Integer value) {
        return value == null ? 0 : value;
    }
}
