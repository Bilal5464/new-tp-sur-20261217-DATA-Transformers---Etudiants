-- =====================================================================
--  Jeu de données CLIENTS / PROJETS / CONSULTANTS (dev.) — PostgreSQL
--  TD « Diagramme de classes, multiplicités et jointures »
--  Rejouable / idempotent. Schéma isolé "projets".
--  Chargement (conteneur du cours) :
--    docker cp projets.sql sql_cours_db:/tmp/projets.sql
--    docker exec sql_cours_db psql -U prof_sio -d sql_cours -f /tmp/projets.sql
--  Interroger : SET search_path TO projets;  (ou préfixer par projets.)
--
--  Anti-jointures (volontaires, pour les exercices) :
--    - client   « Bio & Co »            : aucun projet
--    - projet   « Refonte site vitrine »: aucun consultant affecté
--    - consultant ADEYEMI (Tunde)       : jamais affecté
-- =====================================================================

CREATE SCHEMA IF NOT EXISTS projets;
SET search_path TO projets, public;

DROP TABLE IF EXISTS affectation CASCADE;
DROP TABLE IF EXISTS projet      CASCADE;
DROP TABLE IF EXISTS developpeur CASCADE;
DROP TABLE IF EXISTS client      CASCADE;

-- ---------- CLIENT ---------------------------------------------------
CREATE TABLE client (
    id_client      INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    raison_sociale VARCHAR(60) NOT NULL,
    ville          VARCHAR(40)
);

INSERT INTO client (raison_sociale, ville) VALUES
('Mairie de Niort',            'Niort'),        -- 1
('CHU de Poitiers',            'Poitiers'),     -- 2
('Auto-École Pégase',          'La Rochelle'),  -- 3
('Bio & Co',                   'Niort'),        -- 4  (aucun projet : anti-jointure)
('Région Nouvelle-Aquitaine',  'Bordeaux'),     -- 5
('MAIF Assurances',            'Niort'),        -- 6
('Université de Poitiers',     'Poitiers'),     -- 7
('Clinique du Mail',           'Angoulême'),    -- 8
('Grand Port de La Rochelle',  'La Rochelle'),  -- 9
('Camping Les Flots',          'Royan');        -- 10

-- ---------- DEVELOPPEUR (consultants) --------------------------------
CREATE TABLE developpeur (
    id_developpeur INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom            VARCHAR(40),
    prenom         VARCHAR(40),
    specialite     VARCHAR(30)
);

INSERT INTO developpeur (nom, prenom, specialite) VALUES
('BENALI',    'Yacine',    'back-end'),     -- 1
('DIALLO',    'Aïssatou',  'full-stack'),   -- 2
('NGUYEN',    'Linh',      'front-end'),    -- 3
('EL AMRANI', 'Salma',     'data'),         -- 4
('OKAFOR',    'Chidi',     'back-end'),     -- 5
('TANAKA',    'Haruki',    'devops'),       -- 6
('HADDAD',    'Nour',      'front-end'),    -- 7
('KONE',      'Ibrahim',   'data'),         -- 8
('PATEL',     'Priya',     'full-stack'),   -- 9
('MBAYE',     'Fatou',     'front-end'),    -- 10
('CHERIF',    'Mehdi',     'back-end'),     -- 11
('WANG',      'Wei',       'data'),         -- 12
('TRAORE',    'Aminata',   'back-end'),     -- 13
('KIM',       'Min-jun',   'mobile'),       -- 14
('ZOUAOUI',   'Amine',     'devops'),       -- 15
('ADEYEMI',   'Tunde',     'mobile'),       -- 16 (jamais affecté : anti-jointure)
('MARTIN',    'Léa',       'full-stack'),   -- 17
('LEFEBVRE',  'Hugo',      'back-end');     -- 18

