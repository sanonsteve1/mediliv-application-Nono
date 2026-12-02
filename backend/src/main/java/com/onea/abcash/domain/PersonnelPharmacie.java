package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@Table(name = "personnel_pharmacie")
public class PersonnelPharmacie {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "id_personnel")
    private UUID idPersonnel;

    @Column(name = "id_utilisateur", nullable = false)
    private UUID idUtilisateur;

    @Column(name = "id_pharmacie", nullable = false)
    private UUID idPharmacie;

    @Column(name = "id_point_vente")
    private UUID idPointVente;

    @Column(name = "fonction", nullable = false)
    private String fonction;

    @Column(name = "statut", nullable = false)
    private String statut;

    @Column(name = "date_creation", nullable = false)
    private OffsetDateTime dateCreation;

    public PersonnelPharmacie() {
    }

    public UUID getIdPersonnel() {
        return idPersonnel;
    }

    public void setIdPersonnel(UUID idPersonnel) {
        this.idPersonnel = idPersonnel;
    }

    public UUID getIdUtilisateur() {
        return idUtilisateur;
    }

    public void setIdUtilisateur(UUID idUtilisateur) {
        this.idUtilisateur = idUtilisateur;
    }

    public UUID getIdPharmacie() {
        return idPharmacie;
    }

    public void setIdPharmacie(UUID idPharmacie) {
        this.idPharmacie = idPharmacie;
    }

    public UUID getIdPointVente() {
        return idPointVente;
    }

    public void setIdPointVente(UUID idPointVente) {
        this.idPointVente = idPointVente;
    }

    public String getFonction() {
        return fonction;
    }

    public void setFonction(String fonction) {
        this.fonction = fonction;
    }

    public String getStatut() {
        return statut;
    }

    public void setStatut(String statut) {
        this.statut = statut;
    }

    public OffsetDateTime getDateCreation() {
        return dateCreation;
    }

    public void setDateCreation(OffsetDateTime dateCreation) {
        this.dateCreation = dateCreation;
    }

}
