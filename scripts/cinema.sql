-- =====================================================================
--  Jeu de données CINEMA — PostgreSQL (rejouable / idempotent)
--  Cours SQL S1 — BTS SIO 1re année
--  Porté depuis le script MySQL "Modèle de données Cinéma.sql".
--  Conventions : identifiants en snake_case, montants en entiers ($).
--  Chargement : automatique au "docker compose up -d" (service init).
--
--  Le numéro ci-dessous est lu par compose.yml : l'AUGMENTER force le
--  rechargement du jeu chez les étudiants (⚠ le schéma cinema est alors
--  remis à neuf). Sans cette ligne, un script vaut "version 1".
-- VERSION : 4
--    v2 (26/11/2026) : 8 critiques et 50 revues ajoutés (TP agrégats).
--    v3 (26/11/2026) : 2 de ces revues ont une note NULL.
--    v4 (30/11/2026) : FUSION des deux lignées du jeu. Base « complétée »
--                      d'octobre (35 films, 117 acteurs, 153 rôles,
--                      54 tournages) + les 9 critiques et les 50 revues
--                      des v2/v3 + les critiques Martin et Durand.
--                      11 critiques, 108 revues.
--
--  Base complétée (octobre 2026) :
--    * corrections : Ian Malcolm (Jurassic Park) = Jeff Goldblum ;
--      Edie Stall (A History of Violence) = Maria Bello ;
--      Skyfall réalisé par Sam Mendes ; "Shangai" -> "Shanghai"
--    * genres manquants (Impitoyable), castings étoffés, tournages,
--      critiques supplémentaires, clé primaire sur REVUE
--    * nouveaux films : Casino, Le Seigneur des anneaux (1, 2, 3),
--      Barry Lyndon, Spartacus, Les Sentiers de la gloire
--    * salaires des lignes ajoutées : ordres de grandeur estimés ;
--      recettes : mondiales, arrondies ; NULL = recette inconnue
--    * "pièges" pédagogiques conservés/ajoutés pour les jointures
--      externes : pays sans tournage (Belgique), genre sans film
--      (Dessin animé), critiques sans revue (Rossi, Petit), film sans
--      revue (Vendredi 13), 2 revues à la note NULL, acteurs sans
--      casting (id 105, 400-404), films sans tournage, recette NULL
-- =====================================================================

-- Chaque jeu de données vit dans son propre schéma pour éviter toute
-- collision de noms (les jeux Cinéma, Football et Pays utilisent tous
-- des tables "pays"). Pour interroger ce jeu : SET search_path TO cinema;
CREATE SCHEMA IF NOT EXISTS cinema;
SET search_path TO cinema, public;

-- ---------- Suppression (ordre inverse des dépendances) --------------
DROP TABLE IF EXISTS tournage        CASCADE;
DROP TABLE IF EXISTS revue           CASCADE;
DROP TABLE IF EXISTS critique        CASCADE;
DROP TABLE IF EXISTS realisateurfilm CASCADE;
DROP TABLE IF EXISTS realisateur     CASCADE;
DROP TABLE IF EXISTS filmgenre       CASCADE;
DROP TABLE IF EXISTS genre           CASCADE;
DROP TABLE IF EXISTS casting         CASCADE;
DROP TABLE IF EXISTS film            CASCADE;
DROP TABLE IF EXISTS acteur          CASCADE;
DROP TABLE IF EXISTS pays            CASCADE;

-- ---------- 1. PAYS --------------------------------------------------
CREATE TABLE pays (
    id_pays INT NOT NULL PRIMARY KEY,
    nom     VARCHAR(50)
);

INSERT INTO pays (id_pays, nom) VALUES
(1, 'USA'),
(2, 'France'),
(3, 'Royaume-Uni'),
(4, 'Italie'),
(5, 'Chine'),
(6, 'Turquie'),
(7, 'Japon'),
(8, 'Canada'),
(9, 'Nouvelle-Zélande'),
(10, 'Australie'),
(11, 'Allemagne'),
(12, 'Irlande'),
(13, 'Espagne'),
(14, 'Pologne'),
(15, 'Philippines'),
(16, 'Maroc'),
(17, 'République dominicaine'),
(18, 'Belgique');            -- volontairement sans tournage ni acteur

-- ---------- 2. ACTEUR -----------------------------------------------
CREATE TABLE acteur (
    id_acteur      INT NOT NULL PRIMARY KEY,
    fk_id_pays     INT DEFAULT 1,
    nom            VARCHAR(40),
    prenom         VARCHAR(40),
    genre          CHAR(1),
    date_naissance DATE,
    FOREIGN KEY (fk_id_pays) REFERENCES pays (id_pays)
);

