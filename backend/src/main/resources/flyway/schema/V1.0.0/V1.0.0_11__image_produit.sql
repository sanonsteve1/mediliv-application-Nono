CREATE TABLE image_produit (
    id_image                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    id_produit              UUID NOT NULL,
    url_image               TEXT NOT NULL,
    ordre_affichage         INTEGER NOT NULL DEFAULT 0,
    est_principale          BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_image_produit
        FOREIGN KEY (id_produit) REFERENCES produit (id_produit) ON DELETE CASCADE
);

CREATE INDEX idx_image_produit ON image_produit (id_produit);