-- ---------- PROJET ---------------------------------------------------
CREATE TABLE projet (
    id_projet    INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom_projet   VARCHAR(60),
    date_debut   DATE,
    budget       NUMERIC(10,2),
    fk_id_client INT,
    FOREIGN KEY (fk_id_client) REFERENCES client (id_client)
);

INSERT INTO projet (nom_projet, date_debut, budget, fk_id_client) VALUES
('Portail citoyen',            '2026-01-15', 48000, 1),   -- 1
('Dossier patient',            '2026-03-01', 72000, 2),   -- 2
('Appli code de la route',     '2026-02-10', 15000, 3),   -- 3
('Open data budget',           '2026-09-01', 30000, 1),   -- 4
('Refonte site vitrine',       '2026-10-05', 12000, 2),   -- 5  (aucun consultant : anti-jointure)
('Plateforme e-démarches',     '2026-04-12', 95000, 5),   -- 6
('Espace assuré mobile',       '2026-05-20', 68000, 6),   -- 7
('Intranet pédagogique',       '2026-06-03', 41000, 7),   -- 8
('Gestion des lits',           '2026-03-18', 57000, 8),   -- 9
('Suivi logistique portuaire', '2026-07-01', 83000, 9),   -- 10
('Réservation en ligne',       '2026-02-24', 22000, 10),  -- 11
('Appli planning équipes',     '2026-08-15', 36000, 6);   -- 12

-- ---------- AFFECTATION (classe-association developpeur <-> projet) ---
CREATE TABLE affectation (
    fk_id_developpeur INT,
    fk_id_projet      INT,
    role              VARCHAR(30),
    nb_jours          INT,
    PRIMARY KEY (fk_id_developpeur, fk_id_projet),             -- clé primaire COMPOSÉE
    FOREIGN KEY (fk_id_developpeur) REFERENCES developpeur (id_developpeur),
    FOREIGN KEY (fk_id_projet)      REFERENCES projet (id_projet)
);

INSERT INTO affectation (fk_id_developpeur, fk_id_projet, role, nb_jours) VALUES
-- Projet 1 : Portail citoyen
( 1,  1, 'chef de projet', 40),
( 2,  1, 'full-stack',     35),
( 3,  1, 'front-end',      25),
-- Projet 2 : Dossier patient
( 4,  2, 'data',           30),
( 5,  2, 'back-end',       45),
( 9,  2, 'full-stack',     50),
-- Projet 3 : Appli code de la route
( 7,  3, 'front-end',      20),
( 3,  3, 'front-end',      15),
-- Projet 4 : Open data budget
( 8,  4, 'data',           28),
( 1,  4, 'back-end',       18),
-- Projet 5 : Refonte site vitrine  -> AUCUNE affectation (anti-jointure)
-- Projet 6 : Plateforme e-démarches
( 2,  6, 'chef de projet', 40),
(11,  6, 'back-end',       30),
( 6,  6, 'devops',         22),
-- Projet 7 : Espace assuré mobile
(14,  7, 'mobile',         38),
(10,  7, 'front-end',      26),
(12,  7, 'data',           20),
-- Projet 8 : Intranet pédagogique
(13,  8, 'back-end',       24),
( 7,  8, 'front-end',      16),
-- Projet 9 : Gestion des lits
( 5,  9, 'back-end',       33),
( 8,  9, 'data',           19),
(15,  9, 'devops',         21),
-- Projet 10 : Suivi logistique portuaire
(12, 10, 'data',           27),
(11, 10, 'back-end',       23),
-- Projet 11 : Réservation en ligne
(10, 11, 'front-end',      17),
(14, 11, 'mobile',         29),
-- Projet 12 : Appli planning équipes
( 9, 12, 'full-stack',     31),
( 6, 12, 'devops',         18),
(13, 12, 'back-end',       20),
-- Consultants supplémentaires (profils FR), répartis sur des projets existants
(17,  8, 'full-stack',     28),
(17,  3, 'full-stack',     15),
(18, 10, 'back-end',       22),
(18,  1, 'back-end',       20);