INSERT INTO acteur (id_acteur, fk_id_pays, nom, prenom, genre, date_naissance) VALUES
(27, 1, 'Brando', 'Marlon', 'H', '1924-04-03'),
(51, 1, 'Pacino', 'Al', 'H', '1940-04-25'),
(53, 1, 'Caan', 'James', 'H', '1940-03-26'),
(56, 1, 'Duvall', 'Robert', 'H', '1931-01-05'),
(59, 1, 'Keaton', 'Diane', 'F', '1946-01-05'),
(60, 1, 'De Niro', 'Robert', 'H', '1943-08-17'),
(65, 1, 'Shire', 'Talia', 'F', '1946-04-25'),
(72, 1, 'Garcia', 'Andy', 'H', '1956-04-12'),
(75, 1, 'Coppola', 'Sofia', 'F', '1971-05-14'),
(80, 1, 'Kilmer', 'Val', 'H', '1959-12-31'),
(100, 1, 'Eastwood', 'Clint', 'H', '1930-05-31'),
(101, 1, 'Hackman', 'Gene', 'H', '1930-01-30'),
(102, 1, 'Freeman', 'Morgan', 'H', '1937-06-01'),
(103, 3, 'Harris', 'Richard', 'H', '1930-10-01'),
(105, 2, 'Robert', 'Timothée', 'H', '1971-06-15'),
(110, 1, 'Steinfeld', 'Hailee', 'F', '1996-12-11'),
(120, 1, 'Bridges', 'Jeff', 'H', '1949-12-04'),
(130, 1, 'Damon', 'Matt', 'H', '1970-10-08'),
(132, 1, 'Sheen', 'Martin', 'H', '1940-08-03'),
(135, 1, 'Nicholson', 'Jack', 'H', '1937-04-22'),
(140, 1, 'Ledger', 'Heath', 'H', '1979-04-04'),
(200, 1, 'DiCaprio', 'Leonardo', 'H', '1974-11-11'),
(201, 1, 'Hanks', 'Tom', 'H', '1956-07-09'),
(202, 1, 'Foster', 'Jodie', 'F', '1962-11-19'),
(203, 1, 'Pesci', 'Joe', 'H', '1943-02-09'),
(204, 1, 'Liotta', 'Ray', 'H', '1954-12-18'),
(205, 1, 'Osment', 'Haley Joel', 'H', '1988-04-10'),
(206, 3, 'Law', 'Jude', 'H', '1972-12-29'),
(207, 3, 'Neill', 'Sam', 'H', '1947-09-14'),
(208, 1, 'Dern', 'Laura', 'F', '1967-02-10'),
(209, 3, 'Neeson', 'Liam', 'H', '1952-06-07'),
(210, 3, 'Kingsley', 'Ben', 'H', '1943-12-31'),
(211, 1, 'Robbie', 'Margot', 'F', '1990-07-02'),
(212, 1, 'Hill', 'Jonah', 'H', '1983-12-20'),
(213, 1, 'Ruffalo', 'Mark', 'H', '1967-11-22'),
(214, 1, 'Keitel', 'Harvey', 'H', '1939-05-13'),
(220, 1, 'Gordon-Levitt', 'Joseph', 'H', '1981-02-17'),
(221, 1, 'Page', 'Elliot', 'H', '1987-02-21'),
(222, 3, 'Hardy', 'Tom', 'H', '1977-09-15'),
(223, 2, 'Cotillard', 'Marion', 'F', '1975-09-30'),
(224, 1, 'Duvall', 'Shelley', 'F', '1949-07-07'),
(225, 1, 'Lloyd', 'Danny', 'H', '1972-10-13'),
(226, 1, 'Palmer', 'Betsy', 'F', '1926-11-01'),
(230, 1, 'Curtis', 'Jamie Lee', 'F', '1958-11-22'),
(231, 1, 'Castle', 'Nick', 'H', '1947-09-21'),
(232, 1, 'Lehman', 'Ari', 'H', '1965-05-02'),
(240, 1, 'Englund', 'Robert', 'H', '1947-06-06'),
(241, 1, 'Depp', 'Johnny', 'H', '1963-06-09'),
(242, 1, 'Langenkamp', 'Heather', 'F', '1964-07-17'),
(250, 1, 'Cruise', 'Tom', 'H', '1962-07-03'),
(251, 1, 'Foxx', 'Jamie', 'H', '1967-12-13'),
(252, 3, 'Farrell', 'Colin', 'H', '1976-05-31'),
(253, 5, 'Li', 'Gong', 'F', '1965-12-31'),
(254, 3, 'Harris', 'Naomie', 'F', '1976-09-06'),
(255, 3, 'Hinds', 'Ciarán', 'H', '1953-02-09'),
(260, 1, 'Mortensen', 'Viggo', 'H', '1958-10-20'),
(261, 1, 'Harris', 'Ed', 'H', '1950-11-28'),
(262, 3, 'Watts', 'Naomi', 'F', '1968-09-28'),
(263, 2, 'Cassel', 'Vincent', 'H', '1966-11-23'),
(264, 3, 'Fassbender', 'Michael', 'H', '1977-04-02'),
(265, 3, 'Knightley', 'Keira', 'F', '1985-03-26'),
(270, 3, 'Craig', 'Daniel', 'H', '1968-03-02'),
-- compléments des films existants
(271, 1, 'Goldblum', 'Jeff', 'H', '1952-10-22'),
(272, 1, 'Bello', 'Maria', 'F', '1967-04-18'),
(273, 1, 'Keaton', 'Michael', 'H', '1951-09-05'),
(274, 1, 'Basinger', 'Kim', 'F', '1953-12-08'),
(275, 3, 'Bale', 'Christian', 'H', '1974-01-30'),
(276, 3, 'Oldman', 'Gary', 'H', '1958-03-21'),
(277, 1, 'Eckhart', 'Aaron', 'H', '1968-03-12'),
(278, 3, 'Caine', 'Michael', 'H', '1933-03-14'),
(279, 3, 'Dench', 'Judi', 'F', '1934-12-09'),
(280, 13, 'Bardem', 'Javier', 'H', '1969-03-01'),
(281, 3, 'Fiennes', 'Ralph', 'H', '1962-12-22'),
(282, 1, 'King', 'Adrienne', 'F', '1960-07-21'),
(283, 1, 'Bacon', 'Kevin', 'H', '1958-07-08'),
(284, 3, 'Pleasence', 'Donald', 'H', '1919-10-05'),
(285, 1, 'Shepherd', 'Cybill', 'F', '1950-02-18'),
(286, 1, 'Bracco', 'Lorraine', 'F', '1954-10-02'),
-- Casino
(300, 1, 'Stone', 'Sharon', 'F', '1958-03-10'),
(301, 1, 'Woods', 'James', 'H', '1947-04-18'),
-- Le Seigneur des anneaux
(302, 1, 'Wood', 'Elijah', 'H', '1981-01-28'),
(303, 3, 'McKellen', 'Ian', 'H', '1939-05-25'),
(304, 1, 'Astin', 'Sean', 'H', '1971-02-25'),
(305, 3, 'Bloom', 'Orlando', 'H', '1977-01-13'),
(306, 10, 'Blanchett', 'Cate', 'F', '1969-05-14'),
(307, 1, 'Tyler', 'Liv', 'F', '1977-07-01'),
(308, 3, 'Lee', 'Christopher', 'H', '1922-05-27'),
(309, 3, 'Serkis', 'Andy', 'H', '1964-04-20'),
(310, 3, 'Rhys-Davies', 'John', 'H', '1944-05-05'),
(311, 3, 'Bean', 'Sean', 'H', '1959-04-17'),
(312, 3, 'Hill', 'Bernard', 'H', '1944-12-17'),
(313, 10, 'Otto', 'Miranda', 'F', '1967-12-16'),
(314, 10, 'Weaving', 'Hugo', 'H', '1960-04-04'),
(315, 3, 'Holm', 'Ian', 'H', '1931-09-12'),
(316, 10, 'Noble', 'John', 'H', '1948-08-20'),
(317, 1, 'Dourif', 'Brad', 'H', '1950-03-18'),
-- Barry Lyndon
(318, 1, 'O''Neal', 'Ryan', 'H', '1941-04-20'),
(319, 1, 'Berenson', 'Marisa', 'F', '1947-02-15'),
(320, 3, 'Magee', 'Patrick', 'H', '1922-03-31'),
(321, 11, 'Krüger', 'Hardy', 'H', '1928-04-12'),
(322, 3, 'Vitali', 'Leon', 'H', '1948-07-26'),
-- Spartacus / Les Sentiers de la gloire
(323, 1, 'Douglas', 'Kirk', 'H', '1916-12-09'),
(324, 3, 'Olivier', 'Laurence', 'H', '1907-05-22'),
(325, 3, 'Simmons', 'Jean', 'F', '1929-01-31'),
(326, 3, 'Laughton', 'Charles', 'H', '1899-07-01'),
(327, 3, 'Ustinov', 'Peter', 'H', '1921-04-16'),
(328, 1, 'Curtis', 'Tony', 'H', '1925-06-03'),
(329, 1, 'Meeker', 'Ralph', 'H', '1920-11-21'),
(330, 1, 'Menjou', 'Adolphe', 'H', '1890-02-18'),
(331, 1, 'Macready', 'George', 'H', '1899-08-29'),
(332, 11, 'Kubrick', 'Christiane', 'F', '1932-05-10'),
(333, 1, 'Carey', 'Timothy', 'H', '1929-03-11'),
-- acteurs sans casting (exercices LIKE / jointures externes)
(400, 2, 'Marceau', 'Sophie', 'F', '1966-11-17'),
(401, 1, 'Mara', 'Rooney', 'F', '1985-04-17'),
(402, 1, 'Madsen', 'Virginia', 'F', '1961-09-11'),
(403, 3, 'Margolyes', 'Miriam', 'F', '1941-05-18'),
(404, 1, 'MacDowell', 'Andie', 'F', '1958-04-21');

