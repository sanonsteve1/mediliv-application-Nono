package com.onea.abcash.presentation.dto;

import com.onea.abcash.domain.Utilisateur;
import java.util.UUID;
import java.time.LocalDate;
import java.time.OffsetDateTime;

public class UtilisateurDto {

    private UUID idUtilisateur;
    private String nom;
    private String prenom;
    private String telephone;
    private String courriel;
    private String motDePasse;
    private String photo;
    private LocalDate dateNaissance;
    private String sexe;
    private String statut;
    private OffsetDateTime dateCreation;
    private OffsetDateTime dateModification;

    public UtilisateurDto() {
    }

    public UtilisateurDto(Utilisateur entity) {
        this.idUtilisateur = entity.getIdUtilisateur();
        this.nom = entity.getNom();
        this.prenom = entity.getPrenom();
        this.telephone = entity.getTelephone();
        this.courriel = entity.getCourriel();
        this.photo = entity.getPhoto();
        this.dateNaissance = entity.getDateNaissance();
        this.sexe = entity.getSexe();
        this.statut = entity.getStatut();
        this.dateCreation = entity.getDateCreation();
        this.dateModification = entity.getDateModification();
    }

    public UUID getIdUtilisateur() { return idUtilisateur; }
    public void setIdUtilisateur(UUID idUtilisateur) { this.idUtilisateur = idUtilisateur; }

    public String getNom() { return nom; }
    public void setNom(String nom) { this.nom = nom; }

    public String getPrenom() { return prenom; }
    public void setPrenom(String prenom) { this.prenom = prenom; }

    public String getTelephone() { return telephone; }
    public void setTelephone(String telephone) { this.telephone = telephone; }

    public String getCourriel() { return courriel; }
    public void setCourriel(String courriel) { this.courriel = courriel; }

    public String getMotDePasse() { return motDePasse; }
    public void setMotDePasse(String motDePasse) { this.motDePasse = motDePasse; }

    public String getPhoto() { return photo; }
    public void setPhoto(String photo) { this.photo = photo; }

    public LocalDate getDateNaissance() { return dateNaissance; }
    public void setDateNaissance(LocalDate dateNaissance) { this.dateNaissance = dateNaissance; }

    public String getSexe() { return sexe; }
    public void setSexe(String sexe) { this.sexe = sexe; }

    public String getStatut() { return statut; }
    public void setStatut(String statut) { this.statut = statut; }

    public OffsetDateTime getDateCreation() { return dateCreation; }
    public void setDateCreation(OffsetDateTime dateCreation) { this.dateCreation = dateCreation; }

    public OffsetDateTime getDateModification() { return dateModification; }
    public void setDateModification(OffsetDateTime dateModification) { this.dateModification = dateModification; }

}
