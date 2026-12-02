CREATE TABLE recompense (
    id_recompense           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_programme_fidelite   UUID NOT NULL,
    nom                     VARCHAR(150) NOT NULL,
    description             TEXT,
    points_requis           INTEGER NOT NULL CHECK (points_requis > 0),
    type_recompense         VARCHAR(50) NOT NULL,
    valeur                  BIGINT NOT NULL DEFAULT 0 CHECK (valeur >= 0),
    date_debut              TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    date_fin                TIMESTAMPTZ,
    est_active              BOOLEAN NOT NULL DEFAULT TRUE,
    conditions_utilisation  TEXT,
    id_niveau_minimum       UUID,
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_recompense_programme
        FOREIGN KEY (id_programme_fidelite) REFERENCES programme_fidelite (id_programme_fidelite),
    CONSTRAINT fk_recompense_niveau
        FOREIGN KEY (id_niveau_minimum) REFERENCES niveau_fidelite (id_niveau_fidelite)
);

CREATE INDEX idx_recompense_programme ON recompense (id_programme_fidelite, est_active);