-- ---------- 3. FILM --------------------------------------------------
CREATE TABLE film (
    id_film INT NOT NULL PRIMARY KEY,
    titre   VARCHAR(120),
    annee   INT,
    duree   INT,
    pays    VARCHAR(50),
    recette BIGINT
);

INSERT INTO film (id_film, titre, annee, duree, pays, recette) VALUES
(12, 'Le Parrain I', 1972, 175, 'USA', 246000000),
(13, 'Le Parrain II', 1974, 202, 'USA', 48000000),
(14, 'Le Parrain III', 1990, 162, 'USA', 136000000),
(20, 'Heat', 1995, 171, 'USA', 187000000),
(25, 'Impitoyable', 1992, 131, 'USA', 159000000),
(26, 'True Grit', 2010, 110, 'USA', 252000000),
(30, 'Apocalypse Now', 1979, 183, 'USA', 83000000),
(35, 'Batman', 1989, 126, 'USA', 411000000),
(40, 'The Dark Knight', 2008, 152, 'USA', 1006000000),
(50, 'A.I. Intelligence artificielle', 2001, 146, 'USA', 235000000),
(51, 'Jurassic Park', 1993, 127, 'USA', 1046000000),
(52, 'Il faut sauver le soldat Ryan', 1998, 169, 'USA', 482000000),
(53, 'La Liste de Schindler', 1993, 195, 'USA', 322000000),
(60, 'Taxi Driver', 1976, 114, 'USA', 28000000),
(61, 'Les Affranchis', 1990, 146, 'USA', 47000000),
(62, 'Le Loup de Wall Street', 2013, 180, 'USA', 392000000),
(63, 'Shutter Island', 2010, 138, 'USA', 294000000),
(64, 'Casino', 1995, 178, 'USA', 116000000),
(70, 'Inception', 2010, 148, 'USA', 836000000),
(71, 'Shining', 1980, 146, 'USA', 47000000),
(72, 'Vendredi 13', 1980, 95, 'USA', 39000000),
(75, 'Halloween, la nuit des masques', 1978, 91, 'USA', 70000000),
(76, 'Les Griffes de la nuit', 1984, 91, 'USA', 57000000),
(77, 'Collateral', 2004, 120, 'USA', 220000000),
(78, 'Miami Vice : Deux Flics à Miami', 2006, 134, 'USA', 164000000),
(80, 'A History of Violence', 2005, 96, 'USA', 61000000),
(81, 'Les Promesses de l''ombre', 2007, 100, 'UK', 56000000),
(82, 'A Dangerous Method', 2011, 99, 'UK', 30000000),
(90, 'Le Seigneur des anneaux : La Communauté de l''anneau', 2001, 178, 'Nouvelle-Zélande', 871000000),
(91, 'Le Seigneur des anneaux : Les Deux Tours', 2002, 179, 'Nouvelle-Zélande', 926000000),
(92, 'Le Seigneur des anneaux : Le Retour du roi', 2003, 201, 'Nouvelle-Zélande', 1119000000),
(95, 'Les Sentiers de la gloire', 1957, 88, 'USA', NULL),   -- recette inconnue
(96, 'Spartacus', 1960, 197, 'USA', 60000000),
(97, 'Barry Lyndon', 1975, 184, 'UK', 20000000),
(99, 'Skyfall', 2012, 143, 'UK', 1108000000);

