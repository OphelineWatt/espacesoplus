-- =====================================================================
-- Espaces O+ : données de référence (liste de départ)
-- 12 catégories, 91 sous-catégories (chapitre 7 du CDC)
-- et 46 points de confort positifs, proposés par catégorie.
-- Deuxième script à lancer, après V1__init.sql.
--
-- Les codes de catégories et sous-catégories servent de slugs dans les URL :
-- ils restent en français car ce sont des données affichées.
-- =====================================================================

SET NAMES utf8mb4;

-- 1. Les 12 catégories
INSERT INTO category (code, label, display_order) VALUES
    ('restauration', 'Restauration', 1),
    ('commerces', 'Commerces', 2),
    ('sante', 'Santé', 3),
    ('education-travail', 'Éducation / travail', 4),
    ('administration-services', 'Administration / services', 5),
    ('loisirs-culture', 'Loisirs / culture', 6),
    ('nature-exterieur', 'Nature / extérieur', 7),
    ('sport', 'Sport', 8),
    ('transport-stationnement', 'Transport / stationnement', 9),
    ('hebergement', 'Hébergement', 10),
    ('animaux', 'Animaux', 11),
    ('culte-memoire', 'Culte / mémoire', 12);

-- 2. Les sous-catégories
INSERT INTO subcategory (category_id, code, label, display_order)
SELECT id, 'restaurant', 'Restaurant', 1 FROM category WHERE code = 'restauration'
UNION ALL SELECT id, 'cafe', 'Café', 2 FROM category WHERE code = 'restauration'
UNION ALL SELECT id, 'salon-de-the', 'Salon de thé', 3 FROM category WHERE code = 'restauration'
UNION ALL SELECT id, 'bar-pub', 'Bar / pub', 4 FROM category WHERE code = 'restauration'
UNION ALL SELECT id, 'restauration-rapide', 'Restauration rapide', 5 FROM category WHERE code = 'restauration'
UNION ALL SELECT id, 'glacier', 'Glacier', 6 FROM category WHERE code = 'restauration'
UNION ALL SELECT id, 'autre-restauration', 'Autre', 7 FROM category WHERE code = 'restauration'
UNION ALL SELECT id, 'supermarche', 'Supermarché', 1 FROM category WHERE code = 'commerces'
UNION ALL SELECT id, 'epicerie', 'Épicerie', 2 FROM category WHERE code = 'commerces'
UNION ALL SELECT id, 'boulangerie', 'Boulangerie', 3 FROM category WHERE code = 'commerces'
UNION ALL SELECT id, 'centre-commercial', 'Centre commercial', 4 FROM category WHERE code = 'commerces'
UNION ALL SELECT id, 'vetements-chaussures', 'Vêtements / chaussures', 5 FROM category WHERE code = 'commerces'
UNION ALL SELECT id, 'librairie', 'Librairie', 6 FROM category WHERE code = 'commerces'
UNION ALL SELECT id, 'maison-bricolage', 'Maison / bricolage', 7 FROM category WHERE code = 'commerces'
UNION ALL SELECT id, 'boutique-sport', 'Boutique de sport', 8 FROM category WHERE code = 'commerces'
UNION ALL SELECT id, 'beaute-parfumerie', 'Beauté / parfumerie', 9 FROM category WHERE code = 'commerces'
UNION ALL SELECT id, 'marche-couvert', 'Marché couvert', 10 FROM category WHERE code = 'commerces'
UNION ALL SELECT id, 'autre-magasin', 'Autre magasin', 11 FROM category WHERE code = 'commerces'
UNION ALL SELECT id, 'pharmacie', 'Pharmacie', 1 FROM category WHERE code = 'sante'
UNION ALL SELECT id, 'cabinet-medical', 'Cabinet médical ou paramédical', 2 FROM category WHERE code = 'sante'
UNION ALL SELECT id, 'hopital-clinique', 'Hôpital / clinique / urgences', 3 FROM category WHERE code = 'sante'
UNION ALL SELECT id, 'cabinet-dentaire', 'Cabinet dentaire', 4 FROM category WHERE code = 'sante'
UNION ALL SELECT id, 'laboratoire', 'Laboratoire d''analyses', 5 FROM category WHERE code = 'sante'
UNION ALL SELECT id, 'centre-imagerie', 'Centre d''imagerie', 6 FROM category WHERE code = 'sante'
UNION ALL SELECT id, 'opticien', 'Opticien', 7 FROM category WHERE code = 'sante'
UNION ALL SELECT id, 'materiel-medical', 'Matériel médical', 8 FROM category WHERE code = 'sante'
UNION ALL SELECT id, 'autre-sante', 'Autre', 9 FROM category WHERE code = 'sante'
UNION ALL SELECT id, 'bibliotheque', 'Bibliothèque', 1 FROM category WHERE code = 'education-travail'
UNION ALL SELECT id, 'coworking', 'Coworking', 2 FROM category WHERE code = 'education-travail'
UNION ALL SELECT id, 'ecole', 'École', 3 FROM category WHERE code = 'education-travail'
UNION ALL SELECT id, 'universite', 'Université', 4 FROM category WHERE code = 'education-travail'
UNION ALL SELECT id, 'centre-formation', 'Centre de formation', 5 FROM category WHERE code = 'education-travail'
UNION ALL SELECT id, 'autre-education', 'Autre', 6 FROM category WHERE code = 'education-travail'
UNION ALL SELECT id, 'mairie-administration', 'Mairie / administration', 1 FROM category WHERE code = 'administration-services'
UNION ALL SELECT id, 'service-public', 'Service public / sécurité', 2 FROM category WHERE code = 'administration-services'
UNION ALL SELECT id, 'banque-assurance', 'Banque / assurance', 3 FROM category WHERE code = 'administration-services'
UNION ALL SELECT id, 'poste', 'Poste', 4 FROM category WHERE code = 'administration-services'
UNION ALL SELECT id, 'coiffure-beaute', 'Coiffure / beauté / bien-être', 5 FROM category WHERE code = 'administration-services'
UNION ALL SELECT id, 'reparation', 'Réparation', 6 FROM category WHERE code = 'administration-services'
UNION ALL SELECT id, 'laverie', 'Laverie', 7 FROM category WHERE code = 'administration-services'
UNION ALL SELECT id, 'agence-services', 'Agence de services', 8 FROM category WHERE code = 'administration-services'
UNION ALL SELECT id, 'autre-service', 'Autre', 9 FROM category WHERE code = 'administration-services'
UNION ALL SELECT id, 'cinema', 'Cinéma', 1 FROM category WHERE code = 'loisirs-culture'
UNION ALL SELECT id, 'theatre', 'Théâtre', 2 FROM category WHERE code = 'loisirs-culture'
UNION ALL SELECT id, 'musee', 'Musée', 3 FROM category WHERE code = 'loisirs-culture'
UNION ALL SELECT id, 'salle-evenementielle', 'Salle événementielle', 4 FROM category WHERE code = 'loisirs-culture'
UNION ALL SELECT id, 'centre-culturel', 'Centre culturel', 5 FROM category WHERE code = 'loisirs-culture'
UNION ALL SELECT id, 'parc-attractions', 'Parc d''attractions', 6 FROM category WHERE code = 'loisirs-culture'
UNION ALL SELECT id, 'bowling-jeux', 'Bowling / jeux', 7 FROM category WHERE code = 'loisirs-culture'
UNION ALL SELECT id, 'salle-concert', 'Salle de concert', 8 FROM category WHERE code = 'loisirs-culture'
UNION ALL SELECT id, 'autre-loisir', 'Autre', 9 FROM category WHERE code = 'loisirs-culture'
UNION ALL SELECT id, 'parc', 'Parc', 1 FROM category WHERE code = 'nature-exterieur'
UNION ALL SELECT id, 'jardin', 'Jardin', 2 FROM category WHERE code = 'nature-exterieur'
UNION ALL SELECT id, 'aire-de-jeux', 'Aire de jeux', 3 FROM category WHERE code = 'nature-exterieur'
UNION ALL SELECT id, 'aire-pique-nique', 'Aire de pique-nique', 4 FROM category WHERE code = 'nature-exterieur'
UNION ALL SELECT id, 'site-naturel', 'Site naturel', 5 FROM category WHERE code = 'nature-exterieur'
UNION ALL SELECT id, 'plage', 'Plage', 6 FROM category WHERE code = 'nature-exterieur'
UNION ALL SELECT id, 'autre-exterieur', 'Autre', 7 FROM category WHERE code = 'nature-exterieur'
UNION ALL SELECT id, 'salle-de-sport', 'Salle de sport', 1 FROM category WHERE code = 'sport'
UNION ALL SELECT id, 'club-complexe', 'Club / complexe', 2 FROM category WHERE code = 'sport'
UNION ALL SELECT id, 'terrain-stade', 'Terrain / stade', 3 FROM category WHERE code = 'sport'
UNION ALL SELECT id, 'piscine', 'Piscine', 4 FROM category WHERE code = 'sport'
UNION ALL SELECT id, 'golf', 'Golf', 5 FROM category WHERE code = 'sport'
UNION ALL SELECT id, 'sport-interieur', 'Sport intérieur', 6 FROM category WHERE code = 'sport'
UNION ALL SELECT id, 'autre-sport', 'Autre', 7 FROM category WHERE code = 'sport'
UNION ALL SELECT id, 'parking', 'Parking', 1 FROM category WHERE code = 'transport-stationnement'
UNION ALL SELECT id, 'gare', 'Gare', 2 FROM category WHERE code = 'transport-stationnement'
UNION ALL SELECT id, 'gare-routiere', 'Gare routière', 3 FROM category WHERE code = 'transport-stationnement'
UNION ALL SELECT id, 'station-transport', 'Station bus / tram / métro', 4 FROM category WHERE code = 'transport-stationnement'
UNION ALL SELECT id, 'aeroport', 'Aéroport', 5 FROM category WHERE code = 'transport-stationnement'
UNION ALL SELECT id, 'port', 'Port', 6 FROM category WHERE code = 'transport-stationnement'
UNION ALL SELECT id, 'agence-location', 'Agence de location', 7 FROM category WHERE code = 'transport-stationnement'
UNION ALL SELECT id, 'aire-de-services', 'Aire de services', 8 FROM category WHERE code = 'transport-stationnement'
UNION ALL SELECT id, 'autre-transport', 'Autre', 9 FROM category WHERE code = 'transport-stationnement'
UNION ALL SELECT id, 'hotel', 'Hôtel', 1 FROM category WHERE code = 'hebergement'
UNION ALL SELECT id, 'auberge', 'Auberge', 2 FROM category WHERE code = 'hebergement'
UNION ALL SELECT id, 'camping', 'Camping', 3 FROM category WHERE code = 'hebergement'
UNION ALL SELECT id, 'residence-tourisme', 'Résidence de tourisme', 4 FROM category WHERE code = 'hebergement'
UNION ALL SELECT id, 'chambre-hotes-gite', 'Chambre d''hôtes / gîte', 5 FROM category WHERE code = 'hebergement'
UNION ALL SELECT id, 'village-vacances', 'Village vacances', 6 FROM category WHERE code = 'hebergement'
UNION ALL SELECT id, 'autre-hebergement', 'Autre', 7 FROM category WHERE code = 'hebergement'
UNION ALL SELECT id, 'veterinaire', 'Vétérinaire', 1 FROM category WHERE code = 'animaux'
UNION ALL SELECT id, 'animalerie', 'Animalerie', 2 FROM category WHERE code = 'animaux'
UNION ALL SELECT id, 'parc-canin', 'Parc canin', 3 FROM category WHERE code = 'animaux'
UNION ALL SELECT id, 'refuge-pension', 'Refuge / pension', 4 FROM category WHERE code = 'animaux'
UNION ALL SELECT id, 'toilettage', 'Toilettage', 5 FROM category WHERE code = 'animaux'
UNION ALL SELECT id, 'autre-animaux', 'Autre', 6 FROM category WHERE code = 'animaux'
UNION ALL SELECT id, 'lieu-de-culte', 'Lieu de culte', 1 FROM category WHERE code = 'culte-memoire'
UNION ALL SELECT id, 'cimetiere', 'Cimetière', 2 FROM category WHERE code = 'culte-memoire'
UNION ALL SELECT id, 'memorial', 'Mémorial', 3 FROM category WHERE code = 'culte-memoire'
UNION ALL SELECT id, 'autre-culte', 'Autre', 4 FROM category WHERE code = 'culte-memoire';

