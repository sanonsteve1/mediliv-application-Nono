-- Jeu de données de démonstration Mediliv (Ouagadougou).
-- Comptes : mot de passe Mediliv2026
--   76000001  Awa Ouédraogo     CLIENT
--   76000002  Admin Mediliv     ADMIN
--   76000003  Salif Compaoré    EMPLOYE
--   76000004  Aminata Sawadogo  SPECIALISTE
--   76000005  Issa Kaboré       SPECIALISTE

-- ---------------------------------------------------------------------------
-- Utilisateurs
-- ---------------------------------------------------------------------------
INSERT INTO utilisateur (id_utilisateur, nom, prenom, telephone, courriel, mot_de_passe, sexe, statut)
VALUES
    ('a1000000-0000-4000-8000-000000000001', 'Ouédraogo', 'Awa', '76000001', 'awa.ouedraogo@mediliv.test', '$2a$10$/Iia0j3xMECzOwSnw4wzZ.OyZfvqpggk2mN9PtaWXVVUI.ppTynsW', 'F', 'ACTIF'),
    ('a1000000-0000-4000-8000-000000000002', 'Mediliv', 'Admin', '76000002', 'admin@mediliv.test', '$2a$10$/Iia0j3xMECzOwSnw4wzZ.OyZfvqpggk2mN9PtaWXVVUI.ppTynsW', 'M', 'ACTIF'),
    ('a1000000-0000-4000-8000-000000000003', 'Compaoré', 'Salif', '76000003', 'salif.compaore@mediliv.test', '$2a$10$/Iia0j3xMECzOwSnw4wzZ.OyZfvqpggk2mN9PtaWXVVUI.ppTynsW', 'M', 'ACTIF'),
    ('a1000000-0000-4000-8000-000000000004', 'Sawadogo', 'Aminata', '76000004', 'aminata.sawadogo@mediliv.test', '$2a$10$/Iia0j3xMECzOwSnw4wzZ.OyZfvqpggk2mN9PtaWXVVUI.ppTynsW', 'F', 'ACTIF'),
    ('a1000000-0000-4000-8000-000000000005', 'Kaboré', 'Issa', '76000005', 'issa.kabore@mediliv.test', '$2a$10$/Iia0j3xMECzOwSnw4wzZ.OyZfvqpggk2mN9PtaWXVVUI.ppTynsW', 'M', 'ACTIF')
ON CONFLICT (telephone) DO NOTHING;

INSERT INTO utilisateur_role (id_utilisateur, id_role)
SELECT u.id_utilisateur, r.id_role
FROM (VALUES
    ('76000001', 'CLIENT'),
    ('76000002', 'ADMIN'),
    ('76000003', 'EMPLOYE'),
    ('76000004', 'SPECIALISTE'),
    ('76000005', 'SPECIALISTE')
) AS lien(telephone, nom_role)
JOIN utilisateur u ON u.telephone = lien.telephone
JOIN role r ON r.nom_role = lien.nom_role
ON CONFLICT DO NOTHING;

INSERT INTO adresse_utilisateur (
    id_adresse, id_utilisateur, libelle, nom_destinataire, telephone,
    ville, commune, quartier, rue, indication, coordonnees, est_adresse_principale
)
SELECT
    'a2000000-0000-4000-8000-000000000001',
    u.id_utilisateur,
    'Domicile',
    'Awa Ouédraogo',
    '76000001',
    'Ouagadougou',
    'Baskuy',
    'Koulouba',
    'Avenue de la Nation',
    'Portail bleu, après la pharmacie',
    ST_SetSRID(ST_MakePoint(-1.5197, 12.3686), 4326)::geography,
    TRUE
FROM utilisateur u
WHERE u.telephone = '76000001'
ON CONFLICT (id_adresse) DO NOTHING;