-- ---------- 4. CASTING (id auto) ------------------------------------
CREATE TABLE casting (
    id_casting   INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    fk_id_film   INT NOT NULL,
    fk_id_acteur INT NOT NULL,
    fk_id_pays   INT DEFAULT 1,
    role         VARCHAR(100),
    salaire      BIGINT,
    FOREIGN KEY (fk_id_film)   REFERENCES film (id_film),
    FOREIGN KEY (fk_id_acteur) REFERENCES acteur (id_acteur),
    FOREIGN KEY (fk_id_pays)   REFERENCES pays (id_pays)
);

-- Lignes d'origine (ordre et donc id_casting conservés ; 2 corrections)
INSERT INTO casting (fk_id_film, fk_id_acteur, fk_id_pays, role, salaire) VALUES
(12, 27, 1, 'Don Vito Corleone', 250000),
(12, 51, 1, 'Michael Corleone', 35000),
(12, 53, 1, 'Santino "Sonny" Corleone', 35000),
(12, 56, 1, 'Tom Hagen', 36000),
(12, 59, 1, 'Kay Adams', 35000),
(13, 60, 4, 'Vito Corleone', 500000),
(13, 51, 1, 'Michael Corleone', 500000),
(13, 59, 1, 'Kay Adams', 150000),
(13, 65, 1, 'Connie Corleone', 50000),
(13, 56, 1, 'Tom Hagen', 200000),
(14, 65, 1, 'Connie Corleone', 1500000),
(14, 72, 1, 'Vincent Mancini-Corleone', 1000000),
(14, 75, 1, 'Mary Corleone', 400000),
(14, 51, 1, 'Don Michael Corleone', 5000000),
(14, 59, 1, 'Kay Adams', 2000000),
(20, 60, 1, 'Neil Mac Cauley', 12000000),
(20, 51, 1, 'Lieutenant Vincent Hanna', 10000000),
(20, 80, 1, 'Chris Shiherlis', 6000000),
(25, 100, 1, 'William Munny', 15000000),
(25, 101, 1, 'Little Bill Daggett', 4000000),
(25, 102, 1, 'Ned Logan', 1000000),
(25, 103, 3, 'English Bob', 800000),
(26, 110, 1, 'Mattie Ross', 150000),
(26, 120, 1, 'Marshal Reuben J. "Rooster" Cogburn', 10000000),
(26, 130, 1, 'LaBoeuf, Texas Ranger', 5000000),
(30, 27, 1, 'Le colonel Walter E. Kurtz', 3500000),
(30, 56, 1, 'le lieutenant-colonel Bill Kilgore', 500000),
(30, 132, 1, 'le capitaine Benjamin L. Willard', 750000),
(35, 135, 1, 'Joker', 6000000),
(40, 140, 1, 'Joker', 3000000),
(50, 205, 1, 'David', 2000000),
(50, 206, 1, 'Gigolo Joe', 5000000),
(51, 207, 1, 'Pr. Alan Grant', 1000000),
(51, 208, 1, 'Pr. Ellie Sattler', 800000),
(51, 271, 1, 'Ian Malcolm', 1500000),               -- corrigé (Jeff Goldblum)
(52, 201, 1, 'Capitaine John H. Miller', 20000000),
(52, 130, 1, 'Soldat James Francis Ryan', 200000),
(53, 209, 2, 'Oskar Schindler', 1000000),
(53, 210, 2, 'Itzhak Stern', 700000),
(60, 60, 1, 'Travis Bickle', 35000),
(60, 202, 1, 'Iris Steensma', 15000),
(60, 214, 1, 'Matthew "Sport" Higgins', 25000),
(61, 204, 1, 'Henry Hill', 500000),
(61, 60, 1, 'James "Jimmy" Conway', 3000000),
(61, 203, 1, 'Tommy DeVito', 400000),
(62, 200, 1, 'Jordan Belfort', 25000000),
(62, 212, 1, 'Donnie Azoff', 60000),
(62, 211, 1, 'Naomi Lapaglia', 300000),
(63, 200, 1, 'Teddy Daniels', 20000000),
(63, 213, 1, 'Chuck Aule', 3000000),
(63, 210, 1, 'Dr. John Cawley', 1000000),
(70, 200, 1, 'Dom Cobb', 20000000),
(70, 220, 1, 'Arthur', 4000000),
(70, 221, 2, 'Ariane', 3000000),
(70, 222, 3, 'Eames', 3000000),
(70, 223, 2, 'Mal Cobb', 5000000),
(71, 135, 1, 'Jack Torrance', 1200000),
(71, 224, 1, 'Wendy Torrance', 200000),
(71, 225, 1, 'Danny Torrance', 10000),
(72, 226, 1, 'Pamela Voorhees', 50000),
(75, 230, 1, 'Laurie Strode', 8000),
(75, 231, 1, 'Michael Myers (The Shape)', 1000),
(76, 240, 1, 'Freddy Krueger', 20000),
(76, 241, 1, 'Glen Lantz', 5000),
(76, 242, 1, 'Nancy Thompson', 15000),
(72, 232, 1, 'Jason Voorhees (Enfant)', 1000),
(77, 250, 1, 'Vincent', 25000000),
(77, 251, 1, 'Max Durocher', 5000000),
(77, 213, 1, 'Fanning', 2000000),
(78, 252, 1, 'James "Sonny" Crockett', 10000000),
(78, 253, 5, 'Isabella', 2000000),
(78, 254, 1, 'Trudy Joplin', 500000),
(78, 255, 1, 'Agent du FBI Fujima', 300000),
(80, 260, 1, 'Tom Stall', 4000000),
(80, 261, 1, 'Carl Fogarty', 2000000),
(80, 272, 1, 'Edie Stall', 1500000),                -- corrigé (Maria Bello)
(81, 260, 3, 'Nikolai Luzhin', 6000000),
(81, 262, 3, 'Anna Khitrova', 3000000),
(81, 263, 3, 'Kirill', 2000000),
(82, 264, 3, 'Carl Jung', 5000000),
(82, 260, 3, 'Sigmund Freud', 3000000),
(82, 265, 3, 'Sabina Spielrein', 4000000),
(82, 263, 3, 'Otto Gross', 1000000),
(99, 270, 3, 'James Bond', 15000000);

