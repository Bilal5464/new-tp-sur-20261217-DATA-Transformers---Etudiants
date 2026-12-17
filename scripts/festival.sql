-- =====================================================================
--  Jeu de données FESTIVAL DE MUSIQUE — PostgreSQL (rejouable / idempotent)
--  DST d'entraînement + TP 8 « Festival étendu » — SQL S1 (BTS SIO)
--  Chargement : automatique au "docker compose up -d" (service init),
--  dès que ce fichier est dans le dossier scripts/ à côté de compose.yml.
--  Interroger : SET search_path TO festival;  (ou préfixer par festival.)
--
--  Le numéro ci-dessous est lu par compose.yml : l'AUGMENTER force le
--  rechargement du jeu chez les étudiants (⚠ le schéma festival est alors
--  remis à neuf). Sans cette ligne, un script vaut "version 1".
-- VERSION : 2
--    v1 (30/11/2026) : festival, scene, groupe, passage (DST d'entraînement).
--    v2 (30/11/2026) : sponsor, equipement et leurs tables de liaison (TP 8).
--                      Les 4 tables de la v1 sont inchangées : le corrigé du
--                      DST d'entraînement reste valable.
--
--  Le modèle :
--    Festival 1..1 —— 1..* Scene
--    Scene    0..* —— 0..* Groupe      classe-association  passage
--    Festival 0..* —— 0..* Sponsor     table de liaison    festival_sponsor
--    Scene    0..* —— 0..* Equipement  table de liaison    scene_equipement
--  Une table de liaison ne contient que les deux clés étrangères ; sa clé
--  primaire est le couple.
--
--  Pièges volontaires : la scène « Valley » n'a aucun passage ; le groupe
--  « Daft Punk » n'est jamais programmé ; le sponsor « Vélos Lumen » ne
--  parraine aucun festival ; l'équipement « Laser show » n'est installé
--  nulle part ; la scène « Théâtre antique » n'a aucun équipement.
--  Les sponsors sont fictifs.
-- =====================================================================

CREATE SCHEMA IF NOT EXISTS festival;
SET search_path TO festival, public;

DROP TABLE IF EXISTS festival_sponsor CASCADE;
DROP TABLE IF EXISTS scene_equipement CASCADE;
DROP TABLE IF EXISTS sponsor          CASCADE;
DROP TABLE IF EXISTS equipement       CASCADE;
DROP TABLE IF EXISTS passage  CASCADE;
DROP TABLE IF EXISTS scene    CASCADE;
DROP TABLE IF EXISTS groupe   CASCADE;
DROP TABLE IF EXISTS festival CASCADE;

-- ---------- FESTIVAL -------------------------------------------------
CREATE TABLE festival (
    id_festival  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom_festival VARCHAR(60) NOT NULL,
    ville        VARCHAR(40),
    annee        INT
);

INSERT INTO festival (nom_festival, ville, annee) VALUES
('Les Vieilles Charrues', 'Carhaix', 2026),   -- 1
('Hellfest',              'Clisson', 2026),    -- 2
('Jazz à Vienne',         'Vienne',  2026);    -- 3

-- ---------- SCENE (1 festival -> plusieurs scènes) -------------------
CREATE TABLE scene (
    id_scene     INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom_scene    VARCHAR(40) NOT NULL,
    capacite     INT,
    fk_id_festival INT NOT NULL,
    FOREIGN KEY (fk_id_festival) REFERENCES festival (id_festival)
);

INSERT INTO scene (nom_scene, capacite, fk_id_festival) VALUES
('Scène Glenmor', 70000, 1),   -- 1
('Scène Kerouac', 30000, 1),   -- 2
('Mainstage 1',   60000, 2),   -- 3
('Altar',         20000, 2),   -- 4
('Valley',        15000, 2),   -- 5  (aucun passage : anti-jointure)
('Théâtre antique', 8000, 3);  -- 6

-- ---------- GROUPE ---------------------------------------------------
CREATE TABLE groupe (
    id_groupe   INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom_groupe  VARCHAR(40) NOT NULL,
    pays        VARCHAR(30),
    style       VARCHAR(20)
);

INSERT INTO groupe (nom_groupe, pays, style) VALUES
('Phoenix',         'France',       'Pop'),     -- 1
('Justice',         'France',       'Électro'), -- 2
('Gojira',          'France',       'Metal'),   -- 3
('Mass Hysteria',   'France',       'Metal'),   -- 4
('Iron Maiden',     'Royaume-Uni',  'Metal'),   -- 5
('Metallica',       'USA',          'Metal'),   -- 6
('Gregory Porter',  'USA',          'Jazz'),    -- 7
('Ibrahim Maalouf', 'France',       'Jazz'),    -- 8
('Stromae',         'Belgique',     'Pop'),     -- 9
('Daft Punk',       'France',       'Électro'); -- 10 (jamais programmé : anti-jointure)

-- ---------- PASSAGE (classe-association groupe <-> scène) ------------
CREATE TABLE passage (
    fk_id_groupe INT,
    fk_id_scene  INT,
    jour         DATE,
    heure        TIME,
    cachet       NUMERIC(8,2),
    PRIMARY KEY (fk_id_groupe, fk_id_scene),              -- clé primaire COMPOSÉE
    FOREIGN KEY (fk_id_groupe) REFERENCES groupe (id_groupe),
    FOREIGN KEY (fk_id_scene)  REFERENCES scene (id_scene)
);

INSERT INTO passage (fk_id_groupe, fk_id_scene, jour, heure, cachet) VALUES
( 1, 1, '2026-07-16', '21:00', 120000),   -- Phoenix        @ Glenmor
( 9, 1, '2026-07-17', '22:00', 200000),   -- Stromae        @ Glenmor
( 2, 2, '2026-07-16', '23:00',  90000),   -- Justice        @ Kerouac
( 8, 2, '2026-07-18', '20:00',  60000),   -- Ibrahim Maalouf @ Kerouac
( 5, 3, '2026-06-19', '22:00', 350000),   -- Iron Maiden    @ Mainstage 1
( 6, 3, '2026-06-20', '22:30', 400000),   -- Metallica      @ Mainstage 1
( 3, 3, '2026-06-21', '19:00', 150000),   -- Gojira         @ Mainstage 1
( 4, 4, '2026-06-19', '18:00',  40000),   -- Mass Hysteria  @ Altar
( 3, 4, '2026-06-20', '20:00', 150000),   -- Gojira         @ Altar (2e scène)
( 7, 6, '2026-06-28', '21:00', 110000),   -- Gregory Porter @ Théâtre antique
( 8, 6, '2026-06-29', '21:00',  80000);   -- Ibrahim Maalouf @ Théâtre antique (2e festival)

-- =====================================================================
--  v2 — COMPLÉMENT DU TP 8 : sponsors et équipements
-- =====================================================================

-- ---------- SPONSOR --------------------------------------------------
CREATE TABLE sponsor (
    id_sponsor  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom_sponsor VARCHAR(40) NOT NULL,
    secteur     VARCHAR(20)
);

INSERT INTO sponsor (nom_sponsor, secteur) VALUES
('Brasserie du Ponant', 'Boissons'),      -- 1
('Banque Armor',        'Banque'),        -- 2
('Radio Tempo',         'Média'),         -- 3
('Sono Ouest',          'Audiovisuel'),   -- 4
('Mutuelle Horizon',    'Assurance'),     -- 5
('Vélos Lumen',         'Mobilité'),      -- 6  (aucun festival : anti-jointure)
('Télé Rhône',          'Média');         -- 7

-- ---------- FESTIVAL_SPONSOR (liaison festival <-> sponsor) ----------
CREATE TABLE festival_sponsor (
    fk_id_festival INT,
    fk_id_sponsor  INT,
    PRIMARY KEY (fk_id_festival, fk_id_sponsor),
    FOREIGN KEY (fk_id_festival) REFERENCES festival (id_festival),
    FOREIGN KEY (fk_id_sponsor)  REFERENCES sponsor (id_sponsor)
);

INSERT INTO festival_sponsor (fk_id_festival, fk_id_sponsor) VALUES
(1, 1), (1, 2), (1, 3), (1, 5),   -- Les Vieilles Charrues : 4 sponsors
(2, 1), (2, 3), (2, 4),           -- Hellfest              : 3 sponsors
(3, 2), (3, 3), (3, 7);           -- Jazz à Vienne         : 3 sponsors

-- ---------- EQUIPEMENT -----------------------------------------------
CREATE TABLE equipement (
    id_equipement  INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom_equipement VARCHAR(40) NOT NULL,
    cout_location  NUMERIC(8,2)          -- coût de location par scène équipée
);

INSERT INTO equipement (nom_equipement, cout_location) VALUES
('Écran géant',         12000),   -- 1
('Pyrotechnie',         18000),   -- 2
('Régie son numérique',  9000),   -- 3
('Plateforme PMR',       2500),   -- 4
('Brumisateurs',         1500),   -- 5
('Laser show',          15000);   -- 6  (installé nulle part : anti-jointure)

-- ---------- SCENE_EQUIPEMENT (liaison scène <-> équipement) ----------
CREATE TABLE scene_equipement (
    fk_id_scene      INT,
    fk_id_equipement INT,
    PRIMARY KEY (fk_id_scene, fk_id_equipement),
    FOREIGN KEY (fk_id_scene)      REFERENCES scene (id_scene),
    FOREIGN KEY (fk_id_equipement) REFERENCES equipement (id_equipement)
);

INSERT INTO scene_equipement (fk_id_scene, fk_id_equipement) VALUES
(1, 1), (1, 2), (1, 3), (1, 4), (1, 5),   -- Scène Glenmor
(2, 1), (2, 3), (2, 4),                   -- Scène Kerouac
(3, 1), (3, 2), (3, 3), (3, 4),           -- Mainstage 1
(4, 3),                                   -- Altar
(5, 3);                                   -- Valley
-- Théâtre antique (6) : aucun équipement renseigné
