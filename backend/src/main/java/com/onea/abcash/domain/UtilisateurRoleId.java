package com.onea.abcash.domain;

import java.io.Serializable;
import java.util.Objects;
import java.util.UUID;

public class UtilisateurRoleId implements Serializable {

    private static final long serialVersionUID = 1L;

    private UUID idUtilisateur;
    private UUID idRole;

    public UtilisateurRoleId() {
    }

    public UtilisateurRoleId(UUID idUtilisateur, UUID idRole) {
        this.idUtilisateur = idUtilisateur;
        this.idRole = idRole;
    }

    public UUID getIdUtilisateur() { return idUtilisateur; }
    public void setIdUtilisateur(UUID idUtilisateur) { this.idUtilisateur = idUtilisateur; }

    public UUID getIdRole() { return idRole; }
    public void setIdRole(UUID idRole) { this.idRole = idRole; }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof UtilisateurRoleId that)) return false;
        return Objects.equals(idUtilisateur, that.idUtilisateur) && Objects.equals(idRole, that.idRole);
    }

    @Override
    public int hashCode() {
        return Objects.hash(idUtilisateur, idRole);
    }
}