-- Compléments des films existants (salaires estimés)
INSERT INTO casting (fk_id_film, fk_id_acteur, fk_id_pays, role, salaire) VALUES
(35, 273, 1, 'Batman / Bruce Wayne', 5000000),
(35, 274, 1, 'Vicki Vale', 2000000),
(40, 275, 3, 'Batman / Bruce Wayne', 10000000),
(40, 276, 3, 'Lieutenant James Gordon', 4000000),
(40, 277, 1, 'Harvey Dent / Double-Face', 3000000),
(40, 278, 3, 'Alfred Pennyworth', 3000000),
(70, 278, 3, 'Professeur Stephen Miles', 2000000),
(53, 281, 3, 'Amon Göth', 500000),
(99, 279, 3, 'M', 3000000),
(99, 280, 13, 'Raoul Silva', 4000000),
(99, 281, 3, 'Gareth Mallory', 3000000),
(72, 282, 1, 'Alice Hardy', 3000),
(72, 283, 1, 'Jack Burrell', 2500),
(75, 284, 3, 'Dr Sam Loomis', 20000),
(60, 285, 1, 'Betsy', 40000),
(61, 286, 1, 'Karen Hill', 400000);

-- Casino
INSERT INTO casting (fk_id_film, fk_id_acteur, fk_id_pays, role, salaire) VALUES
(64, 60, 1, 'Sam "Ace" Rothstein', 14000000),
(64, 300, 1, 'Ginger McKenna', 6000000),
(64, 203, 1, 'Nicky Santoro', 5000000),
(64, 301, 1, 'Lester Diamond', 2000000);

-- Le Seigneur des anneaux : La Communauté de l'anneau
INSERT INTO casting (fk_id_film, fk_id_acteur, fk_id_pays, role, salaire) VALUES
(90, 302, 1, 'Frodon Sacquet', 250000),
(90, 303, 3, 'Gandalf le Gris', 500000),
(90, 260, 1, 'Aragorn', 250000),
(90, 304, 1, 'Samsagace Gamegie', 250000),
(90, 311, 3, 'Boromir', 250000),
(90, 305, 3, 'Legolas', 175000),
(90, 310, 3, 'Gimli', 200000),
(90, 306, 10, 'Galadriel', 300000),
(90, 307, 1, 'Arwen', 300000),
(90, 308, 3, 'Saroumane', 300000),
(90, 315, 3, 'Bilbon Sacquet', 200000);

