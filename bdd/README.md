# Base de données Espaces O+

MySQL 8.4, base nommée `espacesoplus`.

| Ordre | Script | Contenu |
|---|---|---|
| 1 | `db/migration/V1__init.sql` | Les 12 tables |
| 2 | `db/migration/V2__reference_data.sql` | Catégories, sous-catégories, points de confort |
| 3 (facultatif) | `db/demo/demo_data.sql` | Comptes, lieux et avis fictifs |

Les scripts sont lancés à la main, dans cet ordre, une seule fois chacun.

## Avec MySQL Workbench
1. Créer la base :
   `CREATE DATABASE espacesoplus CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;`
2. Double-cliquer sur `espacesoplus` dans la liste des schémas pour la choisir.
3. Ouvrir chaque script (File > Open SQL Script) et l'exécuter en entier (éclair).

Pour repartir de zéro : `DROP DATABASE espacesoplus;` (efface toutes les données), puis tout relancer.

## Avec Docker
1. Dans ce dossier, copier `.env.example` en `.env` et changer les mots de passe.
2. `docker compose up -d` : MySQL exécute V1 puis V2 au premier démarrage.
   Si un MySQL local tourne déjà, l'arrêter avant : les deux utilisent le port 3306.
3. Données de démo : ouvrir Adminer (http://localhost:8081, serveur `db`, identifiants du `.env`),
   puis « Importer » le fichier `db/demo/demo_data.sql`.

Pour repartir de zéro : `docker compose down -v` (efface toutes les données), puis `docker compose up -d`.

## Comptes de démo
Mot de passe commun : `Demo-Espaces2027!` (admin : `admin@example.test`, utilisateur : `tournesol@example.test`).
La base n'en contient que l'empreinte BCrypt. Ces comptes servent uniquement en local, jamais en ligne.

## Vérifier les règles de la base
`db/test/smoke_test.sql` insère des données valides, puis provoque 8 erreurs attendues et annule tout.
À lancer avant les données de démo, avec Docker :

    docker exec -i espaces-o-plus-db mysql --force -uespaces -p espacesoplus < db/test/smoke_test.sql

## Avec Spring Boot
Dans `application.properties`, `spring.jpa.hibernate.ddl-auto=validate` : Hibernate vérifie que
les entités correspondent aux tables, mais ne modifie jamais le schéma.
