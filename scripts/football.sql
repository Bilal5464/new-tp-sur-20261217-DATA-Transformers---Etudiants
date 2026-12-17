-- =====================================================================
--  Jeu de données FOOTBALL — PostgreSQL (rejouable / idempotent)
--  Cours SQL S1 — BTS SIO 1re année
--  Porté depuis "Script TP Football - V3Act.sql" (MySQL).
--  Chargement :
--    docker cp football.sql sql_cours_db:/tmp/football.sql
--    docker exec sql_cours_db psql -U prof_sio -d sql_cours -f /tmp/football.sql
--
--  Version 2 — données réelles, à jour au 5 octobre 2026 :
--    * 21 clubs (ajout AS Monaco et Paris FC), stades et capacités 2026-27
--    * entraîneurs en poste au 05/10/2026 (aucun "—" restant)
--    * effectifs après le mercato d'été 2026 (6 à 9 joueurs par club)
--    * joueurs dont le club n'est pas dans la base (ou sans club) :
--      fk_id_equipe = NULL (exercices de jointure externe)
--    * salaire = salaire ANNUEL BRUT ESTIMÉ en k€ (presse, Capology,
--      L'Équipe…) ; ce sont des ordres de grandeur. NULL = non communiqué
--    * matchs réels entre clubs de la base : janvier–mai 2026 et
--      août–5 octobre 2026, toutes compétitions (nouvelle colonne
--      "competition"). Scores à la fin du temps réglementaire ou de la
--      prolongation ; les tirs au but sont indiqués en commentaire.
--      Matchs sur terrain neutre : l'équipe "locale" est celle désignée
--      par l'organisateur.
-- =====================================================================

-- Jeu isolé dans le schéma "football". Pour l'interroger : SET search_path TO football;
CREATE SCHEMA IF NOT EXISTS football;
SET search_path TO football, public;

DROP TABLE IF EXISTS matches    CASCADE;
DROP TABLE IF EXISTS entraineur CASCADE;
DROP TABLE IF EXISTS joueurs    CASCADE;
DROP TABLE IF EXISTS equipes    CASCADE;
DROP TABLE IF EXISTS pays       CASCADE;
DROP TABLE IF EXISTS continent  CASCADE;

-- ---------- CONTINENT ------------------------------------------------
CREATE TABLE continent (
    id_continent  INT NOT NULL PRIMARY KEY,
    nom_continent VARCHAR(30)
);

INSERT INTO continent (id_continent, nom_continent) VALUES
(1, 'Europe'), (2, 'Amérique du Sud'), (3, 'Afrique'), (4, 'Amérique du Nord'), (5, 'Asie'),
(6, 'Océanie');                       -- volontairement sans pays

-- ---------- PAYS -----------------------------------------------------
CREATE TABLE pays (
    id_pays         INT NOT NULL PRIMARY KEY,
    nom_pays        VARCHAR(30),
    fk_id_continent INT,
    FOREIGN KEY (fk_id_continent) REFERENCES continent (id_continent)
);

INSERT INTO pays (id_pays, nom_pays, fk_id_continent) VALUES
(1, 'Italie', 1), (2, 'Brésil', 2), (3, 'Argentine', 2), (4, 'France', 1),
(5, 'Espagne', 1), (6, 'Portugal', 1), (7, 'Allemagne', 1), (8, 'Belgique', 1),
(9, 'Croatie', 1), (10, 'Pays-Bas', 1), (11, 'Pologne', 1), (12, 'Canada', 4),
(13, 'Egypte', 3), (14, 'Angleterre', 1), (15, 'Norvège', 1), (16, 'Slovénie', 1),
(17, 'Turquie', 1), (18, 'Autriche', 1), (19, 'Arabie Saoudite', 5), (20, 'Qatar', 5),
(21, 'Nigeria', 3), (22, 'Géorgie', 1), (23, 'Écosse', 1),
(24, 'Monaco', 1), (25, 'Russie', 1), (26, 'Maroc', 3), (27, 'Danemark', 1),
(28, 'Centrafrique', 3), (29, 'États-Unis', 4), (30, 'Algérie', 3), (31, 'Finlande', 1),
(32, 'Suisse', 1), (33, 'Sénégal', 3), (34, 'Mali', 3), (35, 'Hongrie', 1),
(36, 'Suède', 1), (37, 'Colombie', 2), (38, 'Japon', 5), (39, 'Slovaquie', 1),
(40, 'Uruguay', 2), (41, 'Équateur', 2), (42, 'RD Congo', 3), (43, 'Cameroun', 3),
(44, 'Serbie', 1), (45, 'Monténégro', 1), (46, 'Côte d''Ivoire', 3), (47, 'Kenya', 3),
(48, 'Roumanie', 1);

-- ---------- EQUIPES --------------------------------------------------
CREATE TABLE equipes (
    id_equipe      INT NOT NULL PRIMARY KEY,
    fk_id_pays     INT,
    nom_equipe     VARCHAR(60),
    nom_stade      VARCHAR(60),
    capacite_stade INT,
    FOREIGN KEY (fk_id_pays) REFERENCES pays (id_pays)
);

INSERT INTO equipes (id_equipe, nom_equipe, fk_id_pays, nom_stade, capacite_stade) VALUES
(1, 'Paris Saint Germain', 4, 'Parc des Princes', 47929),
(2, 'FC Barcelone', 5, 'Spotify Camp Nou', 62652),          -- jauge autorisée pendant les travaux
(3, 'Real Madrid', 5, 'Santiago Bernabéu', 78297),
(4, 'Atlético Madrid', 5, 'Riyadh Air Metropolitano', 70692),
(5, 'Liverpool', 14, 'Anfield', 61276),
(6, 'Bayern Munich', 7, 'Allianz Arena', 75024),
(7, 'Manchester City', 14, 'Etihad Stadium', 61038),
(8, 'Olympique de Marseille', 4, 'CEPAC Vélodrome', 67394),
(9, 'Atalanta', 1, 'New Balance Arena', 23439),
(10, 'Chelsea', 14, 'Stamford Bridge', 40044),
(11, 'Napoli', 1, 'Stadio Diego Armando Maradona', 54732),
(12, 'Newcastle United', 14, 'St James'' Park', 52350),
(13, 'Eintracht Frankfurt', 7, 'Deutsche Bank Park', 59500),
(14, 'Galatasaray', 17, 'RAMS Park', 53978),
(15, 'Al-Ittihad', 19, 'King Abdullah Sports City', 62241),
(16, 'Al Hilal', 19, 'Kingdom Arena', 26000),
(17, 'Al-Arabi SC', 20, 'Al Thumama Stadium', 44400),
(18, 'AS Roma', 1, 'Stadio Olimpico', 70634),
(19, 'Manchester United', 14, 'Old Trafford', 74158),
(20, 'AS Monaco', 24, 'Stade Louis-II', 16360),
(21, 'Paris FC', 4, 'Stade Jean-Bouin', 20000);

-- ---------- JOUEURS (id auto) ---------------------------------------
CREATE TABLE joueurs (
    id_joueur      INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    fk_id_pays     INT,
    fk_id_equipe   INT,
    nom_joueur     VARCHAR(40),
    prenom_joueur  VARCHAR(40),
    date_naissance DATE,
    salaire        INT,             -- k€ brut annuel estimé, NULL = inconnu
    FOREIGN KEY (fk_id_pays)   REFERENCES pays (id_pays),
    FOREIGN KEY (fk_id_equipe) REFERENCES equipes (id_equipe)
);

INSERT INTO joueurs (nom_joueur, prenom_joueur, date_naissance, salaire, fk_id_equipe, fk_id_pays) VALUES
-- Paris Saint-Germain
('SAFONOV', 'Matvey', '1999-02-25', NULL, 1, 25),
('HAKIMI', 'Achraf', '1998-11-04', 13200, 1, 26),
('MARQUINHOS', '', '1994-05-14', 13440, 1, 2),
('MENDES', 'Nuno', '2002-06-19', 9600, 1, 6),
('VITINHA', '', '2000-02-13', 10800, 1, 6),
('NEVES', 'João', '2004-09-27', 10800, 1, 6),
('DEMBELE', 'Ousmane', '1997-05-15', 18000, 1, 4),
('KVARATSKHELIA', 'Khvicha', '2001-02-12', 10800, 1, 22),
('TORRES', 'Ferran', '2000-02-29', NULL, 1, 5),
-- FC Barcelone
('GARCIA', 'Joan', '2001-05-04', 6240, 2, 5),
('KOUNDE', 'Jules', '1998-11-12', 19550, 2, 4),
('CUBARSI', 'Pau', '2007-01-22', 3952, 2, 5),
('DE JONG', 'Frenkie', '1997-05-12', NULL, 2, 10),
('PEDRI', '', '2002-11-25', 16000, 2, 5),
('GAVI', '', '2004-08-05', NULL, 2, 5),
('RODRI', '', '1996-06-22', 31250, 2, 5),
('YAMAL', 'Lamine', '2007-07-13', 31250, 2, 5),
('RAPHINHA', '', '1996-12-14', 20840, 2, 2),
-- Real Madrid
('COURTOIS', 'Thibaut', '1992-05-11', 15000, 3, 8),
('RUDIGER', 'Antonio', '1993-03-03', NULL, 3, 7),
('HUIJSEN', 'Dean', '2005-04-14', 9380, 3, 5),
('VALVERDE', 'Federico', '1998-07-22', 16670, 3, 40),
('BELLINGHAM', 'Jude', '2003-06-29', 20830, 3, 14),
('SILVA', 'Bernardo', '1994-08-10', NULL, 3, 6),
('GULER', 'Arda', '2005-02-25', 5210, 3, 17),
('MBAPPE', 'Kylian', '1998-12-20', 31250, 3, 4),
('VINICIUS JUNIOR', '', '2000-07-12', 31250, 3, 2),
-- Atlético Madrid
('OBLAK', 'Jan', '1993-01-07', 20800, 4, 16),
('HANCKO', 'David', '1997-12-13', 6656, 4, 39),
('GRIMALDO', 'Alejandro', '1995-09-20', 8320, 4, 5),
('KOKE', '', '1992-01-08', 6656, 4, 5),
('BAENA', 'Álex', '2001-07-20', 8320, 4, 5),
('LOOKMAN', 'Ademola', '1997-10-20', 12480, 4, 21),
('ALVAREZ', 'Julián', '2000-01-31', 12480, 4, 3),
-- Liverpool
('ALISSON', '', '1992-10-02', 9126, 5, 2),
('VAN DIJK', 'Virgil', '1991-07-08', 21294, 5, 10),
('SZOBOSZLAI', 'Dominik', '2000-10-25', 15210, 5, 35),
('MAC ALLISTER', 'Alexis', '1998-12-24', 9126, 5, 3),
('WIRTZ', 'Florian', '2003-05-03', 12168, 5, 7),
('ISAK', 'Alexander', '1999-09-21', 17035, 5, 36),
('BARCOLA', 'Bradley', '2002-09-02', 7285, 5, 4),
-- Bayern Munich
('NEUER', 'Manuel', '1986-03-27', 19920, 6, 7),
('UPAMECANO', 'Dayot', '1998-10-27', 21600, 6, 4),
('KIMMICH', 'Joshua', '1995-02-08', 20000, 6, 7),
('MUSIALA', 'Jamal', '2003-02-26', 25200, 6, 7),
('OLISE', 'Michael', '2001-12-12', 12000, 6, 4),
('DIAZ', 'Luis', '1997-01-13', 14000, 6, 37),
('KANE', 'Harry', '1993-07-28', 25200, 6, 14),
-- Manchester City
('DONNARUMMA', 'Gianluigi', '1999-02-25', 15210, 7, 1),
('DIAS', 'Rúben', '1997-05-14', 15210, 7, 6),
('GVARDIOL', 'Joško', '2002-01-23', 15210, 7, 9),
('ANDERSON', 'Elliot', '2002-11-06', 15210, 7, 14),
('FODEN', 'Phil', '2000-05-28', 17035, 7, 14),
('CHERKI', 'Rayan', '2003-08-17', 10951, 7, 4),
('HAALAND', 'Erling', '2000-07-21', 31941, 7, 15),
-- Olympique de Marseille
('DE LANGE', 'Jeffrey', '1998-04-01', NULL, 8, 10),
('AGUERD', 'Nayef', '1996-03-30', 4800, 8, 26),
('EMERSON', '', '1994-08-03', NULL, 8, 1),
('HOJBJERG', 'Pierre-Emile', '1995-08-05', 6000, 8, 27),
('KONDOGBIA', 'Geoffrey', '1993-02-15', 5400, 8, 28),
('WEAH', 'Timothy', '2000-02-22', NULL, 8, 29),
('PAIXAO', 'Igor', '2000-06-28', 4200, 8, 2),
('GOUIRI', 'Amine', '2000-02-16', NULL, 8, 30),
-- Atalanta
('CARNESECCHI', 'Marco', '2000-07-01', 1500, 9, 1),
('SCALVINI', 'Giorgio', '2003-12-11', 2800, 9, 1),
('EDERSON', '', '1999-07-07', 3700, 9, 2),
('DE KETELAERE', 'Charles', '2001-03-10', 4600, 9, 8),
('SCAMACCA', 'Gianluca', '1999-01-01', 5900, 9, 1),
('KRSTOVIC', 'Nikola', '2000-04-05', 3100, 9, 45),
-- Chelsea
('MARTINEZ', 'Emiliano', '1992-09-02', NULL, 10, 3),
('JAMES', 'Reece', '1999-12-08', 12168, 10, 14),
('COLWILL', 'Levi', '2003-02-26', 6084, 10, 14),
('CAICEDO', 'Moisés', '2001-11-02', 10951, 10, 41),
('PALMER', 'Cole', '2002-05-06', 7909, 10, 14),
('ROGERS', 'Morgan', '2002-07-26', 9126, 10, 14),
('JOAO PEDRO', '', '2001-09-26', 7605, 10, 2),
-- Napoli
('MERET', 'Alex', '1997-03-22', 4600, 11, 1),
('DI LORENZO', 'Giovanni', '1993-08-04', 5500, 11, 1),
('BUONGIORNO', 'Alessandro', '1999-06-06', 4600, 11, 1),
('MCTOMINAY', 'Scott', '1996-12-08', 5500, 11, 23),
('DE BRUYNE', 'Kevin', '1991-06-28', 11100, 11, 8),
('HOJLUND', 'Rasmus', '2003-02-04', 9200, 11, 27),
-- Newcastle United
('POPE', 'Nick', '1992-04-19', NULL, 12, 14),
('BOTMAN', 'Sven', '2000-01-12', 8518, 12, 10),
('LIVRAMENTO', 'Tino', '2002-11-12', 3042, 12, 14),
('JOELINTON', '', '1996-08-14', 9126, 12, 2),
('GONZALEZ', 'Nico', '2002-01-03', 6084, 12, 5),
('ELANGA', 'Anthony', '2002-04-27', 4867, 12, 36),
('WISSA', 'Yoane', '1996-09-03', 8518, 12, 42),
-- Eintracht Frankfurt
('ATUBOLU', 'Noah', '2002-05-25', NULL, 13, 7),
('KOCH', 'Robin', '1996-07-17', 4928, 13, 7),
('GOTZE', 'Mario', '1992-06-03', 3468, 13, 7),
('DOAN', 'Ritsu', '1998-06-16', 4441, 13, 38),
('UZUN', 'Can', '2005-11-11', 1643, 13, 17),
('BURKARDT', 'Jonathan', '1999-07-11', 4015, 13, 7),
('EBNOUTALIB', 'Younes', '2003-09-13', NULL, 13, 7),
-- Galatasaray
('CAKIR', 'Uğurcan', '1996-04-05', 2500, 14, 17),
('SANCHEZ', 'Davinson', '1996-06-12', 5600, 14, 37),
('GUNDOGAN', 'Ilkay', '1990-10-24', 5600, 14, 7),
('SANE', 'Leroy', '1996-01-11', 11200, 14, 7),
('LEAO', 'Rafael', '1999-06-10', 12500, 14, 6),
('OSIMHEN', 'Victor', '1998-12-29', 15000, 14, 21),
-- Al-Ittihad
('RAJKOVIC', 'Predrag', '1995-10-31', 6000, 15, 44),
('PEREIRA', 'Danilo', '1991-09-09', 5000, 15, 6),
('SIMIC', 'Jan-Carlo', '2005-05-02', 5500, 15, 44),
('AOUAR', 'Houssem', '1998-06-30', 6000, 15, 30),
('BERGWIJN', 'Steven', '1997-10-08', 9000, 15, 10),
('EN-NESYRI', 'Youssef', '1997-06-01', 15000, 15, 26),
-- Al Hilal
('BOUNOU', 'Yassine', '1991-04-05', 10000, 16, 26),
('HERNANDEZ', 'Théo', '1997-10-06', 20500, 16, 4),
('NEVES', 'Rúben', '1997-03-13', NULL, 16, 6),
('MILINKOVIC-SAVIC', 'Sergej', '1995-02-27', 25000, 16, 44),
('MARTINELLI', 'Gabriel', '2001-06-18', 20000, 16, 2),
('WATKINS', 'Ollie', '1995-12-30', 15000, 16, 14),
-- Al-Arabi SC (salaires non publiés) — attention : ce RODRI n'est pas celui du Barça
('OLUNGA', 'Michael', '1994-03-26', NULL, 17, 47),
('VERETOUT', 'Jordan', '1993-03-01', NULL, 17, 4),
('SARABIA', 'Pablo', '1992-05-11', NULL, 17, 5),
('RODRI', '', '2000-05-16', NULL, 17, 5),
-- AS Roma
('SVILAR', 'Mile', '1999-08-27', 4360, 18, 44),
('NDICKA', 'Evan', '1999-08-20', 5130, 18, 46),
('MANCINI', 'Gianluca', '1996-04-17', 6300, 18, 1),
('KONE', 'Manu', '2001-05-17', 5190, 18, 4),
('DYBALA', 'Paulo', '1993-11-15', 4630, 18, 3),
('MALEN', 'Donyell', '1999-01-19', 7410, 18, 10),
-- Manchester United
('LAMMENS', 'Senne', '2002-07-07', 3650, 19, 8),
('DE LIGT', 'Matthijs', '1999-08-12', 11864, 19, 10),
('FERNANDES', 'Bruno', '1994-09-08', 18252, 19, 6),
('MAINOO', 'Kobbie', '2005-04-19', 9126, 19, 14),
('BALEBA', 'Carlos', '2004-01-03', NULL, 19, 43),
('MBEUMO', 'Bryan', '1999-08-07', 9126, 19, 43),
('CUNHA', 'Matheus', '1999-05-27', 10951, 19, 2),
-- AS Monaco
('HRADECKY', 'Lukas', '1989-11-24', NULL, 20, 31),
('VANDERSON', '', '2001-06-21', NULL, 20, 2),
('DIER', 'Eric', '1994-01-15', 3960, 20, 14),
('ZAKARIA', 'Denis', '1996-11-20', 3960, 20, 32),
('CAMARA', 'Lamine', '2004-01-01', NULL, 20, 33),
('GOLOVIN', 'Aleksandr', '1996-05-30', NULL, 20, 25),
('BALOGUN', 'Folarin', '2001-07-03', NULL, 20, 29),
('BRUNNER', 'Paris', '2006-02-15', NULL, 20, 7),
-- Paris FC (salaires non publiés)
('TRAPP', 'Kevin', '1990-07-08', NULL, 21, 7),
('OTAVIO', '', '2002-04-21', NULL, 21, 2),
('COPPOLA', 'Diego', '2003-12-28', NULL, 21, 1),
('LEES-MELOU', 'Pierre', '1993-05-25', NULL, 21, 4),
('KEBBAL', 'Ilan', '1998-07-10', NULL, 21, 30),
('SIMON', 'Moses', '1995-07-12', NULL, 21, 21),
('IKONE', 'Jonathan', '1998-05-02', NULL, 21, 4),
('SINAYOKO', 'Lassine', '1999-12-08', NULL, 21, 34),
-- Anciens du jeu de données, aujourd'hui dans un club hors base ou sans club
('LEWANDOWSKI', 'Robert', '1988-08-21', NULL, NULL, 11),   -- Chicago Fire
('MODRIC', 'Luka', '1985-09-09', NULL, NULL, 9),           -- AC Milan
('GRIEZMANN', 'Antoine', '1991-03-21', NULL, NULL, 4),     -- Orlando City
('SALAH', 'Mohamed', '1992-06-15', NULL, NULL, 13),        -- Trabzonspor
('KANTE', 'N''Golo', '1991-03-29', NULL, NULL, 4),         -- Fenerbahçe
('LUKAKU', 'Romelu', '1993-05-13', NULL, NULL, 8),         -- Fenerbahçe
('MARTINEZ', 'Lautaro', '1997-08-22', NULL, NULL, 3),      -- Inter Milan
('ROBERTSON', 'Andy', '1994-03-11', NULL, NULL, 23),       -- Tottenham
('REUS', 'Marco', '1989-05-31', NULL, NULL, 7),            -- LA Galaxy
('BENZEMA', 'Karim', '1987-12-19', NULL, NULL, 4);         -- libre depuis fin août 2026

-- ---------- ENTRAINEUR (id auto) ------------------------------------
CREATE TABLE entraineur (
    id_entraineur     INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    fk_id_pays        INT,
    fk_id_equipe      INT,
    nom_entraineur    VARCHAR(40),
    prenom_entraineur VARCHAR(40),
    FOREIGN KEY (fk_id_pays)   REFERENCES pays (id_pays),
    FOREIGN KEY (fk_id_equipe) REFERENCES equipes (id_equipe)
);

-- En poste au 5 octobre 2026
INSERT INTO entraineur (fk_id_pays, fk_id_equipe, nom_entraineur, prenom_entraineur) VALUES
(5, 1, 'Enrique', 'Luis'),
(7, 2, 'Flick', 'Hansi'),
(6, 3, 'Mourinho', 'José'),            -- après Xabi Alonso puis Álvaro Arbeloa
(3, 4, 'Simeone', 'Diego'),
(5, 5, 'Iraola', 'Andoni'),            -- successeur d'Arne Slot (juin 2026)
(8, 6, 'Kompany', 'Vincent'),
(1, 7, 'Maresca', 'Enzo'),             -- successeur de Pep Guardiola
(4, 8, 'Génésio', 'Bruno'),
(1, 9, 'Sarri', 'Maurizio'),
(5, 10, 'Alonso', 'Xabi'),
(1, 11, 'Allegri', 'Massimiliano'),
(7, 12, 'Jaissle', 'Matthias'),        -- successeur d'Eddie Howe (août 2026)
(18, 13, 'Hütter', 'Adi'),
(17, 14, 'Buruk', 'Okan'),
(7, 15, 'Wissing', 'Jens'),
(1, 16, 'Inzaghi', 'Simone'),
(48, 17, 'Contra', 'Cosmin'),
(1, 18, 'Gasperini', 'Gian Piero'),
(14, 19, 'Carrick', 'Michael'),
(2, 20, 'Filipe Luís', ''),
(14, 21, 'Rosenior', 'Liam');          -- passé par Chelsea de janvier à avril 2026

-- ---------- MATCHES (id auto) ---------------------------------------
CREATE TABLE matches (
    id_match             INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    fk_id_equipe_local   INT,
    fk_id_equipe_visite  INT,
    date_match           DATE,
    score_equipe_local   INT,
    score_equipe_visite  INT,
    competition          VARCHAR(60),
    FOREIGN KEY (fk_id_equipe_local)  REFERENCES equipes (id_equipe),
    FOREIGN KEY (fk_id_equipe_visite) REFERENCES equipes (id_equipe)
);

-- Saison 2025-26 : janvier à mai 2026
-- (finale de Ligue des champions PSG–Arsenal du 30/05 non reprise : Arsenal hors base)
INSERT INTO matches (fk_id_equipe_local, fk_id_equipe_visite, date_match, score_equipe_local, score_equipe_visite, competition) VALUES
(7, 10, '2026-01-04', 1, 1, 'Premier League'),
(1, 21, '2026-01-04', 2, 1, 'Ligue 1'),
(1, 8, '2026-01-08', 2, 2, 'Trophée des champions'),         -- PSG vainqueur aux t.a.b. (4-1), à Koweït
(4, 3, '2026-01-08', 1, 2, 'Supercoupe d''Espagne'),          -- demi-finale, à Djeddah
(2, 3, '2026-01-11', 3, 2, 'Supercoupe d''Espagne'),          -- finale, à Djeddah
(1, 21, '2026-01-12', 0, 1, 'Coupe de France'),
(12, 7, '2026-01-13', 0, 2, 'Coupe de la Ligue anglaise'),
(19, 7, '2026-01-17', 2, 0, 'Premier League'),
(3, 20, '2026-01-20', 6, 1, 'Ligue des champions'),
(14, 4, '2026-01-21', 1, 1, 'Ligue des champions'),
(8, 5, '2026-01-21', 0, 3, 'Ligue des champions'),
(7, 14, '2026-01-28', 2, 0, 'Ligue des champions'),
(1, 12, '2026-01-28', 1, 1, 'Ligue des champions'),
(11, 10, '2026-01-28', 2, 3, 'Ligue des champions'),
(5, 12, '2026-01-31', 4, 1, 'Premier League'),
(21, 8, '2026-01-31', 2, 2, 'Ligue 1'),
(7, 12, '2026-02-04', 3, 1, 'Coupe de la Ligue anglaise'),
(5, 7, '2026-02-08', 1, 2, 'Premier League'),
(1, 8, '2026-02-08', 5, 0, 'Ligue 1'),
(4, 2, '2026-02-12', 4, 0, 'Coupe du Roi'),
(11, 18, '2026-02-15', 2, 2, 'Serie A'),
(20, 1, '2026-02-17', 2, 3, 'Ligue des champions'),
(7, 12, '2026-02-21', 2, 1, 'Premier League'),
(6, 13, '2026-02-21', 3, 2, 'Bundesliga'),
(9, 11, '2026-02-22', 2, 1, 'Serie A'),
(1, 20, '2026-02-25', 2, 2, 'Ligue des champions'),
(2, 4, '2026-03-03', 3, 0, 'Coupe du Roi'),
(12, 19, '2026-03-04', 2, 1, 'Premier League'),
(1, 20, '2026-03-06', 1, 3, 'Ligue 1'),
(12, 7, '2026-03-07', 1, 3, 'FA Cup'),
(14, 5, '2026-03-10', 1, 0, 'Ligue des champions'),
(9, 6, '2026-03-10', 1, 6, 'Ligue des champions'),
(12, 2, '2026-03-10', 1, 1, 'Ligue des champions'),
(1, 10, '2026-03-11', 5, 2, 'Ligue des champions'),
(3, 7, '2026-03-11', 3, 0, 'Ligue des champions'),
(10, 12, '2026-03-14', 0, 1, 'Premier League'),
(10, 1, '2026-03-17', 0, 3, 'Ligue des champions'),
(7, 3, '2026-03-17', 1, 2, 'Ligue des champions'),
(5, 14, '2026-03-18', 4, 0, 'Ligue des champions'),
(6, 9, '2026-03-18', 4, 1, 'Ligue des champions'),
(2, 12, '2026-03-18', 7, 2, 'Ligue des champions'),
(3, 4, '2026-03-22', 3, 2, 'Liga'),
(7, 5, '2026-04-04', 4, 0, 'FA Cup'),
(4, 2, '2026-04-04', 1, 2, 'Liga'),
(3, 6, '2026-04-07', 1, 2, 'Ligue des champions'),
(1, 5, '2026-04-08', 2, 0, 'Ligue des champions'),
(2, 4, '2026-04-08', 0, 2, 'Ligue des champions'),
(10, 7, '2026-04-12', 0, 3, 'Premier League'),
(5, 1, '2026-04-14', 0, 2, 'Ligue des champions'),
(4, 2, '2026-04-14', 1, 2, 'Ligue des champions'),
(6, 3, '2026-04-15', 4, 3, 'Ligue des champions'),
(10, 19, '2026-04-18', 0, 1, 'Premier League'),
(1, 6, '2026-04-28', 5, 4, 'Ligue des champions'),
(19, 5, '2026-05-03', 3, 2, 'Premier League'),
(6, 1, '2026-05-06', 1, 1, 'Ligue des champions'),
(5, 10, '2026-05-09', 1, 1, 'Premier League'),
(2, 3, '2026-05-10', 2, 0, 'Liga'),
(10, 7, '2026-05-16', 0, 1, 'FA Cup'),                        -- finale, à Wembley
(21, 1, '2026-05-17', 2, 1, 'Ligue 1');

-- Saison 2026-27 : août au 5 octobre 2026
INSERT INTO matches (fk_id_equipe_local, fk_id_equipe_visite, date_match, score_equipe_local, score_equipe_visite, competition) VALUES
(12, 5, '2026-08-23', 2, 2, 'Premier League'),
(20, 8, '2026-08-30', 2, 0, 'Ligue 1'),
(1, 20, '2026-09-04', 1, 2, 'Ligue 1'),
(18, 9, '2026-09-05', 2, 1, 'Serie A'),
(8, 21, '2026-09-06', 2, 3, 'Ligue 1'),
(5, 4, '2026-09-09', 2, 1, 'Ligue des champions'),
(19, 7, '2026-09-13', 0, 1, 'Premier League'),
(8, 1, '2026-09-20', 1, 2, 'Ligue 1'),
(4, 3, '2026-09-20', 2, 1, 'Liga');

-- ---------- Contrôles rapides ---------------------------------------
-- SELECT 'equipes' t, COUNT(*) FROM equipes UNION ALL SELECT 'joueurs', COUNT(*) FROM joueurs
-- UNION ALL SELECT 'entraineur', COUNT(*) FROM entraineur UNION ALL SELECT 'matches', COUNT(*) FROM matches;