-- Le Seigneur des anneaux : Les Deux Tours
INSERT INTO casting (fk_id_film, fk_id_acteur, fk_id_pays, role, salaire) VALUES
(91, 302, 1, 'Frodon Sacquet', 250000),
(91, 303, 3, 'Gandalf le Blanc', 500000),
(91, 260, 1, 'Aragorn', 250000),
(91, 304, 1, 'Samsagace Gamegie', 250000),
(91, 305, 3, 'Legolas', 175000),
(91, 310, 3, 'Gimli', 200000),
(91, 309, 3, 'Gollum / Sméagol', 200000),
(91, 312, 3, 'Théoden', 150000),
(91, 313, 10, 'Éowyn', 150000),
(91, 317, 1, 'Gríma Langue-de-Serpent', 150000);

-- Le Seigneur des anneaux : Le Retour du roi
INSERT INTO casting (fk_id_film, fk_id_acteur, fk_id_pays, role, salaire) VALUES
(92, 302, 1, 'Frodon Sacquet', 250000),
(92, 303, 3, 'Gandalf le Blanc', 500000),
(92, 260, 1, 'Aragorn', 250000),
(92, 304, 1, 'Samsagace Gamegie', 250000),
(92, 305, 3, 'Legolas', 175000),
(92, 309, 3, 'Gollum / Sméagol', 200000),
(92, 312, 3, 'Théoden', 150000),
(92, 313, 10, 'Éowyn', 150000),
(92, 316, 10, 'Denethor', 150000),
(92, 314, 10, 'Elrond', 200000),
(92, 307, 1, 'Arwen', 300000);

-- Les Sentiers de la gloire
INSERT INTO casting (fk_id_film, fk_id_acteur, fk_id_pays, role, salaire) VALUES
(95, 323, 1, 'Colonel Dax', 350000),
(95, 330, 1, 'Général Broulard', 50000),
(95, 331, 1, 'Général Mireau', 30000),
(95, 329, 1, 'Caporal Philippe Paris', 25000),
(95, 333, 1, 'Soldat Maurice Ferol', 10000),
(95, 332, 11, 'La jeune Allemande', 1000);

-- Spartacus
INSERT INTO casting (fk_id_film, fk_id_acteur, fk_id_pays, role, salaire) VALUES
(96, 323, 1, 'Spartacus', 1000000),
(96, 324, 3, 'Marcus Licinius Crassus', 250000),
(96, 325, 3, 'Varinia', 250000),
(96, 326, 3, 'Sempronius Gracchus', 200000),
(96, 327, 3, 'Lentulus Batiatus', 200000),
(96, 328, 1, 'Antoninus', 200000);

-- Barry Lyndon
INSERT INTO casting (fk_id_film, fk_id_acteur, fk_id_pays, role, salaire) VALUES
(97, 318, 1, 'Redmond Barry (Barry Lyndon)', 1000000),
(97, 319, 1, 'Lady Honoria Lyndon', 150000),
(97, 320, 3, 'Le chevalier de Balibari', 50000),
(97, 321, 11, 'Capitaine Potzdorf', 50000),
(97, 322, 3, 'Lord Bullingdon', 20000);

-- ---------- 5. GENRE -------------------------------------------------
CREATE TABLE genre (
    id_genre INT NOT NULL PRIMARY KEY,
    titre    VARCHAR(120)
);

INSERT INTO genre (id_genre, titre) VALUES
(5, 'Drame'), (10, 'Action'), (15, 'Policier'), (20, 'Comédie'), (25, 'Western'),
(30, 'Histoire'), (35, 'Romance'), (40, 'Fantastique'), (45, 'SF'), (50, 'Dessin animé'),
(55, 'Thriller'), (60, 'Guerre'), (65, 'Biographie'), (70, 'Horreur'),
(75, 'Aventure'), (80, 'Péplum');

-- ---------- 6. FILMGENRE (clé primaire composée) --------------------
CREATE TABLE filmgenre (
    fk_id_film  INT NOT NULL,
    fk_id_genre INT NOT NULL,
    PRIMARY KEY (fk_id_film, fk_id_genre),
    FOREIGN KEY (fk_id_film)  REFERENCES film (id_film),
    FOREIGN KEY (fk_id_genre) REFERENCES genre (id_genre)
);

INSERT INTO filmgenre (fk_id_film, fk_id_genre) VALUES
(12, 5), (13, 5), (14, 5), (12, 10), (13, 10), (14, 10), (20, 10), (12, 15), (13, 15), (14, 15), (20, 15),
(25, 25), (25, 5),
(26, 25), (26, 5), (30, 5), (30, 10), (30, 30), (35, 40), (35, 10), (40, 40), (40, 10),
(50, 45), (50, 5), (51, 45), (51, 10), (51, 75), (52, 60), (52, 5), (53, 65), (53, 30),
(60, 5), (60, 15), (61, 15), (61, 65), (62, 65), (62, 20), (63, 55), (63, 40),
(64, 15), (64, 5), (64, 65),
(70, 45), (70, 55), (71, 70), (71, 5), (72, 70), (75, 70), (76, 70),
(77, 55), (77, 15), (78, 15), (78, 10), (78, 55),
(80, 55), (80, 5), (80, 10), (81, 55), (81, 15), (81, 5), (82, 5), (82, 65),
(90, 40), (90, 75),
(91, 40), (91, 75), (91, 10),
(92, 40), (92, 75), (92, 10),
(95, 60), (95, 5), (95, 30),
(96, 80), (96, 30), (96, 5), (96, 10),
(97, 5), (97, 30), (97, 35),
(99, 10), (99, 55);

