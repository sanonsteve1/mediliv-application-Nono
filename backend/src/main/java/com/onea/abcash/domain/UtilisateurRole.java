package com.onea.abcash.domain;

import jakarta.persistence.*;
import java.util.UUID;
import java.time.OffsetDateTime;

@Entity
@Access(AccessType.FIELD)
@Table(name = "utilisateur_role")
@IdClass(UtilisateurRoleId.class)
public class UtilisateurRole {

    @Id
    @Column(name = "id_utilisateur")
    private UUID idUtilisateur;

    @Id
    @Column(name = "id_role")
    private UUID idRole;

    @Column(name = "date_attribution", nullable = false)
    private OffsetDateTime dateAttribution;

    public UtilisateurRole() {
    }

    public UUID getIdUtilisateur() {
        return idUtilisateur;
    }

    public void setIdUtilisateur(UUID idUtilisateur) {
        this.idUtilisateur = idUtilisateur;
    }

    public UUID getIdRole() {
        return idRole;
    }

    public void setIdRole(UUID idRole) {
        this.idRole = idRole;
    }

    public OffsetDateTime getDateAttribution() {
        return dateAttribution;
    }

    public void setDateAttribution(OffsetDateTime dateAttribution) {
        this.dateAttribution = dateAttribution;
    }

}
