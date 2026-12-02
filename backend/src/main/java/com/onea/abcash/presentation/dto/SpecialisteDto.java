package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.Specialiste;
import java.util.UUID;
import java.time.OffsetDateTime;

public class SpecialisteDto {

    private UUID idSpecialiste;
    private UUID idUtilisateur;
    private String numeroOrdre;
    private String biographie;
    private Integer experience;
    private Long tarifConsultation;
    private String photo;
    private String statutValidation;
    private Boolean estActif;
    private OffsetDateTime dateCreation;
    private OffsetDateTime dateModification;

    public SpecialisteDto() {
    }

    public SpecialisteDto(Specialiste entity) {
        this.idSpecialiste = entity.getIdSpecialiste();
        this.idUtilisateur = entity.getIdUtilisateur();
        this.numeroOrdre = entity.getNumeroOrdre();
        this.biographie = entity.getBiographie();
        this.experience = entity.getExperience();
        this.tarifConsultation = entity.getTarifConsultation();
        this.photo = entity.getPhoto();
        this.statutValidation = entity.getStatutValidation();
        this.estActif = entity.getEstActif();
        this.dateCreation = entity.getDateCreation();
        this.dateModification = entity.getDateModification();
    }

    public UUID getIdSpecialiste() { return idSpecialiste; }
    public void setIdSpecialiste(UUID idSpecialiste) { this.idSpecialiste = idSpecialiste; }

    public UUID getIdUtilisateur() { return idUtilisateur; }
    public void setIdUtilisateur(UUID idUtilisateur) { this.idUtilisateur = idUtilisateur; }

    public String getNumeroOrdre() { return numeroOrdre; }
    public void setNumeroOrdre(String numeroOrdre) { this.numeroOrdre = numeroOrdre; }

    public String getBiographie() { return biographie; }
    public void setBiographie(String biographie) { this.biographie = biographie; }

    public Integer getExperience() { return experience; }
    public void setExperience(Integer experience) { this.experience = experience; }

    public Long getTarifConsultation() { return tarifConsultation; }
    public void setTarifConsultation(Long tarifConsultation) { this.tarifConsultation = tarifConsultation; }

    public String getPhoto() { return photo; }
    public void setPhoto(String photo) { this.photo = photo; }

    public String getStatutValidation() { return statutValidation; }
    public void setStatutValidation(String statutValidation) { this.statutValidation = statutValidation; }

    public Boolean getEstActif() { return estActif; }
    public void setEstActif(Boolean estActif) { this.estActif = estActif; }

    public OffsetDateTime getDateCreation() { return dateCreation; }
    public void setDateCreation(OffsetDateTime dateCreation) { this.dateCreation = dateCreation; }

    public OffsetDateTime getDateModification() { return dateModification; }
    public void setDateModification(OffsetDateTime dateModification) { this.dateModification = dateModification; }

}