-- 3. Les points de confort de départ (créés par l'équipe, donc déjà validés)
INSERT INTO comfort_point (label, status) VALUES
    ('Entrée large', 'APPROVED'),
    ('Personnel bienveillant', 'APPROVED'),
    ('Toilettes spacieuses', 'APPROVED'),
    ('Tables espacées', 'APPROVED'),
    ('Chaises sans accoudoirs', 'APPROVED'),
    ('Chaises solides et stables', 'APPROVED'),
    ('Banquettes ou fauteuils larges', 'APPROVED'),
    ('Passage facile entre les tables', 'APPROVED'),
    ('Place sous la table', 'APPROVED'),
    ('Allées larges', 'APPROVED'),
    ('Cabines d''essayage spacieuses', 'APPROVED'),
    ('Caisse facile d''accès', 'APPROVED'),
    ('Sièges pour se reposer', 'APPROVED'),
    ('Rayon grandes tailles', 'APPROVED'),
    ('Salle d''attente spacieuse', 'APPROVED'),
    ('Sièges larges sans accoudoirs', 'APPROVED'),
    ('Table d''examen large et solide', 'APPROVED'),
    ('Brassard de tension grande taille', 'APPROVED'),
    ('Matériel adapté aux grands gabarits', 'APPROVED'),
    ('Bureaux spacieux', 'APPROVED'),
    ('Fauteuils confortables', 'APPROVED'),
    ('Guichet facile d''accès', 'APPROVED'),
    ('Fauteuil de soin ou de coiffure large', 'APPROVED'),
    ('Sièges larges', 'APPROVED'),
    ('Rangées espacées', 'APPROVED'),
    ('Sièges sans accoudoirs disponibles', 'APPROVED'),
    ('Bancs pour se reposer', 'APPROVED'),
    ('Portiques larges', 'APPROVED'),
    ('Bancs solides', 'APPROVED'),
    ('Bancs réguliers le long du parcours', 'APPROVED'),
    ('Chemins larges et réguliers', 'APPROVED'),
    ('Pentes douces', 'APPROVED'),
    ('Vestiaires spacieux', 'APPROVED'),
    ('Machines solides', 'APPROVED'),
    ('Équipements adaptés aux grands gabarits', 'APPROVED'),
    ('Bancs larges', 'APPROVED'),
    ('Ambiance sans jugement', 'APPROVED'),
    ('Sièges larges en zone d''attente', 'APPROVED'),
    ('Places de stationnement larges', 'APPROVED'),
    ('Bancs à l''arrêt', 'APPROVED'),
    ('Lit large et solide', 'APPROVED'),
    ('Douche spacieuse', 'APPROVED'),
    ('Chambre spacieuse', 'APPROVED'),
    ('Fauteuil confortable', 'APPROVED'),
    ('Sièges solides', 'APPROVED'),
    ('Comptoir facile d''accès', 'APPROVED');

-- 4. Les points proposés pour chaque catégorie, dans l'ordre d'affichage
--    (les 3 premiers sont communs à toutes les catégories)
INSERT INTO category_comfort_point (category_id, comfort_point_id, display_order)
SELECT c.id, p.id, 1 FROM category c, comfort_point p WHERE c.code = 'restauration' AND p.label = 'Entrée large'
UNION ALL SELECT c.id, p.id, 2 FROM category c, comfort_point p WHERE c.code = 'restauration' AND p.label = 'Personnel bienveillant'
UNION ALL SELECT c.id, p.id, 3 FROM category c, comfort_point p WHERE c.code = 'restauration' AND p.label = 'Toilettes spacieuses'
UNION ALL SELECT c.id, p.id, 4 FROM category c, comfort_point p WHERE c.code = 'restauration' AND p.label = 'Tables espacées'
UNION ALL SELECT c.id, p.id, 5 FROM category c, comfort_point p WHERE c.code = 'restauration' AND p.label = 'Chaises sans accoudoirs'
UNION ALL SELECT c.id, p.id, 6 FROM category c, comfort_point p WHERE c.code = 'restauration' AND p.label = 'Chaises solides et stables'
UNION ALL SELECT c.id, p.id, 7 FROM category c, comfort_point p WHERE c.code = 'restauration' AND p.label = 'Banquettes ou fauteuils larges'
UNION ALL SELECT c.id, p.id, 8 FROM category c, comfort_point p WHERE c.code = 'restauration' AND p.label = 'Passage facile entre les tables'
UNION ALL SELECT c.id, p.id, 9 FROM category c, comfort_point p WHERE c.code = 'restauration' AND p.label = 'Place sous la table'
UNION ALL SELECT c.id, p.id, 1 FROM category c, comfort_point p WHERE c.code = 'commerces' AND p.label = 'Entrée large'
UNION ALL SELECT c.id, p.id, 2 FROM category c, comfort_point p WHERE c.code = 'commerces' AND p.label = 'Personnel bienveillant'
UNION ALL SELECT c.id, p.id, 3 FROM category c, comfort_point p WHERE c.code = 'commerces' AND p.label = 'Toilettes spacieuses'
UNION ALL SELECT c.id, p.id, 4 FROM category c, comfort_point p WHERE c.code = 'commerces' AND p.label = 'Allées larges'
UNION ALL SELECT c.id, p.id, 5 FROM category c, comfort_point p WHERE c.code = 'commerces' AND p.label = 'Cabines d''essayage spacieuses'
UNION ALL SELECT c.id, p.id, 6 FROM category c, comfort_point p WHERE c.code = 'commerces' AND p.label = 'Caisse facile d''accès'
UNION ALL SELECT c.id, p.id, 7 FROM category c, comfort_point p WHERE c.code = 'commerces' AND p.label = 'Sièges pour se reposer'
UNION ALL SELECT c.id, p.id, 8 FROM category c, comfort_point p WHERE c.code = 'commerces' AND p.label = 'Rayon grandes tailles'
UNION ALL SELECT c.id, p.id, 1 FROM category c, comfort_point p WHERE c.code = 'sante' AND p.label = 'Entrée large'
UNION ALL SELECT c.id, p.id, 2 FROM category c, comfort_point p WHERE c.code = 'sante' AND p.label = 'Personnel bienveillant'
UNION ALL SELECT c.id, p.id, 3 FROM category c, comfort_point p WHERE c.code = 'sante' AND p.label = 'Toilettes spacieuses'
UNION ALL SELECT c.id, p.id, 4 FROM category c, comfort_point p WHERE c.code = 'sante' AND p.label = 'Salle d''attente spacieuse'
UNION ALL SELECT c.id, p.id, 5 FROM category c, comfort_point p WHERE c.code = 'sante' AND p.label = 'Sièges larges sans accoudoirs'
UNION ALL SELECT c.id, p.id, 6 FROM category c, comfort_point p WHERE c.code = 'sante' AND p.label = 'Table d''examen large et solide'
UNION ALL SELECT c.id, p.id, 7 FROM category c, comfort_point p WHERE c.code = 'sante' AND p.label = 'Brassard de tension grande taille'
UNION ALL SELECT c.id, p.id, 8 FROM category c, comfort_point p WHERE c.code = 'sante' AND p.label = 'Matériel adapté aux grands gabarits'
UNION ALL SELECT c.id, p.id, 1 FROM category c, comfort_point p WHERE c.code = 'education-travail' AND p.label = 'Entrée large'
UNION ALL SELECT c.id, p.id, 2 FROM category c, comfort_point p WHERE c.code = 'education-travail' AND p.label = 'Personnel bienveillant'
UNION ALL SELECT c.id, p.id, 3 FROM category c, comfort_point p WHERE c.code = 'education-travail' AND p.label = 'Toilettes spacieuses'
UNION ALL SELECT c.id, p.id, 4 FROM category c, comfort_point p WHERE c.code = 'education-travail' AND p.label = 'Bureaux spacieux'
UNION ALL SELECT c.id, p.id, 5 FROM category c, comfort_point p WHERE c.code = 'education-travail' AND p.label = 'Chaises sans accoudoirs'
UNION ALL SELECT c.id, p.id, 6 FROM category c, comfort_point p WHERE c.code = 'education-travail' AND p.label = 'Place sous la table'
UNION ALL SELECT c.id, p.id, 7 FROM category c, comfort_point p WHERE c.code = 'education-travail' AND p.label = 'Fauteuils confortables'
UNION ALL SELECT c.id, p.id, 1 FROM category c, comfort_point p WHERE c.code = 'administration-services' AND p.label = 'Entrée large'
UNION ALL SELECT c.id, p.id, 2 FROM category c, comfort_point p WHERE c.code = 'administration-services' AND p.label = 'Personnel bienveillant'
UNION ALL SELECT c.id, p.id, 3 FROM category c, comfort_point p WHERE c.code = 'administration-services' AND p.label = 'Toilettes spacieuses'
UNION ALL SELECT c.id, p.id, 4 FROM category c, comfort_point p WHERE c.code = 'administration-services' AND p.label = 'Salle d''attente spacieuse'
UNION ALL SELECT c.id, p.id, 5 FROM category c, comfort_point p WHERE c.code = 'administration-services' AND p.label = 'Sièges larges sans accoudoirs'
UNION ALL SELECT c.id, p.id, 6 FROM category c, comfort_point p WHERE c.code = 'administration-services' AND p.label = 'Guichet facile d''accès'
UNION ALL SELECT c.id, p.id, 7 FROM category c, comfort_point p WHERE c.code = 'administration-services' AND p.label = 'Fauteuil de soin ou de coiffure large'
UNION ALL SELECT c.id, p.id, 1 FROM category c, comfort_point p WHERE c.code = 'loisirs-culture' AND p.label = 'Entrée large'
UNION ALL SELECT c.id, p.id, 2 FROM category c, comfort_point p WHERE c.code = 'loisirs-culture' AND p.label = 'Personnel bienveillant'
UNION ALL SELECT c.id, p.id, 3 FROM category c, comfort_point p WHERE c.code = 'loisirs-culture' AND p.label = 'Toilettes spacieuses'
UNION ALL SELECT c.id, p.id, 4 FROM category c, comfort_point p WHERE c.code = 'loisirs-culture' AND p.label = 'Sièges larges'
UNION ALL SELECT c.id, p.id, 5 FROM category c, comfort_point p WHERE c.code = 'loisirs-culture' AND p.label = 'Rangées espacées'
UNION ALL SELECT c.id, p.id, 6 FROM category c, comfort_point p WHERE c.code = 'loisirs-culture' AND p.label = 'Sièges sans accoudoirs disponibles'
UNION ALL SELECT c.id, p.id, 7 FROM category c, comfort_point p WHERE c.code = 'loisirs-culture' AND p.label = 'Bancs pour se reposer'
UNION ALL SELECT c.id, p.id, 8 FROM category c, comfort_point p WHERE c.code = 'loisirs-culture' AND p.label = 'Portiques larges'
UNION ALL SELECT c.id, p.id, 1 FROM category c, comfort_point p WHERE c.code = 'nature-exterieur' AND p.label = 'Entrée large'
UNION ALL SELECT c.id, p.id, 2 FROM category c, comfort_point p WHERE c.code = 'nature-exterieur' AND p.label = 'Personnel bienveillant'
UNION ALL SELECT c.id, p.id, 3 FROM category c, comfort_point p WHERE c.code = 'nature-exterieur' AND p.label = 'Toilettes spacieuses'
UNION ALL SELECT c.id, p.id, 4 FROM category c, comfort_point p WHERE c.code = 'nature-exterieur' AND p.label = 'Bancs solides'
UNION ALL SELECT c.id, p.id, 5 FROM category c, comfort_point p WHERE c.code = 'nature-exterieur' AND p.label = 'Bancs réguliers le long du parcours'
UNION ALL SELECT c.id, p.id, 6 FROM category c, comfort_point p WHERE c.code = 'nature-exterieur' AND p.label = 'Chemins larges et réguliers'
UNION ALL SELECT c.id, p.id, 7 FROM category c, comfort_point p WHERE c.code = 'nature-exterieur' AND p.label = 'Pentes douces'
UNION ALL SELECT c.id, p.id, 1 FROM category c, comfort_point p WHERE c.code = 'sport' AND p.label = 'Entrée large'
UNION ALL SELECT c.id, p.id, 2 FROM category c, comfort_point p WHERE c.code = 'sport' AND p.label = 'Personnel bienveillant'
UNION ALL SELECT c.id, p.id, 3 FROM category c, comfort_point p WHERE c.code = 'sport' AND p.label = 'Toilettes spacieuses'
UNION ALL SELECT c.id, p.id, 4 FROM category c, comfort_point p WHERE c.code = 'sport' AND p.label = 'Vestiaires spacieux'
UNION ALL SELECT c.id, p.id, 5 FROM category c, comfort_point p WHERE c.code = 'sport' AND p.label = 'Machines solides'
UNION ALL SELECT c.id, p.id, 6 FROM category c, comfort_point p WHERE c.code = 'sport' AND p.label = 'Équipements adaptés aux grands gabarits'
UNION ALL SELECT c.id, p.id, 7 FROM category c, comfort_point p WHERE c.code = 'sport' AND p.label = 'Bancs larges'
UNION ALL SELECT c.id, p.id, 8 FROM category c, comfort_point p WHERE c.code = 'sport' AND p.label = 'Ambiance sans jugement'
UNION ALL SELECT c.id, p.id, 1 FROM category c, comfort_point p WHERE c.code = 'transport-stationnement' AND p.label = 'Entrée large'
UNION ALL SELECT c.id, p.id, 2 FROM category c, comfort_point p WHERE c.code = 'transport-stationnement' AND p.label = 'Personnel bienveillant'
UNION ALL SELECT c.id, p.id, 3 FROM category c, comfort_point p WHERE c.code = 'transport-stationnement' AND p.label = 'Toilettes spacieuses'
UNION ALL SELECT c.id, p.id, 4 FROM category c, comfort_point p WHERE c.code = 'transport-stationnement' AND p.label = 'Sièges larges en zone d''attente'
UNION ALL SELECT c.id, p.id, 5 FROM category c, comfort_point p WHERE c.code = 'transport-stationnement' AND p.label = 'Portiques larges'
UNION ALL SELECT c.id, p.id, 6 FROM category c, comfort_point p WHERE c.code = 'transport-stationnement' AND p.label = 'Places de stationnement larges'
UNION ALL SELECT c.id, p.id, 7 FROM category c, comfort_point p WHERE c.code = 'transport-stationnement' AND p.label = 'Bancs à l''arrêt'
UNION ALL SELECT c.id, p.id, 1 FROM category c, comfort_point p WHERE c.code = 'hebergement' AND p.label = 'Entrée large'
UNION ALL SELECT c.id, p.id, 2 FROM category c, comfort_point p WHERE c.code = 'hebergement' AND p.label = 'Personnel bienveillant'
UNION ALL SELECT c.id, p.id, 3 FROM category c, comfort_point p WHERE c.code = 'hebergement' AND p.label = 'Toilettes spacieuses'
UNION ALL SELECT c.id, p.id, 4 FROM category c, comfort_point p WHERE c.code = 'hebergement' AND p.label = 'Lit large et solide'
UNION ALL SELECT c.id, p.id, 5 FROM category c, comfort_point p WHERE c.code = 'hebergement' AND p.label = 'Douche spacieuse'
UNION ALL SELECT c.id, p.id, 6 FROM category c, comfort_point p WHERE c.code = 'hebergement' AND p.label = 'Chambre spacieuse'
UNION ALL SELECT c.id, p.id, 7 FROM category c, comfort_point p WHERE c.code = 'hebergement' AND p.label = 'Fauteuil confortable'
UNION ALL SELECT c.id, p.id, 8 FROM category c, comfort_point p WHERE c.code = 'hebergement' AND p.label = 'Places de stationnement larges'
UNION ALL SELECT c.id, p.id, 1 FROM category c, comfort_point p WHERE c.code = 'animaux' AND p.label = 'Entrée large'
UNION ALL SELECT c.id, p.id, 2 FROM category c, comfort_point p WHERE c.code = 'animaux' AND p.label = 'Personnel bienveillant'
UNION ALL SELECT c.id, p.id, 3 FROM category c, comfort_point p WHERE c.code = 'animaux' AND p.label = 'Toilettes spacieuses'
UNION ALL SELECT c.id, p.id, 4 FROM category c, comfort_point p WHERE c.code = 'animaux' AND p.label = 'Salle d''attente spacieuse'
UNION ALL SELECT c.id, p.id, 5 FROM category c, comfort_point p WHERE c.code = 'animaux' AND p.label = 'Sièges solides'
UNION ALL SELECT c.id, p.id, 6 FROM category c, comfort_point p WHERE c.code = 'animaux' AND p.label = 'Comptoir facile d''accès'
UNION ALL SELECT c.id, p.id, 1 FROM category c, comfort_point p WHERE c.code = 'culte-memoire' AND p.label = 'Entrée large'
UNION ALL SELECT c.id, p.id, 2 FROM category c, comfort_point p WHERE c.code = 'culte-memoire' AND p.label = 'Personnel bienveillant'
UNION ALL SELECT c.id, p.id, 3 FROM category c, comfort_point p WHERE c.code = 'culte-memoire' AND p.label = 'Toilettes spacieuses'
UNION ALL SELECT c.id, p.id, 4 FROM category c, comfort_point p WHERE c.code = 'culte-memoire' AND p.label = 'Bancs solides'
UNION ALL SELECT c.id, p.id, 5 FROM category c, comfort_point p WHERE c.code = 'culte-memoire' AND p.label = 'Allées larges'
UNION ALL SELECT c.id, p.id, 6 FROM category c, comfort_point p WHERE c.code = 'culte-memoire' AND p.label = 'Chemins larges et réguliers';

-- 5. Mots interdits : à compléter par l'admin (liste volontairement courte ici).
INSERT INTO forbidden_word (word) VALUES
    ('admin'), ('moderateur'), ('espaces-o');
