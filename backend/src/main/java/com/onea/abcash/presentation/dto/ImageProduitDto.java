package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.ImageProduit;
import java.util.UUID;

public class ImageProduitDto {

    private UUID idImage;
    private UUID idProduit;
    private String urlImage;
    private Integer ordreAffichage;
    private Boolean estPrincipale;

    public ImageProduitDto() {
    }

    public ImageProduitDto(ImageProduit entity) {
        this.idImage = entity.getIdImage();
        this.idProduit = entity.getIdProduit();
        this.urlImage = entity.getUrlImage();
        this.ordreAffichage = entity.getOrdreAffichage();
        this.estPrincipale = entity.getEstPrincipale();
    }

    public UUID getIdImage() { return idImage; }
    public void setIdImage(UUID idImage) { this.idImage = idImage; }

    public UUID getIdProduit() { return idProduit; }
    public void setIdProduit(UUID idProduit) { this.idProduit = idProduit; }

    public String getUrlImage() { return urlImage; }
    public void setUrlImage(String urlImage) { this.urlImage = urlImage; }

    public Integer getOrdreAffichage() { return ordreAffichage; }
    public void setOrdreAffichage(Integer ordreAffichage) { this.ordreAffichage = ordreAffichage; }

    public Boolean getEstPrincipale() { return estPrincipale; }
    public void setEstPrincipale(Boolean estPrincipale) { this.estPrincipale = estPrincipale; }

}