-- ---------- 7. REALISATEUR ------------------------------------------
CREATE TABLE realisateur (
    id_realisateur INT NOT NULL PRIMARY KEY,
    fk_id_pays     INT DEFAULT 1,
    nom            VARCHAR(40),
    prenom         VARCHAR(40),
    FOREIGN KEY (fk_id_pays) REFERENCES pays (id_pays)
);

INSERT INTO realisateur (id_realisateur, fk_id_pays, nom, prenom) VALUES
(10, 1, 'Eastwood', 'Clint'),
(12, 1, 'Coppola', 'Francis Ford'),
(15, 1, 'Mann', 'Michael'),
(20, 1, 'Coen', 'Joel'),
(21, 1, 'Coen', 'Ethan'),
(50, 2, 'Robert', 'Timothée'),
(60, 1, 'Burton', 'Tim'),
(61, 3, 'Nolan', 'Christopher'),
(70, 1, 'Spielberg', 'Steven'),
(71, 1, 'Scorsese', 'Martin'),
(80, 3, 'Kubrick', 'Stanley'),
(81, 1, 'Cunningham', 'Sean S.'),
(82, 1, 'Carpenter', 'John'),
(83, 1, 'Craven', 'Wes'),
(85, 8, 'Cronenberg', 'David'),
(86, 3, 'Mendes', 'Sam'),
(87, 9, 'Jackson', 'Peter');

-- ---------- 8. REALISATEURFILM (id auto) ----------------------------
CREATE TABLE realisateurfilm (
    id_realfilm       INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    fk_id_film        INT NOT NULL,
    fk_id_realisateur INT NOT NULL,
    FOREIGN KEY (fk_id_film)        REFERENCES film (id_film),
    FOREIGN KEY (fk_id_realisateur) REFERENCES realisateur (id_realisateur)
);

INSERT INTO realisateurfilm (fk_id_film, fk_id_realisateur) VALUES
(12, 12), (13, 12), (14, 12), (20, 15), (25, 10), (26, 20), (26, 21), (30, 12), (35, 60), (40, 61),
(50, 70), (51, 70), (52, 70), (53, 70), (60, 71), (61, 71), (62, 71), (63, 71),
(70, 61), (71, 80), (72, 81), (75, 82), (76, 83), (77, 15), (78, 15),
(80, 85), (81, 85), (82, 85),
(99, 86),                                    -- corrigé : Sam Mendes
(64, 71),
(90, 87), (91, 87), (92, 87),
(95, 80), (96, 80), (97, 80);

-- ---------- 9. CRITIQUE (id auto) -----------------------------------
CREATE TABLE critique (
    id_critique INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nom         VARCHAR(40)
);

-- id 1 à 11 dans l'ordre d'insertion.
-- Rossi (8) et Petit (9) n'ont écrit AUCUNE revue (volontaire : anti-jointure,
-- COUNT(*) vs COUNT(colonne) après un LEFT JOIN).
INSERT INTO critique (nom) VALUES
('Robert'),    -- 1
('Lefèvre'),   -- 2
('Nguyen'),    -- 3
('Benali'),    -- 4
('Dubois'),    -- 5
('Moreau'),    -- 6
('Diallo'),    -- 7
('Rossi'),     -- 8 : aucune revue
('Petit'),     -- 9 : aucune revue
('Martin'),    -- 10
('Durand');    -- 11

-- ---------- 10. REVUE ------------------------------------------------
CREATE TABLE revue (
    fk_id_critique INT NOT NULL,
    fk_id_film     INT NOT NULL,
    note           INT,
    PRIMARY KEY (fk_id_critique, fk_id_film),
    FOREIGN KEY (fk_id_critique) REFERENCES critique (id_critique),
    FOREIGN KEY (fk_id_film)     REFERENCES film (id_film)
);

-- « Vendredi 13 » (72) reste sans AUCUNE revue (volontaire : anti-jointure,
-- film à 0 note dans un LEFT JOIN).
-- 2 revues ont une note NULL (volontaire : COUNT(*) vs COUNT(note), AVG) :
--   Dubois / Miami Vice (78) et Diallo / Collateral (77).

-- Robert (1) : tous les films sauf Vendredi 13 (34 revues)
INSERT INTO revue (fk_id_film, fk_id_critique, note) VALUES
(12, 1, 9), (13, 1, 10), (14, 1, 10), (20, 1, 9), (25, 1, 9), (26, 1, 7), (30, 1, 10), (35, 1, 6), (40, 1, 9),
(50, 1, 8), (51, 1, 9), (60, 1, 10), (61, 1, 10), (63, 1, 8),
(70, 1, 9), (71, 1, 10), (75, 1, 9), (76, 1, 8), (77, 1, 8), (78, 1, 7), (80, 1, 8), (81, 1, 9), (82, 1, 7),
(52, 1, 9), (53, 1, 10), (62, 1, 8), (99, 1, 8),
(64, 1, 10), (90, 1, 9), (91, 1, 9), (92, 1, 10), (95, 1, 10), (96, 1, 9), (97, 1, 10);

