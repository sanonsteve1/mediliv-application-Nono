CREATE TABLE point_vente (
    id_point_vente          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_pharmacie            UUID NOT NULL,
    nom                     VARCHAR(150) NOT NULL,
    adresse                 TEXT,
    coordonnees             GEOGRAPHY(POINT, 4326),
    telephone               VARCHAR(20),
    est_actif               BOOLEAN NOT NULL DEFAULT TRUE,
    date_creation           TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_point_vente_pharmacie
        FOREIGN KEY (id_pharmacie) REFERENCES pharmacie (id_pharmacie)
);

CREATE INDEX idx_point_vente_pharmacie ON point_vente (id_pharmacie);
CREATE INDEX idx_point_vente_coordonnees ON point_vente USING GIST (coordonnees);
