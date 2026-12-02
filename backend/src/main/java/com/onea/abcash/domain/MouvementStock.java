package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@Table(name = "mouvement_stock")
public class MouvementStock {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_mouvement")
    private UUID idMouvement;

    @Column(name = "id_stock", nullable = false)
    private UUID idStock;

    @Column(name = "type_mouvement", nullable = false)
    private String typeMouvement;

    @Column(name = "quantite", nullable = false)
    private Integer quantite;

    @Column(name = "reference")
    private String reference;

    @Column(name = "motif")
    private String motif;

    @Column(name = "id_utilisateur")
    private UUID idUtilisateur;

    @Column(name = "date_mouvement", nullable = false)
    private OffsetDateTime dateMouvement;

    public MouvementStock() {
    }

    public UUID getIdMouvement() {
        return idMouvement;
    }

    public void setIdMouvement(UUID idMouvement) {
        this.idMouvement = idMouvement;
    }

    public UUID getIdStock() {
        return idStock;
    }

    public void setIdStock(UUID idStock) {
        this.idStock = idStock;
    }

    public String getTypeMouvement() {
        return typeMouvement;
    }

    public void setTypeMouvement(String typeMouvement) {
        this.typeMouvement = typeMouvement;
    }

    public Integer getQuantite() {
        return quantite;
    }

    public void setQuantite(Integer quantite) {
        this.quantite = quantite;
    }

    public String getReference() {
        return reference;
    }

    public void setReference(String reference) {
        this.reference = reference;
    }

    public String getMotif() {
        return motif;
    }

    public void setMotif(String motif) {
        this.motif = motif;
    }

    public UUID getIdUtilisateur() {
        return idUtilisateur;
    }

    public void setIdUtilisateur(UUID idUtilisateur) {
        this.idUtilisateur = idUtilisateur;
    }

    public OffsetDateTime getDateMouvement() {
        return dateMouvement;
    }

    public void setDateMouvement(OffsetDateTime dateMouvement) {
        this.dateMouvement = dateMouvement;
    }

}
