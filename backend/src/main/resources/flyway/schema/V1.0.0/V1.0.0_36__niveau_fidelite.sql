CREATE TABLE niveau_fidelite (
    id_niveau_fidelite      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_programme_fidelite   UUID NOT NULL,
    nom                     VARCHAR(50) NOT NULL,
    seuil_minimum           INTEGER NOT NULL DEFAULT 0 CHECK (seuil_minimum >= 0),
    avantages               JSONB,
    taux_bonus              NUMERIC(5,2) NOT NULL DEFAULT 1.00 CHECK (taux_bonus > 0),
    ordre_affichage         INTEGER NOT NULL DEFAULT 0,
    est_actif               BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_niveau_programme
        FOREIGN KEY (id_programme_fidelite) REFERENCES programme_fidelite (id_programme_fidelite),
    CONSTRAINT uq_niveau_programme_nom UNIQUE (id_programme_fidelite, nom)
);

CREATE INDEX idx_niveau_programme ON niveau_fidelite (id_programme_fidelite, seuil_minimum);