-- ---------------------------------------------------------------------------
-- Pharmacies, points de vente, gardes
-- ---------------------------------------------------------------------------
INSERT INTO pharmacie (
    id_pharmacie, nom_pharmacie, numero_agrement, telephone, courriel,
    ville, commune, quartier, adresse, coordonnees, horaires, statut
) VALUES
    (
        'b1000000-0000-4000-8000-000000000001',
        'Pharmacie de l''Amitié',
        'AGR-OUA-001',
        '25300001',
        'amitie@mediliv.test',
        'Ouagadougou',
        'Baskuy',
        'Koulouba',
        'Avenue Kwame Nkrumah, Koulouba',
        ST_SetSRID(ST_MakePoint(-1.5197, 12.3686), 4326)::geography,
        '{"lundi":"07:30-21:00","mardi":"07:30-21:00","mercredi":"07:30-21:00","jeudi":"07:30-21:00","vendredi":"07:30-21:00","samedi":"08:00-20:00","dimanche":"09:00-13:00"}'::jsonb,
        'ACTIF'
    ),
    (
        'b1000000-0000-4000-8000-000000000002',
        'Pharmacie du Centre',
        'AGR-OUA-002',
        '25300002',
        'centre@mediliv.test',
        'Ouagadougou',
        'Baskuy',
        'Zogona',
        'Avenue Charles de Gaulle, Zogona',
        ST_SetSRID(ST_MakePoint(-1.5124, 12.3650), 4326)::geography,
        '{"lundi":"08:00-20:00","mardi":"08:00-20:00","mercredi":"08:00-20:00","jeudi":"08:00-20:00","vendredi":"08:00-20:00","samedi":"08:00-18:00","dimanche":"Fermé"}'::jsonb,
        'ACTIF'
    ),
    (
        'b1000000-0000-4000-8000-000000000003',
        'Pharmacie de la Patte d''Oie',
        'AGR-OUA-003',
        '25300003',
        'patteoie@mediliv.test',
        'Ouagadougou',
        'Bogodogo',
        'Patte d''Oie',
        'Boulevard Charles de Gaulle, Patte d''Oie',
        ST_SetSRID(ST_MakePoint(-1.4876, 12.3348), 4326)::geography,
        '{"lundi":"08:00-22:00","mardi":"08:00-22:00","mercredi":"08:00-22:00","jeudi":"08:00-22:00","vendredi":"08:00-22:00","samedi":"08:00-22:00","dimanche":"09:00-18:00"}'::jsonb,
        'ACTIF'
    )
ON CONFLICT (id_pharmacie) DO NOTHING;

INSERT INTO point_vente (id_point_vente, id_pharmacie, nom, adresse, coordonnees, telephone, est_actif)
VALUES
    ('c1000000-0000-4000-8000-000000000001', 'b1000000-0000-4000-8000-000000000001', 'Retrait Pharmacie de l''Amitié', 'Avenue Kwame Nkrumah, Koulouba', ST_SetSRID(ST_MakePoint(-1.5197, 12.3686), 4326)::geography, '25300001', TRUE),
    ('c1000000-0000-4000-8000-000000000002', 'b1000000-0000-4000-8000-000000000002', 'Retrait Pharmacie du Centre', 'Avenue Charles de Gaulle, Zogona', ST_SetSRID(ST_MakePoint(-1.5124, 12.3650), 4326)::geography, '25300002', TRUE),
    ('c1000000-0000-4000-8000-000000000003', 'b1000000-0000-4000-8000-000000000003', 'Retrait Pharmacie de la Patte d''Oie', 'Patte d''Oie, Ouagadougou', ST_SetSRID(ST_MakePoint(-1.4876, 12.3348), 4326)::geography, '25300003', TRUE)
ON CONFLICT (id_point_vente) DO NOTHING;

INSERT INTO personnel_pharmacie (id_personnel, id_utilisateur, id_pharmacie, id_point_vente, fonction, statut)
SELECT
    'c2000000-0000-4000-8000-000000000001',
    u.id_utilisateur,
    'b1000000-0000-4000-8000-000000000001',
    'c1000000-0000-4000-8000-000000000001',
    'Préparateur',
    'ACTIF'
