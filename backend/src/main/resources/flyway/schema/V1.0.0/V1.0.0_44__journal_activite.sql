CREATE TABLE journal_activite (
    id_journal              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_utilisateur          UUID,
    action                  VARCHAR(100) NOT NULL,
    entite                  VARCHAR(100) NOT NULL,
    identifiant_entite      UUID,
    anciennes_valeurs       JSONB,
    nouvelles_valeurs       JSONB,
    adresse_ip              VARCHAR(50),
    date_action             TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    CONSTRAINT fk_journal_utilisateur
        FOREIGN KEY (id_utilisateur) REFERENCES utilisateur (id_utilisateur)
);

CREATE INDEX idx_journal_utilisateur ON journal_activite (id_utilisateur);
CREATE INDEX idx_journal_entite ON journal_activite (entite, identifiant_entite);
CREATE INDEX idx_journal_date ON journal_activite (date_action);