-- 50 revues des critiques 2 à 7 (12 + 10 + 9 + 8 + 7 + 4), issues des v2/v3.
INSERT INTO revue (fk_id_film, fk_id_critique, note) VALUES
-- Lefèvre (12 revues)
(12, 2, 9), (13, 2, 9), (14, 2, 6), (20, 2, 8), (30, 2, 10), (40, 2, 9),
(52, 2, 8), (53, 2, 10), (60, 2, 9), (61, 2, 9), (70, 2, 7), (99, 2, 6),
-- Nguyen (10 revues)
(12, 3, 10), (20, 3, 10), (35, 3, 7), (40, 3, 10), (51, 3, 8),
(62, 3, 8), (63, 3, 7), (70, 3, 10), (77, 3, 9), (99, 3, 8),
-- Benali (9 revues)
(13, 4, 8), (25, 4, 9), (26, 4, 8), (30, 4, 7), (50, 4, 5), (53, 4, 9), (71, 4, 9), (80, 4, 7), (82, 4, 6),
-- Dubois (8 revues)
(51, 5, 9), (52, 5, 9), (62, 5, 5), (71, 5, 6), (75, 5, 8), (76, 5, 7), (78, 5, NULL), (81, 5, 8),
-- Moreau (7 revues)
(12, 6, 8), (14, 6, 4), (35, 6, 5), (40, 6, 8), (62, 6, 9), (70, 6, 6), (99, 6, 7),
-- Diallo (4 revues)
(20, 7, 9), (60, 7, 8), (61, 7, 10), (77, 7, NULL);

-- Martin (10) : 15 revues, surtout sur les films ajoutés en octobre
INSERT INTO revue (fk_id_film, fk_id_critique, note) VALUES
(12, 10, 10), (13, 10, 9), (20, 10, 8), (40, 10, 10), (51, 10, 7), (61, 10, 9), (64, 10, 9),
(70, 10, 8), (71, 10, 9), (90, 10, 8), (91, 10, 7), (92, 10, 9), (96, 10, 8), (97, 10, 6), (99, 10, 7);

-- Durand (11) : 9 revues
INSERT INTO revue (fk_id_film, fk_id_critique, note) VALUES
(12, 11, 8), (30, 11, 9), (35, 11, 5), (53, 11, 10), (60, 11, 9), (62, 11, 6),
(76, 11, 5), (95, 11, 10), (97, 11, 9);

-- ---------- 11. TOURNAGE (id auto) ----------------------------------
CREATE TABLE tournage (
    id_tournage INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    fk_id_film  INT NOT NULL,
    fk_id_pays  INT NOT NULL,
    region      VARCHAR(100),
    FOREIGN KEY (fk_id_film) REFERENCES film (id_film),
    FOREIGN KEY (fk_id_pays) REFERENCES pays (id_pays)
);

INSERT INTO tournage (fk_id_film, fk_id_pays, region) VALUES
(99, 6, 'Istanbul'),
(99, 5, 'Shanghai'),
(99, 5, 'Pékin'),
(99, 3, 'Highlands'),
(12, 1, 'New York'),
(12, 4, 'Sicile'),
(70, 2, 'Paris'),
(70, 7, 'Tokyo'),
-- compléments
(13, 1, 'Lac Tahoe'),
(13, 4, 'Sicile'),
(13, 17, 'Saint-Domingue'),
(14, 4, 'Rome'),
(14, 4, 'Sicile'),
(20, 1, 'Los Angeles'),
(25, 8, 'Alberta'),
(26, 1, 'Texas'),
(30, 15, 'Luçon'),
(35, 3, 'Pinewood Studios'),
(40, 1, 'Chicago'),
(40, 5, 'Hong Kong'),
(51, 1, 'Hawaï'),
(52, 12, 'Curracloe'),
(53, 14, 'Cracovie'),
(60, 1, 'New York'),
(61, 1, 'New York'),
(62, 1, 'New York'),
(63, 1, 'Massachusetts'),
(64, 1, 'Las Vegas'),
(70, 1, 'Los Angeles'),
(70, 8, 'Alberta'),
(70, 16, 'Tanger'),
(70, 3, 'Cardington'),
(71, 3, 'Elstree Studios'),
(71, 1, 'Oregon'),
(72, 1, 'New Jersey'),
(75, 1, 'Californie'),
(76, 1, 'Los Angeles'),
(77, 1, 'Los Angeles'),
(78, 1, 'Miami'),
(80, 8, 'Ontario'),
(81, 3, 'Londres'),
(82, 11, 'Constance'),
(82, 11, 'Cologne'),
(90, 9, 'Matamata'),
(90, 9, 'Wellington'),
(91, 9, 'Canterbury'),
(91, 9, 'Wellington'),
(92, 9, 'Tongariro'),
(92, 9, 'Wellington'),
(95, 11, 'Bavière'),
(96, 1, 'Californie'),
(96, 13, 'Madrid'),
(97, 12, 'Waterford'),
(97, 3, 'Angleterre');
-- Quelques films restent volontairement sans tournage renseigné :
-- SELECT titre FROM film f LEFT JOIN tournage t ON t.fk_id_film = f.id_film WHERE t.id_tournage IS NULL;

-- ---------- Contrôles rapides ---------------------------------------
-- SELECT 'pays' t, COUNT(*) FROM pays UNION ALL SELECT 'acteur', COUNT(*) FROM acteur
-- UNION ALL SELECT 'film', COUNT(*) FROM film UNION ALL SELECT 'casting', COUNT(*) FROM casting
-- UNION ALL SELECT 'revue', COUNT(*) FROM revue UNION ALL SELECT 'tournage', COUNT(*) FROM tournage;
