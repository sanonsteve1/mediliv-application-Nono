-- Rôles de base Mediliv
INSERT INTO role (id_role, nom_role, description)
SELECT gen_random_uuid(), 'CLIENT', 'Client application mobile'
WHERE NOT EXISTS (SELECT 1 FROM role WHERE nom_role = 'CLIENT');

INSERT INTO role (id_role, nom_role, description)
SELECT gen_random_uuid(), 'ADMIN', 'Administrateur plateforme'
WHERE NOT EXISTS (SELECT 1 FROM role WHERE nom_role = 'ADMIN');

INSERT INTO role (id_role, nom_role, description)
SELECT gen_random_uuid(), 'EMPLOYE', 'Personnel pharmacie'
WHERE NOT EXISTS (SELECT 1 FROM role WHERE nom_role = 'EMPLOYE');

INSERT INTO role (id_role, nom_role, description)
SELECT gen_random_uuid(), 'SPECIALISTE', 'Spécialiste de santé'
WHERE NOT EXISTS (SELECT 1 FROM role WHERE nom_role = 'SPECIALISTE');
