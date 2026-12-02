package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;

@Entity
@Access(AccessType.FIELD)
@Table(name = "image_produit")
public class ImageProduit {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_image")
    private UUID idImage;

    @Column(name = "id_produit", nullable = false)
    private UUID idProduit;

    @Column(name = "url_image", nullable = false)
    private String urlImage;

    @Column(name = "ordre_affichage", nullable = false)
    private Integer ordreAffichage;

    @Column(name = "est_principale", nullable = false)
    private Boolean estPrincipale;

    public ImageProduit() {
    }

    public UUID getIdImage() {
        return idImage;
    }

    public void setIdImage(UUID idImage) {
        this.idImage = idImage;
    }

    public UUID getIdProduit() {
        return idProduit;
    }

    public void setIdProduit(UUID idProduit) {
        this.idProduit = idProduit;
    }

    public String getUrlImage() {
        return urlImage;
    }

    public void setUrlImage(String urlImage) {
        this.urlImage = urlImage;
    }

    public Integer getOrdreAffichage() {
        return ordreAffichage;
    }

    public void setOrdreAffichage(Integer ordreAffichage) {
        this.ordreAffichage = ordreAffichage;
    }

    public Boolean getEstPrincipale() {
        return estPrincipale;
    }

    public void setEstPrincipale(Boolean estPrincipale) {
        this.estPrincipale = estPrincipale;
    }

}
