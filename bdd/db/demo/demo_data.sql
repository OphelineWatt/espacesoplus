-- =====================================================================
-- Espaces O+ : données de démonstration (facultatif)
-- 5 comptes, 5 lieux, 11 avis. Tout est FICTIF : personnes, lieux, adresses.
--
-- À lancer une seule fois, après V1__init.sql et V2__reference_data.sql,
-- sur une base sans compte ni lieu. NE JAMAIS lancer sur un serveur en ligne :
-- le mot de passe de ces comptes est écrit dans le README.
--
-- Les identifiants (1, 2, 3…) sont écrits à la main pour que les avis
-- puissent désigner facilement leur lieu et leur auteur.
-- =====================================================================

USE espacesoplus;
SET NAMES utf8mb4;

-- Tout est enregistré d'un coup au COMMIT, à la fin du script.
START TRANSACTION;

-- 1. Les comptes : 1 admin et 4 utilisateurs, avec le même mot de passe de démo.
--    On stocke seulement son empreinte BCrypt, jamais le mot de passe.
SET @demo_hash = '$2a$12$zrLFC6Iv8PfRWq5SxzHqhO0aaijfN5MBvgzUgcQ4ufjFAlaNpOaWa';

INSERT INTO user_account (id, username, email, password_hash, role, status, terms_version, terms_accepted_at, age_confirmed_at) VALUES
    (1, 'EquipeDemo',  'admin@example.test',     @demo_hash, 'ADMIN', 'ACTIVE', '1.0', UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
    (2, 'Tournesol',   'tournesol@example.test', @demo_hash, 'USER',  'ACTIVE', '1.0', UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
    (3, 'PetitNuage',  'nuage@example.test',     @demo_hash, 'USER',  'ACTIVE', '1.0', UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
    (4, 'Mirabelle',   'mirabelle@example.test', @demo_hash, 'USER',  'ACTIVE', '1.0', UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)),
    (5, 'RenardBleu',  'renard@example.test',    @demo_hash, 'USER',  'ACTIVE', '1.0', UTC_TIMESTAMP(6), UTC_TIMESTAMP(6));

-- 2. Le niveau de confort est facultatif : RenardBleu n'a rien renseigné.
INSERT INTO comfort_consent (user_id, comfort_level, consent_text_version) VALUES
    (2, 3, '1.0'),
    (3, 2, '1.0'),
    (4, 1, '1.0');

-- 3. Les lieux. Attention : MySQL attend POINT(latitude longitude).
--    Lieux 1, 2 et 5 : vérifiés par l'admin (écusson). Lieux 3 et 4 : en attente.
INSERT INTO place (id, subcategory_id, created_by, name, slug, address, postcode, city, location, description, verification, verified_by, verified_at) VALUES
    (1, (SELECT id FROM subcategory WHERE code = 'cafe'), 2,
     'Café du Grand Fauteuil', 'cafe-du-grand-fauteuil-lyon', '1 rue Imaginaire', '69002', 'Lyon',
     ST_GeomFromText('POINT(45.7578 4.8320)', 4326),
     'Café fictif avec de grandes banquettes.', 'VERIFIED', 1, UTC_TIMESTAMP(6)),
    (2, (SELECT id FROM subcategory WHERE code = 'restaurant'), 3,
     'La Table Tranquille', 'la-table-tranquille-lyon', '2 rue Imaginaire', '69003', 'Lyon',
     ST_GeomFromText('POINT(45.7600 4.8490)', 4326),
     'Restaurant fictif, salle au rez-de-chaussée.', 'VERIFIED', 1, UTC_TIMESTAMP(6)),
    (3, (SELECT id FROM subcategory WHERE code = 'cinema'), 4,
     'Cinéma des Trois Lunes', 'cinema-des-trois-lunes-lyon', '3 rue Imaginaire', '69007', 'Lyon',
     ST_GeomFromText('POINT(45.7480 4.8420)', 4326),
     'Cinéma fictif de quartier.', 'PENDING', NULL, NULL),
    (4, (SELECT id FROM subcategory WHERE code = 'cabinet-medical'), 5,
     'Cabinet des Glycines', 'cabinet-des-glycines-villeurbanne', '4 rue Imaginaire', '69100', 'Villeurbanne',
     ST_GeomFromText('POINT(45.7670 4.8800)', 4326),
     'Cabinet médical fictif.', 'PENDING', NULL, NULL),
    (5, (SELECT id FROM subcategory WHERE code = 'parc'), 1,
     'Parc des Bancs Verts', 'parc-des-bancs-verts-lyon', '5 rue Imaginaire', '69006', 'Lyon',
     ST_GeomFromText('POINT(45.7700 4.8520)', 4326),
     'Parc fictif, encore sans avis.', 'VERIFIED', 1, UTC_TIMESTAMP(6));

-- 4. Les avis : une note sur 5 et un niveau de confort de 1 à 3.
INSERT INTO review (id, place_id, user_id, rating, comfort_level, comment, visit_date) VALUES
    (1,  1, 2, 5, 3, 'Banquettes très larges, je me suis senti à l''aise tout de suite.', '2026-11-01'),
    (2,  1, 3, 4, 3, 'Tables bien espacées et équipe accueillante.', '2026-11-01'),
    (3,  1, 4, 4, 2, 'Agréable, un peu serré le samedi.', '2026-12-01'),
    (4,  1, 5, 4, 2, NULL, NULL),
    (5,  2, 2, 3, 1, 'Bonne cuisine, mais les chaises sont étroites.', '2026-10-01'),
    (6,  2, 3, 4, 2, 'Demandez une table près de l''entrée, il y a plus de place.', '2026-11-01'),
    (7,  2, 4, 5, 2, 'Chaises solides et personnel attentif.', '2026-12-01'),
    (8,  3, 3, 2, 1, 'Fauteuils étroits avec accoudoirs fixes.', '2026-10-01'),
    (9,  3, 4, 3, 1, 'Entrée large, mais rangées serrées.', '2026-11-01'),
    (10, 3, 5, 4, 2, 'Les places du dernier rang sont plus confortables.', '2026-12-01'),
    (11, 4, 5, 5, 3, 'Salle d''attente spacieuse et sièges sans accoudoirs.', '2026-12-01');

-- 5. Les points de confort cochés dans les avis (points de la catégorie du lieu).
INSERT INTO review_comfort_point (review_id, comfort_point_id) VALUES
    (1,  (SELECT id FROM comfort_point WHERE label = 'Banquettes ou fauteuils larges')),
    (1,  (SELECT id FROM comfort_point WHERE label = 'Entrée large')),
    (2,  (SELECT id FROM comfort_point WHERE label = 'Tables espacées')),
    (2,  (SELECT id FROM comfort_point WHERE label = 'Personnel bienveillant')),
    (6,  (SELECT id FROM comfort_point WHERE label = 'Entrée large')),
    (7,  (SELECT id FROM comfort_point WHERE label = 'Chaises solides et stables')),
    (7,  (SELECT id FROM comfort_point WHERE label = 'Personnel bienveillant')),
    (9,  (SELECT id FROM comfort_point WHERE label = 'Entrée large')),
    (11, (SELECT id FROM comfort_point WHERE label = 'Salle d''attente spacieuse')),
    (11, (SELECT id FROM comfort_point WHERE label = 'Sièges larges sans accoudoirs'));

-- Un point ajouté par PetitNuage dans son avis : il attend la validation de l'admin.
INSERT INTO comfort_point (label, status, created_by) VALUES ('Terrasse avec chaises larges', 'PENDING', 3);
INSERT INTO review_comfort_point (review_id, comfort_point_id) VALUES
    (2, (SELECT id FROM comfort_point WHERE label = 'Terrasse avec chaises larges'));

-- 6. Quelques favoris
INSERT INTO favorite (user_id, place_id) VALUES (2, 1), (3, 1), (3, 2);

-- 7. Nombre d'avis, note moyenne et niveau des lieux.
--    Plus tard, c'est l'API qui fera ce calcul à chaque avis.
--    Un lieu sans avis n'est pas touché : il garde 0 avis et aucune note.
--    Niveau (RG24, RG25) : NULL (« À évaluer ») avec moins de 3 avis, sinon le plus
--    haut niveau N tel qu'au moins la moitié des avis donnent un niveau >= N.
--    (comfort_level >= 3 vaut 1 si c'est vrai, 0 sinon : AVG donne donc la proportion.)
UPDATE place p
JOIN (
    SELECT place_id,
           COUNT(*)    AS nb,
           AVG(rating) AS note,
           CASE
               WHEN COUNT(*) < 3                   THEN NULL
               WHEN AVG(comfort_level >= 3) >= 0.5 THEN 3
               WHEN AVG(comfort_level >= 2) >= 0.5 THEN 2
               ELSE 1
           END         AS niveau
    FROM review
    WHERE status = 'PUBLISHED'
    GROUP BY place_id
) r ON r.place_id = p.id
SET p.review_count   = r.nb,
    p.average_rating = r.note,
    p.comfort_level  = r.niveau
WHERE p.id BETWEEN 1 AND 5;   -- Workbench refuse un UPDATE sans WHERE sur une clé

COMMIT;

-- Contrôle : 5 lieux, niveaux attendus 3, 2, 1, NULL, NULL.
SELECT id, name, verification, review_count, average_rating, comfort_level
FROM place
ORDER BY id;
