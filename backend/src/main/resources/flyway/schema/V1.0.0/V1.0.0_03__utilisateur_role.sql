CREATE TABLE utilisateur_role (
    id_utilisateur          UUID NOT NULL,
    id_role                 UUID NOT NULL,
    date_attribution        TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT pk_utilisateur_role PRIMARY KEY (id_utilisateur, id_role),
    CONSTRAINT fk_utilisateur_role_utilisateur
        FOREIGN KEY (id_utilisateur) REFERENCES utilisateur (id_utilisateur),
    CONSTRAINT fk_utilisateur_role_role
        FOREIGN KEY (id_role) REFERENCES role (id_role)
);
