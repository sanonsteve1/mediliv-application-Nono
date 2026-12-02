package com.onea.abcash.presentation.dto;

public class MobileAppUpdateDto {

    private String versionDerniere;
    private String versionMinimale;
    private String urlMagasin;
    private boolean otaActive;

    public String getVersionDerniere() {
        return versionDerniere;
    }

    public void setVersionDerniere(String versionDerniere) {
        this.versionDerniere = versionDerniere;
    }

    public String getVersionMinimale() {
        return versionMinimale;
    }

    public void setVersionMinimale(String versionMinimale) {
        this.versionMinimale = versionMinimale;
    }

    public String getUrlMagasin() {
        return urlMagasin;
    }

    public void setUrlMagasin(String urlMagasin) {
        this.urlMagasin = urlMagasin;
    }

    public boolean isOtaActive() {
        return otaActive;
    }

    public void setOtaActive(boolean otaActive) {
        this.otaActive = otaActive;
    }
}
