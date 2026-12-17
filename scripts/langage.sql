-- =====================================================================
--  Jeu de données « Langage » — un mini-ChatGPT en SQL
--  TP 10 « Transformers : un mini-ChatGPT en SQL » (BTS SIO 1re année)
--  Cible PostgreSQL 16 · schéma dédié : langage
-- ---------------------------------------------------------------------
--  Trois petites tables pour reconstituer, en SQL, les trois idées d'un
--  « transformer » façon ChatGPT :
--   1. corpus        : un texte (foot) découpé en mots numérotés.
--                      -> prédire le mot suivant en comptant les paires.
--   2. attention_mot : une phrase dont chaque mot porte deux « clés ».
--                      -> l'attention = une pondération des mots (softmax).
--   3. embedding     : des mots placés sur une carte (x, y).
--                      -> mots proches = sens proches (distance).
-- VERSION : 1
-- =====================================================================

DROP SCHEMA IF EXISTS langage CASCADE;
CREATE SCHEMA IF NOT EXISTS langage;
SET search_path TO langage;

-- ---------------------------------------------------------------------
--  1) Le corpus : un petit texte « foot », un mot par ligne, numéroté.
--     Le mot suivant se prédit en comptant les paires (mot, mot suivant).
-- ---------------------------------------------------------------------
CREATE TABLE corpus (
    position INT PRIMARY KEY,
    mot      VARCHAR(20) NOT NULL
);

INSERT INTO corpus (position, mot) VALUES
 ( 1,'le'),( 2,'ballon'),( 3,'file'),( 4,'dans'),( 5,'le'),( 6,'filet'),
 ( 7,'le'),( 8,'ballon'),( 9,'frappe'),(10,'le'),(11,'poteau'),
 (12,'le'),(13,'gardien'),(14,'capte'),(15,'le'),(16,'tir'),
 (17,'le'),(18,'ballon'),(19,'passe'),(20,'sous'),(21,'le'),(22,'gardien'),
 (23,'le'),(24,'tir'),(25,'file'),(26,'dans'),(27,'le'),(28,'petit'),(29,'filet'),
 (30,'le'),(31,'ballon'),(32,'termine'),(33,'dans'),(34,'la'),(35,'tribune'),
 (36,'le'),(37,'gardien'),(38,'repousse'),(39,'le'),(40,'tir'),
 (41,'le'),(42,'ballon'),(43,'frole'),(44,'le'),(45,'poteau'),
 (46,'le'),(47,'ballon'),(48,'file'),(49,'dans'),(50,'le'),(51,'filet');

-- ---------------------------------------------------------------------
--  2) L'attention : la phrase « Le gardien a arrete le tir » (le mot qui
--     cherche, « il », n'est pas stocké : c'est la REQUETE).
--     Chaque mot porte deux clés :
--       k_personne : « ce mot parle-t-il de QUI ? »
--       k_frappe   : « ce mot parle-t-il du TIR / de l'action ? »
--     Le mot « il » pose une question (q_personne, q_frappe) ; on calcule
--     un score par mot, puis une pondération softmax.
-- ---------------------------------------------------------------------
CREATE TABLE attention_mot (
    position   INT PRIMARY KEY,
    mot        VARCHAR(10)  NOT NULL,
    k_personne NUMERIC(3,1) NOT NULL,
    k_frappe   NUMERIC(3,1) NOT NULL
);

INSERT INTO attention_mot (position, mot, k_personne, k_frappe) VALUES
 (1,'Le',      0.0, 0.0),
 (2,'gardien', 2.5, 0.0),
 (3,'a',       0.0, 0.0),
 (4,'arrete',  0.3, 0.6),
 (5,'le',      0.0, 0.0),
 (6,'tir',     0.0, 2.5);

-- ---------------------------------------------------------------------
--  3) Les embeddings : des mots placés sur une carte en 2 dimensions.
--     Deux mots proches sur la carte ont un sens proche.
--     On mesure la proximité avec la distance (fonctions SQRT / POWER).
-- ---------------------------------------------------------------------
CREATE TABLE embedding (
    mot VARCHAR(20) PRIMARY KEY,
    x   NUMERIC(4,1) NOT NULL,
    y   NUMERIC(4,1) NOT NULL
);

INSERT INTO embedding (mot, x, y) VALUES
 -- grappe football
 ('attaquant',  1.0, 8.0),
 ('defenseur',  1.5, 7.2),
 ('gardien',    2.2, 8.5),
 ('ballon',     2.0, 6.5),
 ('but',        0.5, 7.0),
 ('arbitre',    3.0, 6.8),
 -- grappe nourriture
 ('pizza',      8.5, 1.5),
 ('kebab',      9.0, 2.0),
 ('pates',      8.0, 1.0),
 ('guacamole',  9.2, 1.2),
 -- grappe informatique
 ('serveur',    7.5, 8.5),
 ('routeur',    8.0, 9.0),
 ('php',        7.0, 8.0),
 ('base',       6.8, 9.2),
 ('sql',        7.2, 8.8),
 -- grappe justice
 ('juge',       2.5, 2.0),
 ('avocat',     3.0, 1.5),
 ('tribunal',   2.0, 1.2),
 ('loi',        3.2, 2.2);