FROM utilisateur u
WHERE u.telephone = '76000003'
ON CONFLICT (id_personnel) DO NOTHING;

INSERT INTO pharmacie_garde (
    id_garde, id_pharmacie, date_debut, date_fin, source_information,
    date_verification, statut_validation, commentaire
) VALUES
    (
        'b2000000-0000-4000-8000-000000000001',
        'b1000000-0000-4000-8000-000000000001',
        NOW() - INTERVAL '6 hours',
        NOW() + INTERVAL '18 hours',
        'Ordre des pharmaciens',
        NOW(),
        'VALIDEE',
        'Garde en cours'
    ),
    (
        'b2000000-0000-4000-8000-000000000002',
        'b1000000-0000-4000-8000-000000000003',
        NOW() + INTERVAL '1 day',
        NOW() + INTERVAL '2 days',
        'Ordre des pharmaciens',
        NOW(),
        'VALIDEE',
        'Prochaine garde'
    )
ON CONFLICT (id_garde) DO NOTHING;

-- ---------------------------------------------------------------------------
-- Catalogue
-- ---------------------------------------------------------------------------
INSERT INTO categorie_produit (id_categorie, nom, description) VALUES
    ('d1000000-0000-4000-8000-000000000001', 'Hygiène et soins', 'Savons, gels et soins du quotidien'),
    ('d1000000-0000-4000-8000-000000000002', 'Beauté', 'Soins du visage et des cheveux'),
    ('d1000000-0000-4000-8000-000000000003', 'Bébé et maman', 'Hygiène et nutrition infantile'),
    ('d1000000-0000-4000-8000-000000000004', 'Compléments alimentaires', 'Vitamines et compléments'),
    ('d1000000-0000-4000-8000-000000000005', 'Matériel médical', 'Dispositifs et matériel de soins'),
    ('d1000000-0000-4000-8000-000000000006', 'Bien-être', 'Confort et bien-être')
ON CONFLICT (id_categorie) DO NOTHING;

INSERT INTO marque (id_marque, nom, description) VALUES
    ('d2000000-0000-4000-8000-000000000001', 'Sahel Care', 'Marque de soins du quotidien'),
    ('d2000000-0000-4000-8000-000000000002', 'Néré', 'Cosmétique à base de karité'),
    ('d2000000-0000-4000-8000-000000000003', 'Vitalis', 'Compléments et nutrition')
ON CONFLICT (id_marque) DO NOTHING;

