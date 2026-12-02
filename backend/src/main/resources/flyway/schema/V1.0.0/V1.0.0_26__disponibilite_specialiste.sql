CREATE TABLE disponibilite_specialiste (
    id_disponibilite        UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_specialiste          UUID NOT NULL,
    jour_semaine            INTEGER NOT NULL CHECK (jour_semaine BETWEEN 1 AND 7),
    heure_debut             TIME NOT NULL,
    heure_fin               TIME NOT NULL,
    duree_creneau           INTEGER NOT NULL CHECK (duree_creneau > 0),
    est_active              BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_disponibilite_specialiste
        FOREIGN KEY (id_specialiste) REFERENCES specialiste (id_specialiste) ON DELETE CASCADE,
    CONSTRAINT ck_disponibilite_horaires CHECK (heure_fin > heure_debut)
);

CREATE INDEX idx_disponibilite_specialiste ON disponibilite_specialiste (id_specialiste, jour_semaine);
