package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@Table(name = "stock_produit")
public class StockProduit {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_stock")
    private UUID idStock;

    @Column(name = "id_produit", nullable = false)
    private UUID idProduit;

    @Column(name = "id_point_vente", nullable = false)
    private UUID idPointVente;

    @Column(name = "quantite_disponible", nullable = false)
    private Integer quantiteDisponible;

    @Column(name = "quantite_reservee", nullable = false)
    private Integer quantiteReservee;

    @Column(name = "seuil_alerte", nullable = false)
    private Integer seuilAlerte;

    @Column(name = "date_modification", nullable = false)
    private OffsetDateTime dateModification;

    public StockProduit() {
    }

    public UUID getIdStock() {
        return idStock;
    }

    public void setIdStock(UUID idStock) {
        this.idStock = idStock;
    }

    public UUID getIdProduit() {
        return idProduit;
    }

    public void setIdProduit(UUID idProduit) {
        this.idProduit = idProduit;
    }

    public UUID getIdPointVente() {
        return idPointVente;
    }

    public void setIdPointVente(UUID idPointVente) {
        this.idPointVente = idPointVente;
    }

    public Integer getQuantiteDisponible() {
        return quantiteDisponible;
    }

    public void setQuantiteDisponible(Integer quantiteDisponible) {
        this.quantiteDisponible = quantiteDisponible;
    }

    public Integer getQuantiteReservee() {
        return quantiteReservee;
    }

    public void setQuantiteReservee(Integer quantiteReservee) {
        this.quantiteReservee = quantiteReservee;
    }

    public Integer getSeuilAlerte() {
        return seuilAlerte;
    }

    public void setSeuilAlerte(Integer seuilAlerte) {
        this.seuilAlerte = seuilAlerte;
    }

    public OffsetDateTime getDateModification() {
        return dateModification;
    }

    public void setDateModification(OffsetDateTime dateModification) {
        this.dateModification = dateModification;
    }

}