INSERT INTO produit (
    id_produit, id_categorie, id_marque, reference, code_barres, nom,
    description, composition, conseils_utilisation, prix_vente, unite, est_actif
) VALUES
    ('e1000000-0000-4000-8000-000000000001', 'd1000000-0000-4000-8000-000000000001', 'd2000000-0000-4000-8000-000000000001', 'HYG-001', '6100000000011', 'Gel hydroalcoolique 100 ml', 'Gel pour l''hygiène des mains.', 'Éthanol, glycérine', 'Frictionner les mains jusqu''à séchage.', 1500, 'flacon', TRUE),
    ('e1000000-0000-4000-8000-000000000002', 'd1000000-0000-4000-8000-000000000001', 'd2000000-0000-4000-8000-000000000001', 'HYG-002', '6100000000012', 'Savon dermatologique 200 g', 'Savon doux pour peaux sensibles.', 'Glycérine, huile de karité', 'Usage quotidien, rincer abondamment.', 1200, 'pain', TRUE),
    ('e1000000-0000-4000-8000-000000000003', 'd1000000-0000-4000-8000-000000000002', 'd2000000-0000-4000-8000-000000000002', 'BEA-001', '6100000000021', 'Beurre de karité 150 g', 'Soin nourrissant visage et corps.', 'Beurre de karité 100 %', 'Appliquer sur peau propre.', 2500, 'pot', TRUE),
    ('e1000000-0000-4000-8000-000000000004', 'd1000000-0000-4000-8000-000000000002', 'd2000000-0000-4000-8000-000000000002', 'BEA-002', '6100000000022', 'Huile capillaire 50 ml', 'Huile pour cheveux secs.', 'Huile de coco, ricin', 'Quelques gouttes sur les longueurs.', 3500, 'flacon', TRUE),
    ('e1000000-0000-4000-8000-000000000005', 'd1000000-0000-4000-8000-000000000003', 'd2000000-0000-4000-8000-000000000001', 'BEB-001', '6100000000031', 'Lingettes bébé x72', 'Lingettes sans alcool.', 'Eau purifiée, aloé vera', 'Usage externe, jeter après utilisation.', 2000, 'paquet', TRUE),
    ('e1000000-0000-4000-8000-000000000006', 'd1000000-0000-4000-8000-000000000003', 'd2000000-0000-4000-8000-000000000001', 'BEB-002', '6100000000032', 'Lait infantile 1er âge 400 g', 'Préparation pour nourrisson.', 'Lait, vitamines', 'Préparer selon les indications du pédiatre.', 6500, 'boîte', TRUE),
    ('e1000000-0000-4000-8000-000000000007', 'd1000000-0000-4000-8000-000000000004', 'd2000000-0000-4000-8000-000000000003', 'CMP-001', '6100000000041', 'Vitamine C 500 mg x30', 'Complément en comprimés.', 'Acide ascorbique', '1 comprimé par jour, au cours d''un repas.', 4500, 'boîte', TRUE),
    ('e1000000-0000-4000-8000-000000000008', 'd1000000-0000-4000-8000-000000000004', 'd2000000-0000-4000-8000-000000000003', 'CMP-002', '6100000000042', 'Fer + acide folique x30', 'Complément pour carence en fer.', 'Sulfate ferreux, acide folique', '1 comprimé par jour.', 3800, 'boîte', TRUE),
    ('e1000000-0000-4000-8000-000000000009', 'd1000000-0000-4000-8000-000000000005', 'd2000000-0000-4000-8000-000000000001', 'MAT-001', '6100000000051', 'Thermomètre digital', 'Thermomètre électronique.', 'Boîtier ABS, pile incluse', 'Placer sous l''aisselle jusqu''au signal.', 4000, 'pièce', TRUE),
    ('e1000000-0000-4000-8000-000000000010', 'd1000000-0000-4000-8000-000000000005', 'd2000000-0000-4000-8000-000000000001', 'MAT-002', '6100000000052', 'Masques chirurgicaux x50', 'Masques à usage unique.', 'Non-tissé', 'Changer le masque après 4 heures.', 2500, 'boîte', TRUE),
    ('e1000000-0000-4000-8000-000000000011', 'd1000000-0000-4000-8000-000000000006', 'd2000000-0000-4000-8000-000000000002', 'BIE-001', '6100000000061', 'Tisane de citronnelle 20 sachets', 'Infusion relaxante.', 'Citronnelle', 'Une tasse le soir.', 1800, 'boîte', TRUE),
    ('e1000000-0000-4000-8000-000000000012', 'd1000000-0000-4000-8000-000000000006', 'd2000000-0000-4000-8000-000000000003', 'BIE-002', '6100000000062', 'Baume musculaire 50 g', 'Baume chauffant après l''effort.', 'Menthol, camphre', 'Masser la zone concernée.', 2200, 'tube', TRUE)
ON CONFLICT (id_produit) DO NOTHING;

INSERT INTO stock_produit (id_stock, id_produit, id_point_vente, quantite_disponible, quantite_reservee, seuil_alerte)
SELECT
    ('f1000000-0000-4000-8000-' || lpad(row_number() OVER (ORDER BY p.reference, pv.nom)::text, 12, '0'))::uuid,
    p.id_produit,
    pv.id_point_vente,
    40,
    0,
    5
