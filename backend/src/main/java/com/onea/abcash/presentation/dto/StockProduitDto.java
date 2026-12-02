package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.StockProduit;
import java.util.UUID;
import java.time.OffsetDateTime;

public class StockProduitDto {

    private UUID idStock;
    private UUID idProduit;
    private UUID idPointVente;
    private Integer quantiteDisponible;
    private Integer quantiteReservee;
    private Integer seuilAlerte;
    private OffsetDateTime dateModification;

    public StockProduitDto() {
    }

    public StockProduitDto(StockProduit entity) {
        this.idStock = entity.getIdStock();
        this.idProduit = entity.getIdProduit();
        this.idPointVente = entity.getIdPointVente();
        this.quantiteDisponible = entity.getQuantiteDisponible();
        this.quantiteReservee = entity.getQuantiteReservee();
        this.seuilAlerte = entity.getSeuilAlerte();
        this.dateModification = entity.getDateModification();
    }

    public UUID getIdStock() { return idStock; }
    public void setIdStock(UUID idStock) { this.idStock = idStock; }

    public UUID getIdProduit() { return idProduit; }
    public void setIdProduit(UUID idProduit) { this.idProduit = idProduit; }

    public UUID getIdPointVente() { return idPointVente; }
    public void setIdPointVente(UUID idPointVente) { this.idPointVente = idPointVente; }

    public Integer getQuantiteDisponible() { return quantiteDisponible; }
    public void setQuantiteDisponible(Integer quantiteDisponible) { this.quantiteDisponible = quantiteDisponible; }

    public Integer getQuantiteReservee() { return quantiteReservee; }
    public void setQuantiteReservee(Integer quantiteReservee) { this.quantiteReservee = quantiteReservee; }

    public Integer getSeuilAlerte() { return seuilAlerte; }
    public void setSeuilAlerte(Integer seuilAlerte) { this.seuilAlerte = seuilAlerte; }

    public OffsetDateTime getDateModification() { return dateModification; }
    public void setDateModification(OffsetDateTime dateModification) { this.dateModification = dateModification; }

}
