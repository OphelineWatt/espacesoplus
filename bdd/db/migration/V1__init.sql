-- =====================================================================
-- Espaces O+ : schéma de la base, lot 1 (cœur métier)
-- MySQL 8.4 LTS, InnoDB, utf8mb4 / utf8mb4_0900_ai_ci
--
-- Premier script à lancer, sur une base vide (voir le README) :
--   - à la main, dans MySQL Workbench ou en ligne de commande ;
--   - ou automatiquement par Docker, au premier démarrage du conteneur MySQL.
--
-- Conventions :
--   - noms de tables et de colonnes en anglais, au singulier, en snake_case ;
--   - clé primaire « id » BIGINT auto-incrémentée (sauf tables d'association) ;
--   - dates en DATETIME(6), toujours en UTC (le serveur est réglé en UTC) ;
--   - statuts en ENUM, lus côté Java avec @Enumerated(EnumType.STRING) ;
--   - suppression logique (status = 'DELETED') pour comptes, lieux et avis.
-- Les références RGxx renvoient aux règles de gestion du cahier des charges.
-- =====================================================================

SET NAMES utf8mb4;

-- ---------------------------------------------------------------------
-- 1. Comptes
-- ---------------------------------------------------------------------

-- « user » est un mot réservé en SQL : la table s'appelle user_account.
CREATE TABLE user_account (
    id                      BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    -- NULL seulement pour un compte supprimé (données personnelles effacées, RG08).
    -- La collation _ai_ci rend l'unicité insensible à la casse et aux accents (RG02).
    username                VARCHAR(30)  NULL,
    email                   VARCHAR(254) NULL,
    password_hash           CHAR(60)     NULL COMMENT 'BCrypt ; NULL si connexion Google seule (RG04)',
    google_sub              VARCHAR(255) NULL COMMENT 'Identifiant Google (OpenID « sub »)',
    role                    ENUM('USER', 'ADMIN') NOT NULL DEFAULT 'USER',
    status                  ENUM('UNVERIFIED', 'ACTIVE', 'SUSPENDED', 'BANNED', 'DELETED')
                            NOT NULL DEFAULT 'UNVERIFIED',
    avatar_path             VARCHAR(255) NULL,
    username_changed_at     DATETIME(6)  NULL COMMENT 'Un changement tous les 30 jours (RG02)',
    terms_version           VARCHAR(20)  NULL COMMENT 'Version des CGU acceptée (RG03)',
    terms_accepted_at       DATETIME(6)  NULL,
    age_confirmed_at        DATETIME(6)  NULL COMMENT 'Attestation « au moins 15 ans » (RG03)',
    -- Préférences (6.5)
    email_on_place_review   BOOLEAN NOT NULL DEFAULT TRUE COMMENT 'Email « mon lieu a été vérifié ou refusé »',
    email_on_edit_request   BOOLEAN NOT NULL DEFAULT TRUE COMMENT 'Email « ma demande de modification a été traitée »',
    email_on_photo_review   BOOLEAN NOT NULL DEFAULT TRUE COMMENT 'Email « ma photo principale a été traitée »',
    route_service           ENUM('ASK', 'OSM', 'GOOGLE_MAPS', 'APPLE_MAPS') NOT NULL DEFAULT 'ASK',
    last_login_at           DATETIME(6)  NULL,
    deleted_at              DATETIME(6)  NULL,
    created_at              DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at              DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    CONSTRAINT pk_user_account PRIMARY KEY (id),
    CONSTRAINT uq_user_account_username   UNIQUE (username),
    CONSTRAINT uq_user_account_email      UNIQUE (email),
    CONSTRAINT uq_user_account_google_sub UNIQUE (google_sub),
    -- Un compte non supprimé a toujours un pseudo et un email.
    CONSTRAINT ck_user_account_identity CHECK (
        status = 'DELETED' OR (username IS NOT NULL AND email IS NOT NULL)
    ),
    -- Un compte non supprimé peut se connecter par mot de passe ou par Google.
    CONSTRAINT ck_user_account_login CHECK (
        status = 'DELETED' OR password_hash IS NOT NULL OR google_sub IS NOT NULL
    ),
    CONSTRAINT ck_user_account_username_length CHECK (
        username IS NULL OR CHAR_LENGTH(username) BETWEEN 3 AND 30
    )
) ENGINE = InnoDB;

-- Niveau de confort de l'utilisateur : donnée de santé (RGPD art. 9).
-- Table séparée : facultative (RG10), consentement daté et versionné (RG11),
-- ligne supprimée physiquement au retrait du consentement.
CREATE TABLE comfort_consent (
    user_id                 BIGINT UNSIGNED NOT NULL,
    comfort_level           TINYINT UNSIGNED NOT NULL,
    consent_text_version    VARCHAR(20) NOT NULL,
    consented_at            DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at              DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    CONSTRAINT pk_comfort_consent PRIMARY KEY (user_id),
    CONSTRAINT fk_comfort_consent_user FOREIGN KEY (user_id)
        REFERENCES user_account (id) ON DELETE CASCADE,
    CONSTRAINT ck_comfort_consent_level CHECK (comfort_level BETWEEN 1 AND 3)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- 2. Classement des lieux et points de confort
-- Catégories et sous-catégories : données administrables, jamais supprimées
-- physiquement (on les désactive).
-- ---------------------------------------------------------------------

CREATE TABLE category (
    id                      BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    code                    VARCHAR(50)  NOT NULL COMMENT 'Code stable, sert de slug dans les URL',
    label                   VARCHAR(80)  NOT NULL,
    icon                    VARCHAR(50)  NULL,
    display_order           SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    active                  BOOLEAN NOT NULL DEFAULT TRUE,
    created_at              DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at              DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    CONSTRAINT pk_category PRIMARY KEY (id),
    CONSTRAINT uq_category_code UNIQUE (code)
) ENGINE = InnoDB;

CREATE TABLE subcategory (
    id                      BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    category_id             BIGINT UNSIGNED NOT NULL,
    code                    VARCHAR(50)  NOT NULL,
    label                   VARCHAR(80)  NOT NULL,
    display_order           SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    active                  BOOLEAN NOT NULL DEFAULT TRUE,
    created_at              DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at              DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    CONSTRAINT pk_subcategory PRIMARY KEY (id),
    CONSTRAINT uq_subcategory_code UNIQUE (code),
    CONSTRAINT fk_subcategory_category FOREIGN KEY (category_id) REFERENCES category (id)
) ENGINE = InnoDB;

-- Point de confort : un point POSITIF qu'un avis peut cocher,
-- ex. « Chaises sans accoudoirs ». L'application ne propose aucun point négatif.
--   - points de départ : créés par l'équipe (created_by NULL), statut APPROVED ;
--   - point ajouté par un utilisateur : statut PENDING, affiché tout de suite
--     dans son avis ; l'API le refuse s'il contient un mot de forbidden_word.
-- Les points ne calculent jamais le niveau du lieu (RG27) : ils l'expliquent
-- et servent de filtre.
CREATE TABLE comfort_point (
    id                      BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    -- Unique, casse et accents ignorés : « Chaises larges » = « chaises LARGES ».
    label                   VARCHAR(80)  NOT NULL,
    status                  ENUM('APPROVED', 'PENDING', 'REJECTED') NOT NULL DEFAULT 'PENDING',
    created_by              BIGINT UNSIGNED NULL COMMENT 'NULL = point de la liste de départ',
    reviewed_by             BIGINT UNSIGNED NULL COMMENT 'Admin qui a validé ou refusé le point',
    reviewed_at             DATETIME(6)  NULL,
    active                  BOOLEAN NOT NULL DEFAULT TRUE,
    created_at              DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at              DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    CONSTRAINT pk_comfort_point PRIMARY KEY (id),
    CONSTRAINT uq_comfort_point_label UNIQUE (label),
    CONSTRAINT fk_comfort_point_created_by  FOREIGN KEY (created_by)  REFERENCES user_account (id),
    CONSTRAINT fk_comfort_point_reviewed_by FOREIGN KEY (reviewed_by) REFERENCES user_account (id),
    CONSTRAINT ck_comfort_point_label_length CHECK (CHAR_LENGTH(label) BETWEEN 3 AND 80)
) ENGINE = InnoDB;

-- Association n,n PROPOSER_POUR : la liste de points proposée pour chaque catégorie.
-- Un même point (« Personnel bienveillant ») peut être proposé pour plusieurs catégories.
CREATE TABLE category_comfort_point (
    category_id             BIGINT UNSIGNED NOT NULL,
    comfort_point_id        BIGINT UNSIGNED NOT NULL,
    display_order           SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    CONSTRAINT pk_category_comfort_point PRIMARY KEY (category_id, comfort_point_id),
    CONSTRAINT fk_ccp_category      FOREIGN KEY (category_id)      REFERENCES category (id),
    CONSTRAINT fk_ccp_comfort_point FOREIGN KEY (comfort_point_id) REFERENCES comfort_point (id)
) ENGINE = InnoDB;

-- Mots interdits : utilisés par l'API pour refuser un point de confort
-- ou un pseudonyme contenant une insulte (liste administrable).
CREATE TABLE forbidden_word (
    id                      BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    word                    VARCHAR(50)  NOT NULL,
    created_at              DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    CONSTRAINT pk_forbidden_word PRIMARY KEY (id),
    CONSTRAINT uq_forbidden_word UNIQUE (word)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- 3. Lieux (chapitre 8)
-- ---------------------------------------------------------------------

CREATE TABLE place (
    id                      BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    subcategory_id          BIGINT UNSIGNED NOT NULL,
    created_by              BIGINT UNSIGNED NOT NULL COMMENT 'Association PROPOSER',
    verified_by             BIGINT UNSIGNED NULL     COMMENT 'Association VÉRIFIER (admin)',
    name                    VARCHAR(120) NOT NULL,
    slug                    VARCHAR(160) NOT NULL COMMENT 'Nom lisible dans l URL, ex. cafe-de-la-gare-lyon',
    -- Adresse : toujours issue du géocodage de la Géoplateforme (RG14)
    address                 VARCHAR(255) NOT NULL,
    postcode                CHAR(5)      NOT NULL,
    city                    VARCHAR(100) NOT NULL,
    insee_code              CHAR(5)      NULL,
    ban_id                  VARCHAR(50)  NULL COMMENT 'Identifiant Base Adresse Nationale',
    -- SRID 4326 = coordonnées GPS. Attention : avec ce SRID, MySQL lit POINT(latitude longitude).
    location                POINT        NOT NULL SRID 4326,
    phone                   VARCHAR(20)  NULL,
    website                 VARCHAR(255) NULL,
    opening_hours           VARCHAR(500) NULL,
    description             VARCHAR(1000) NULL,
    -- Trois statuts indépendants (3.2)
    verification            ENUM('PENDING', 'VERIFIED', 'REJECTED') NOT NULL DEFAULT 'PENDING'
                            COMMENT 'Écusson « Vérifié » quand VERIFIED (RG15, RG16)',
    visibility              ENUM('VISIBLE', 'HIDDEN', 'DELETED') NOT NULL DEFAULT 'VISIBLE',
    activity                ENUM('OPEN', 'TEMPORARILY_CLOSED', 'PERMANENTLY_CLOSED') NOT NULL DEFAULT 'OPEN',
    verified_at             DATETIME(6)  NULL,
    rejection_reason        VARCHAR(500) NULL,
    -- Valeurs calculées par l'API à chaque changement d'avis (RG24 à RG26)
    comfort_level           TINYINT UNSIGNED NULL COMMENT 'NULL = « À évaluer » (moins de 3 avis)',
    average_rating          DECIMAL(3, 2) NULL COMMENT 'NULL tant qu aucun avis',
    review_count            INT UNSIGNED NOT NULL DEFAULT 0,
    created_at              DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at              DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    CONSTRAINT pk_place PRIMARY KEY (id),
    CONSTRAINT uq_place_slug UNIQUE (slug),
    CONSTRAINT fk_place_subcategory FOREIGN KEY (subcategory_id) REFERENCES subcategory (id),
    CONSTRAINT fk_place_created_by  FOREIGN KEY (created_by)     REFERENCES user_account (id),
    CONSTRAINT fk_place_verified_by FOREIGN KEY (verified_by)    REFERENCES user_account (id),
    CONSTRAINT ck_place_name_length CHECK (CHAR_LENGTH(name) BETWEEN 2 AND 120),
    CONSTRAINT ck_place_comfort_level CHECK (comfort_level IS NULL OR comfort_level BETWEEN 1 AND 3),
    CONSTRAINT ck_place_average_rating CHECK (average_rating IS NULL OR average_rating BETWEEN 1 AND 5),
    -- Un refus exige un motif (RG17).
    CONSTRAINT ck_place_rejection_reason CHECK (verification <> 'REJECTED' OR rejection_reason IS NOT NULL),
    SPATIAL INDEX sx_place_location (location),
    FULLTEXT INDEX fx_place_name_city (name, city),
    INDEX ix_place_listing (visibility, verification, comfort_level)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- 4. Avis (chapitre 11)
-- ---------------------------------------------------------------------

CREATE TABLE review (
    id                      BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    place_id                BIGINT UNSIGNED NOT NULL COMMENT 'Association CONCERNER',
    user_id                 BIGINT UNSIGNED NOT NULL COMMENT 'Association RÉDIGER',
    rating                  TINYINT UNSIGNED NOT NULL COMMENT 'Note de 1 à 5 étoiles',
    comfort_level           TINYINT UNSIGNED NOT NULL COMMENT 'Niveau 1 à 3 pour lequel le lieu semble adapté',
    comment                 VARCHAR(500) NULL,
    visit_date              DATE NULL COMMENT 'Mois et année : on stocke le 1er du mois',
    status                  ENUM('PUBLISHED', 'HIDDEN', 'DELETED') NOT NULL DEFAULT 'PUBLISHED',
    edited_at               DATETIME(6) NULL COMMENT 'Affiche « Modifié le … »',
    created_at              DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at              DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    CONSTRAINT pk_review PRIMARY KEY (id),
    -- Un seul avis par utilisateur et par lieu (RG21).
    CONSTRAINT uq_review_place_user UNIQUE (place_id, user_id),
    CONSTRAINT fk_review_place FOREIGN KEY (place_id) REFERENCES place (id),
    CONSTRAINT fk_review_user  FOREIGN KEY (user_id)  REFERENCES user_account (id),
    CONSTRAINT ck_review_rating        CHECK (rating BETWEEN 1 AND 5),
    CONSTRAINT ck_review_comfort_level CHECK (comfort_level BETWEEN 1 AND 3),
    INDEX ix_review_place_status (place_id, status)
) ENGINE = InnoDB;

-- Association n,n COCHER : les points de confort cochés dans un avis.
CREATE TABLE review_comfort_point (
    review_id               BIGINT UNSIGNED NOT NULL,
    comfort_point_id        BIGINT UNSIGNED NOT NULL,
    CONSTRAINT pk_review_comfort_point PRIMARY KEY (review_id, comfort_point_id),
    CONSTRAINT fk_rcp_review        FOREIGN KEY (review_id)        REFERENCES review (id) ON DELETE CASCADE,
    CONSTRAINT fk_rcp_comfort_point FOREIGN KEY (comfort_point_id) REFERENCES comfort_point (id)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- 5. Photos (11.4)
-- ---------------------------------------------------------------------

CREATE TABLE photo (
    id                      BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    place_id                BIGINT UNSIGNED NOT NULL COMMENT 'Association ILLUSTRER',
    review_id               BIGINT UNSIGNED NULL     COMMENT 'Association ACCOMPAGNER (photo d avis)',
    user_id                 BIGINT UNSIGNED NOT NULL COMMENT 'Association DÉPOSER',
    photo_type              ENUM('REVIEW', 'MAIN') NOT NULL,
    status                  ENUM('PENDING', 'ACCEPTED', 'REJECTED', 'HIDDEN') NOT NULL,
    file_path               VARCHAR(255) NOT NULL COMMENT 'Nom aléatoire (UUID), version 1 600 px',
    thumbnail_path          VARCHAR(255) NOT NULL COMMENT 'Vignette 400 px',
    alt_text                VARCHAR(150) NULL,
    reviewed_at             DATETIME(6)  NULL COMMENT 'Date de validation ou de refus par un admin',
    created_at              DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at              DATETIME(6)  NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
    CONSTRAINT pk_photo PRIMARY KEY (id),
    CONSTRAINT uq_photo_file_path UNIQUE (file_path),
    CONSTRAINT fk_photo_place  FOREIGN KEY (place_id)  REFERENCES place (id),
    CONSTRAINT fk_photo_review FOREIGN KEY (review_id) REFERENCES review (id),
    CONSTRAINT fk_photo_user   FOREIGN KEY (user_id)   REFERENCES user_account (id),
    -- Une photo d'avis est rattachée à un avis ; une photo principale ne l'est pas.
    CONSTRAINT ck_photo_type_review CHECK (
        (photo_type = 'REVIEW' AND review_id IS NOT NULL)
        OR (photo_type = 'MAIN' AND review_id IS NULL)
    ),
    -- La photo principale affichée = celle de type MAIN au statut ACCEPTED (RG29).
    INDEX ix_photo_place_type_status (place_id, photo_type, status)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- 6. Favoris (12.1) : association n,n METTRE_EN_FAVORI
-- ---------------------------------------------------------------------

CREATE TABLE favorite (
    user_id                 BIGINT UNSIGNED NOT NULL,
    place_id                BIGINT UNSIGNED NOT NULL,
    added_at                DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    -- La clé primaire composée garantit qu'un lieu n'est qu'une fois en favori (RG30).
    CONSTRAINT pk_favorite PRIMARY KEY (user_id, place_id),
    CONSTRAINT fk_favorite_user  FOREIGN KEY (user_id)  REFERENCES user_account (id) ON DELETE CASCADE,
    CONSTRAINT fk_favorite_place FOREIGN KEY (place_id) REFERENCES place (id)
) ENGINE = InnoDB;