FROM produit p
CROSS JOIN point_vente pv
WHERE p.reference ~ '^(HYG|BEA|BEB|CMP|MAT|BIE)-'
ON CONFLICT (id_produit, id_point_vente) DO NOTHING;

-- ---------------------------------------------------------------------------
-- Spécialistes
-- ---------------------------------------------------------------------------
INSERT INTO specialite (id_specialite, nom, description) VALUES
    ('91000000-0000-4000-8000-000000000001', 'Médecine générale', 'Consultations de premier recours'),
    ('91000000-0000-4000-8000-000000000002', 'Pédiatrie', 'Suivi de l''enfant'),
    ('91000000-0000-4000-8000-000000000003', 'Gynécologie', 'Santé de la femme'),
    ('91000000-0000-4000-8000-000000000004', 'Dermatologie', 'Peau et phanères')
ON CONFLICT (nom) DO NOTHING;

INSERT INTO specialiste (
    id_specialiste, id_utilisateur, numero_ordre, biographie, experience,
    tarif_consultation, statut_validation, est_actif
)
SELECT
    '92000000-0000-4000-8000-000000000001',
    u.id_utilisateur,
    'ORD-00124',
    'Médecin généraliste, consultations au cabinet et suivi des maladies courantes.',
    8,
    10000,
    'VALIDE',
    TRUE
FROM utilisateur u
WHERE u.telephone = '76000004'
ON CONFLICT (id_utilisateur) DO NOTHING;

INSERT INTO specialiste (
    id_specialiste, id_utilisateur, numero_ordre, biographie, experience,
    tarif_consultation, statut_validation, est_actif
)
SELECT
    '92000000-0000-4000-8000-000000000002',
    u.id_utilisateur,
    'ORD-00208',
    'Pédiatre, suivi de la croissance et vaccinations.',
    12,
    15000,
    'VALIDE',
    TRUE
FROM utilisateur u
WHERE u.telephone = '76000005'
ON CONFLICT (id_utilisateur) DO NOTHING;

INSERT INTO specialiste_specialite (id_specialiste, id_specialite)
SELECT s.id_specialiste, sp.id_specialite
FROM (VALUES
    ('92000000-0000-4000-8000-000000000001', 'Médecine générale'),
    ('92000000-0000-4000-8000-000000000002', 'Pédiatrie')
) AS lien(id_specialiste, nom)
JOIN specialiste s ON s.id_specialiste = lien.id_specialiste::uuid
JOIN specialite sp ON sp.nom = lien.nom
ON CONFLICT DO NOTHING;

INSERT INTO disponibilite_specialiste (
    id_disponibilite, id_specialiste, jour_semaine, heure_debut, heure_fin, duree_creneau
)
SELECT
    ('93000000-0000-4000-8000-' || lpad(((s.n - 1) * 5 + j)::text, 12, '0'))::uuid,
    s.id_specialiste,
    j,
    TIME '08:00',
    TIME '16:00',
    30
FROM (VALUES
    ('92000000-0000-4000-8000-000000000001'::uuid, 1),
    ('92000000-0000-4000-8000-000000000002'::uuid, 2)
) AS s(id_specialiste, n)
CROSS JOIN generate_series(1, 5) AS j
WHERE EXISTS (SELECT 1 FROM specialiste sp WHERE sp.id_specialiste = s.id_specialiste)
ON CONFLICT (id_disponibilite) DO NOTHING;

-- ---------------------------------------------------------------------------
-- Établissements de santé
-- ---------------------------------------------------------------------------
INSERT INTO type_etablissement (id_type, nom, description) VALUES
    ('94000000-0000-4000-8000-000000000001', 'Hôpital', 'Établissement hospitalier'),
    ('94000000-0000-4000-8000-000000000002', 'Clinique', 'Clinique privée'),
    ('94000000-0000-4000-8000-000000000003', 'Laboratoire', 'Laboratoire d''analyses'),
    ('94000000-0000-4000-8000-000000000004', 'Centre de santé', 'Centre de santé et de promotion sociale')
