CREATE TABLE specialiste_specialite (
    id_specialiste          UUID NOT NULL,
    id_specialite           UUID NOT NULL,
    CONSTRAINT pk_specialiste_specialite PRIMARY KEY (id_specialiste, id_specialite),
    CONSTRAINT fk_ss_specialiste
        FOREIGN KEY (id_specialiste) REFERENCES specialiste (id_specialiste) ON DELETE CASCADE,
    CONSTRAINT fk_ss_specialite
        FOREIGN KEY (id_specialite) REFERENCES specialite (id_specialite)
);
