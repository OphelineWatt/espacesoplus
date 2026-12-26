-- =====================================================================
-- Test rapide du schéma : quelques insertions valides, puis des insertions
-- qui DOIVENT être refusées par la base (chaque refus prouve une règle).
--
-- Lancement (depuis le dossier bdd) :
--   docker exec -i espaces-o-plus-db mysql --force -uespaces -p espacesoplus < db/test/smoke_test.sql
-- --force : MySQL continue après une erreur, pour voir tous les refus.
-- À lancer avant les données de démo (les identifiants 1 et 2 doivent être libres).
-- Tout est annulé à la fin (ROLLBACK) : aucune donnée de test n'est gardée.
-- =====================================================================

SET NAMES utf8mb4;
START TRANSACTION;

-- ---------- Insertions valides ----------
INSERT INTO user_account (id, username, email, password_hash, role, status, terms_version, terms_accepted_at, age_confirmed_at)
VALUES (1, 'Ophe', 'ophe@example.test', '$2a$10$abcdefghijklmnopqrstuuJ2c3Ov7F5uQ0p6u1zGQ0Zt9jv0b2n4C', 'ADMIN', 'ACTIVE', '1.0', NOW(6), NOW(6)),
       (2, 'Camille', 'camille@example.test', '$2a$10$abcdefghijklmnopqrstuuJ2c3Ov7F5uQ0p6u1zGQ0Zt9jv0b2n4D', 'USER', 'ACTIVE', '1.0', NOW(6), NOW(6));

INSERT INTO comfort_consent (user_id, comfort_level, consent_text_version) VALUES (2, 2, '1.0');

-- Lieu : POINT(latitude longitude) avec le SRID 4326
INSERT INTO place (id, subcategory_id, created_by, name, slug, address, postcode, city, location)
SELECT 1, id, 2, 'Café de la Gare', 'cafe-de-la-gare-lyon', '1 place de la Gare', '69002', 'Lyon',
       ST_GeomFromText('POINT(45.7485 4.8257)', 4326)
FROM subcategory WHERE code = 'cafe';

INSERT INTO review (id, place_id, user_id, rating, comfort_level, comment)
VALUES (1, 1, 2, 4, 2, 'Assises larges et stables, un peu serré aux heures de pointe.');

-- L'avis coche deux points de la liste du café (catégorie Restauration)…
INSERT INTO review_comfort_point (review_id, comfort_point_id)
SELECT 1, id FROM comfort_point WHERE label IN ('Tables espacées', 'Chaises sans accoudoirs');

-- …et ajoute son propre point : visible dans son avis, en attente de validation admin.
INSERT INTO comfort_point (id, label, status, created_by) VALUES (1000, 'Coussins moelleux sur les banquettes', 'PENDING', 2);
INSERT INTO review_comfort_point (review_id, comfort_point_id) VALUES (1, 1000);

INSERT INTO favorite (user_id, place_id) VALUES (2, 1);

SELECT 'Insertions valides OK' AS resultat;

-- Les points proposés quand on donne son avis sur un café :
SELECT p.label AS point_propose
FROM subcategory s
JOIN category_comfort_point ccp ON ccp.category_id = s.category_id
JOIN comfort_point p ON p.id = ccp.comfort_point_id AND p.status = 'APPROVED' AND p.active
WHERE s.code = 'cafe'
ORDER BY ccp.display_order;

-- Les points affichés sur l'avis (le point ajouté apparaît même s'il est en attente) :
SELECT p.label AS point_de_l_avis, p.status
FROM review_comfort_point rcp JOIN comfort_point p ON p.id = rcp.comfort_point_id
WHERE rcp.review_id = 1;

-- Distance en mètres entre le lieu et la place Bellecour
SELECT name, ROUND(ST_Distance_Sphere(location, ST_GeomFromText('POINT(45.7578 4.8320)', 4326))) AS distance_m
FROM place;

-- ---------- Insertions qui DOIVENT échouer ----------
SELECT 'Les 8 erreurs suivantes sont attendues' AS resultat;

-- RG02 : pseudo déjà pris (casse et accents ignorés) -> Duplicate entry
INSERT INTO user_account (username, email, password_hash, terms_version) VALUES ('ophé', 'autre@example.test', 'x', '1.0');

-- RG21 : deuxième avis du même utilisateur sur le même lieu -> Duplicate entry
INSERT INTO review (place_id, user_id, rating, comfort_level) VALUES (1, 2, 5, 3);

-- RG22 : note hors de 1 à 5 -> Check constraint 'ck_review_rating' is violated
INSERT INTO review (place_id, user_id, rating, comfort_level) VALUES (1, 1, 6, 2);

-- RG11 : niveau de confort hors de 1 à 3 -> Check constraint violated
INSERT INTO comfort_consent (user_id, comfort_level, consent_text_version) VALUES (1, 4, '1.0');

-- RG17 : refus de vérification sans motif -> Check constraint violated
UPDATE place SET verification = 'REJECTED' WHERE id = 1;

-- RG30 : même lieu deux fois en favori -> Duplicate entry
INSERT INTO favorite (user_id, place_id) VALUES (2, 1);

-- Clé étrangère : avis sur un lieu qui n'existe pas -> foreign key constraint fails
INSERT INTO review (place_id, user_id, rating, comfort_level) VALUES (999, 1, 3, 1);

-- Point de confort en double (casse et accents ignorés) -> Duplicate entry
INSERT INTO comfort_point (label, status, created_by) VALUES ('tables ESPACEES', 'PENDING', 2);

ROLLBACK;