ON CONFLICT (nom) DO NOTHING;

INSERT INTO etablissement_sante (
    id_etablissement, id_type, nom, telephone, adresse, ville, commune,
    coordonnees, horaires, services, statut_validation, date_verification
)
SELECT
    v.id_etablissement,
    t.id_type,
    v.nom,
    v.telephone,
    v.adresse,
    'Ouagadougou',
    v.commune,
    ST_SetSRID(ST_MakePoint(v.lon, v.lat), 4326)::geography,
    '{"lundi":"00:00-24:00"}'::jsonb,
    v.services::jsonb,
    'VALIDE',
    NOW()
FROM (VALUES
    ('95000000-0000-4000-8000-000000000001'::uuid, 'Hôpital', 'CHU Yalgado Ouédraogo', '25307001', 'Avenue d''Oubritenga', 'Baskuy', -1.5165::float8, 12.3782::float8, '["Urgences","Maternité","Chirurgie"]'),
    ('95000000-0000-4000-8000-000000000002'::uuid, 'Clinique', 'Clinique Les Genêts', '25307002', 'Quartier Ouaga 2000', 'Bogodogo', -1.4780::float8, 12.3095::float8, '["Consultations","Imagerie","Maternité"]'),
    ('95000000-0000-4000-8000-000000000003'::uuid, 'Laboratoire', 'Laboratoire Bio Sahel', '25307003', 'Avenue de la Cathédrale', 'Baskuy', -1.5240::float8, 12.3610::float8, '["Analyses sanguines","Bactériologie"]'),
    ('95000000-0000-4000-8000-000000000004'::uuid, 'Centre de santé', 'CSPS Pissy', '25307004', 'Secteur 17, Pissy', 'Boulmiougou', -1.5602::float8, 12.3374::float8, '["Consultations","Vaccination","Maternité"]')
) AS v(id_etablissement, type_nom, nom, telephone, adresse, commune, lon, lat, services)
JOIN type_etablissement t ON t.nom = v.type_nom
ON CONFLICT (id_etablissement) DO NOTHING;

-- ---------------------------------------------------------------------------
-- Fidélité
-- ---------------------------------------------------------------------------
INSERT INTO programme_fidelite (id_programme_fidelite, nom, description, est_actif)
VALUES (
    '96000000-0000-4000-8000-000000000001',
    'Mediliv Fidélité',
    '1 point pour 1 000 FCFA d''achat.',
    TRUE
)
ON CONFLICT (nom) DO NOTHING;

INSERT INTO regle_fidelite (
    id_regle_fidelite, id_programme_fidelite, montant_par_unite, points_par_unite,
    seuil_echange_minimum, duree_validite_jours, montant_commande_minimum, est_active
)
SELECT
    '96000000-0000-4000-8000-000000000011',
    p.id_programme_fidelite,
    1000,
    1,
    50,
    365,
    2000,
    TRUE
FROM programme_fidelite p
WHERE p.nom = 'Mediliv Fidélité'
ON CONFLICT (id_regle_fidelite) DO NOTHING;

INSERT INTO niveau_fidelite (
    id_niveau_fidelite, id_programme_fidelite, nom, seuil_minimum, avantages,
    taux_bonus, ordre_affichage
)
SELECT v.id_niveau, p.id_programme_fidelite, v.nom, v.seuil, to_jsonb(v.avantages), v.taux, v.ordre
FROM programme_fidelite p
CROSS JOIN (VALUES
    ('96000000-0000-4000-8000-000000000021'::uuid, 'Bronze', 0, 'Accès au catalogue de récompenses', 1.00, 1),
    ('96000000-0000-4000-8000-000000000022'::uuid, 'Argent', 200, 'Bonus de points ; livraison prioritaire', 1.10, 2),
    ('96000000-0000-4000-8000-000000000023'::uuid, 'Or', 500, 'Bonus de points ; offre anniversaire', 1.25, 3)
) AS v(id_niveau, nom, seuil, avantages, taux, ordre)
WHERE p.nom = 'Mediliv Fidélité'
ON CONFLICT (id_programme_fidelite, nom) DO NOTHING;

