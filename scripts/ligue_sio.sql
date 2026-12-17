-- =====================================================================
--  Jeu de données « Ligue SIO » — Expected Goals (xG)
--  TP 9 « Bases de l'IA : le modèle xG en SQL » (BTS SIO 1re année)
--  Cible PostgreSQL 16 · schéma dédié : ligue_sio
-- ---------------------------------------------------------------------
--  Saison fictive. Chaque tir a quelques caractéristiques et un résultat
--  (but o/n). Le modèle xG (un « neurone ») est une somme pondérée de
--  ces caractéristiques passée dans une sigmoïde. Les coefficients ont
--  été « appris » : ils sont rangés dans la table coefficient.
-- VERSION : 1
-- =====================================================================

DROP SCHEMA IF EXISTS ligue_sio CASCADE;
CREATE SCHEMA IF NOT EXISTS ligue_sio;
SET search_path TO ligue_sio;

-- ---------------------------------------------------------------------
--  Le modèle appris : les coefficients du xG (le « cerveau » du neurone)
-- ---------------------------------------------------------------------
CREATE TABLE coefficient (
    variable VARCHAR(20) PRIMARY KEY,
    valeur   NUMERIC(6,3) NOT NULL
);

INSERT INTO coefficient (variable, valeur) VALUES
 ('constante',      -1.500),   -- le biais : le point de départ du score
 ('distance',       -0.105),   -- chaque mètre de plus fait baisser le score
 ('angle',           0.028),   -- un angle plus ouvert fait monter le score
 ('tete',           -0.950),   -- un tir de la tête est plus difficile
 ('pied_faible',    -0.450),
 ('contre_attaque',  0.550),
 ('corner',         -0.250),
 ('coup_franc',     -0.350);

-- ---------------------------------------------------------------------
--  Les tirs de la saison
--   distance     : mètres entre le tireur et le but
--   angle        : ouverture du but vue par le tireur (degrés)
--   partie_corps : pied_fort / pied_faible / tete
--   situation    : jeu / contre_attaque / corner / coup_franc
--   but          : TRUE si le tir a fini au fond
-- ---------------------------------------------------------------------
CREATE TABLE tir (
    id_tir       INT PRIMARY KEY,
    distance     NUMERIC(4,1) NOT NULL,
    angle        INT          NOT NULL,
    partie_corps VARCHAR(12)  NOT NULL,
    situation    VARCHAR(14)  NOT NULL,
    but          BOOLEAN      NOT NULL
);

INSERT INTO tir (id_tir, distance, angle, partie_corps, situation, but) VALUES
 ( 1,  5.0, 72, 'pied_fort',   'jeu',            TRUE),
 ( 2,  6.0, 65, 'pied_fort',   'contre_attaque', TRUE),
 ( 3, 11.0, 37, 'pied_fort',   'jeu',            TRUE),   -- une frappe lointaine chanceuse
 ( 4, 16.0, 28, 'pied_faible', 'jeu',            FALSE),
 ( 5,  4.0, 82, 'pied_fort',   'jeu',            TRUE),
 ( 6,  9.0, 45, 'tete',        'corner',         FALSE),
 ( 7, 22.0, 18, 'pied_fort',   'jeu',            FALSE),
 ( 8,  7.0, 60, 'pied_fort',   'jeu',            TRUE),
 ( 9, 13.0, 33, 'pied_faible', 'contre_attaque', FALSE),
 (10, 18.0, 25, 'pied_fort',   'jeu',            FALSE),
 (11,  5.0, 68, 'pied_fort',   'jeu',            TRUE),
 (12, 10.0, 40, 'pied_fort',   'jeu',            FALSE),
 (13,  8.0, 55, 'pied_fort',   'jeu',            FALSE),   -- bon tir, bien arrêté
 (14, 25.0, 20, 'pied_fort',   'coup_franc',     FALSE),
 (15,  6.0, 70, 'pied_faible', 'jeu',            TRUE),
 (16, 12.0, 35, 'pied_fort',   'jeu',            FALSE),
 (17,  4.0, 88, 'pied_fort',   'contre_attaque', TRUE),
 (18, 15.0, 30, 'tete',        'corner',         FALSE),
 (19,  9.0, 50, 'pied_fort',   'jeu',            FALSE),
 (20,  7.0, 58, 'pied_fort',   'jeu',            TRUE),
 (21, 20.0, 22, 'pied_fort',   'jeu',            FALSE),
 (22,  5.0, 75, 'pied_fort',   'jeu',            FALSE),   -- grosse occasion manquée
 (23, 11.0, 38, 'pied_faible', 'jeu',            FALSE),
 (24,  3.0, 90, 'pied_fort',   'jeu',            TRUE),
 (25, 14.0, 32, 'pied_fort',   'contre_attaque', FALSE),
 (26,  8.0, 52, 'tete',        'jeu',            FALSE),
 (27,  6.0, 63, 'pied_fort',   'jeu',            TRUE),
 (28, 17.0, 26, 'pied_fort',   'jeu',            FALSE),
 (29, 10.0, 42, 'pied_fort',   'corner',         FALSE),
 (30,  5.0, 70, 'pied_faible', 'jeu',            FALSE),
 (31, 24.0, 19, 'pied_fort',   'jeu',            FALSE),
 (32,  7.0, 56, 'pied_fort',   'contre_attaque', TRUE),
 (33, 12.0, 34, 'pied_fort',   'jeu',            FALSE),
 (34,  4.0, 80, 'pied_fort',   'jeu',            TRUE),
 (35, 19.0, 24, 'pied_faible', 'jeu',            FALSE),
 (36,  9.0, 48, 'pied_fort',   'jeu',            TRUE);    -- frappe moyenne qui rentre
