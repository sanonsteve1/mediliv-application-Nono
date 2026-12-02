package com.onea.abcash.presentation.dto;

public class OnpbfSyncResultat {

    private int periodes;
    private int pharmaciesCreees;
    private int pharmaciesMisesAJour;
    private int gardesCreees;
    private int gardesMisesAJour;
    private String message;

    public int getPeriodes() {
        return periodes;
    }

    public void setPeriodes(int periodes) {
        this.periodes = periodes;
    }

    public int getPharmaciesCreees() {
        return pharmaciesCreees;
    }

    public void setPharmaciesCreees(int pharmaciesCreees) {
        this.pharmaciesCreees = pharmaciesCreees;
    }

    public int getPharmaciesMisesAJour() {
        return pharmaciesMisesAJour;
    }

    public void setPharmaciesMisesAJour(int pharmaciesMisesAJour) {
        this.pharmaciesMisesAJour = pharmaciesMisesAJour;
    }

    public int getGardesCreees() {
        return gardesCreees;
    }

    public void setGardesCreees(int gardesCreees) {
        this.gardesCreees = gardesCreees;
    }

    public int getGardesMisesAJour() {
        return gardesMisesAJour;
    }

    public void setGardesMisesAJour(int gardesMisesAJour) {
        this.gardesMisesAJour = gardesMisesAJour;
    }

    public String getMessage() {
        return message;
    }

    public void setMessage(String message) {
        this.message = message;
    }
}