INSERT INTO recompense (
    id_recompense, id_programme_fidelite, nom, description, points_requis,
    type_recompense, valeur, est_active, conditions_utilisation
)
SELECT v.id_recompense, p.id_programme_fidelite, v.nom, v.description, v.points, v.type_recompense, v.valeur, TRUE, v.conditions
FROM programme_fidelite p
CROSS JOIN (VALUES
    ('96000000-0000-4000-8000-000000000031'::uuid, 'Bon de 1 000 FCFA', 'À valoir sur une prochaine commande.', 100, 'BON_REDUCTION', 1000, 'Commande minimum 5 000 FCFA'),
    ('96000000-0000-4000-8000-000000000032'::uuid, 'Réduction 10 %', 'Réduction sur le montant des produits.', 200, 'REDUCTION', 10, 'Non cumulable avec une autre offre'),
    ('96000000-0000-4000-8000-000000000033'::uuid, 'Livraison offerte', 'Frais de livraison offerts.', 80, 'LIVRAISON', 1500, 'Valable pour une livraison à Ouagadougou')
) AS v(id_recompense, nom, description, points, type_recompense, valeur, conditions)
WHERE p.nom = 'Mediliv Fidélité'
ON CONFLICT (id_recompense) DO NOTHING;

INSERT INTO compte_fidelite (
    id_compte_fidelite, id_utilisateur, id_programme_fidelite, id_niveau_fidelite,
    numero_membre, solde_points, points_en_attente, total_points_gagnes, total_points_utilises
)
SELECT
    '96000000-0000-4000-8000-000000000041',
    u.id_utilisateur,
    p.id_programme_fidelite,
    n.id_niveau_fidelite,
    'ML-000001',
    120,
    0,
    150,
    30
FROM utilisateur u
JOIN programme_fidelite p ON p.nom = 'Mediliv Fidélité'
JOIN niveau_fidelite n ON n.id_programme_fidelite = p.id_programme_fidelite AND n.nom = 'Bronze'
WHERE u.telephone = '76000001'
ON CONFLICT (numero_membre) DO NOTHING;

INSERT INTO transaction_fidelite (
    id_transaction_fidelite, id_compte_fidelite, type_transaction, points,
    description, reference, statut, cle_idempotence
)
SELECT
    '96000000-0000-4000-8000-000000000051',
    c.id_compte_fidelite,
    'GAIN',
    150,
    'Points de bienvenue',
    'BIENVENUE',
    'CONFIRMEE',
    'seed-bienvenue-76000001'
FROM compte_fidelite c
WHERE c.numero_membre = 'ML-000001'
ON CONFLICT (cle_idempotence) DO NOTHING;

-- ---------------------------------------------------------------------------
-- Notification d'accueil
-- ---------------------------------------------------------------------------
INSERT INTO notification (id_notification, titre, contenu, type_notification)
VALUES (
    '97000000-0000-4000-8000-000000000001',
    'Bienvenue sur Mediliv',
    'Votre compte est prêt. Parcourez le catalogue et les pharmacies de garde à Ouagadougou.',
    'INFORMATION'
)
ON CONFLICT (id_notification) DO NOTHING;

INSERT INTO notification_utilisateur (id_notification_utilisateur, id_notification, id_utilisateur, est_lue, est_envoyee)
SELECT
    '97000000-0000-4000-8000-000000000011',
    '97000000-0000-4000-8000-000000000001',
    u.id_utilisateur,
    FALSE,
    TRUE
FROM utilisateur u
WHERE u.telephone = '76000001'
ON CONFLICT (id_notification, id_utilisateur) DO NOTHING;
