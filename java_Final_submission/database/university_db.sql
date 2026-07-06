-- =====================================================================
--  university_db.sql
--  Βάση δεδομένων για την εφαρμογή διαχείρισης βαθμολογίου (3-tier).
--
--  Τα passwords αποθηκεύονται σε κρυπτογραφημένη (hashed + salted) μορφή.
--  Αλγόριθμος: SHA-256 πάνω στο (saltBytes || passwordBytes), με Base64
--  κωδικοποίηση τόσο του salt όσο και του hash (βλ. PasswordUtil.java).
--
--  Στοιχεία δοκιμαστικής σύνδεσης (plaintext κωδικοί ΜΟΝΟ για δοκιμές):
--    Φοιτητές   : giorgos, maria, kostas, eleni, dimitris, anna, petros,
--                 katerina, giannis, christina, alexandros, evangelia,
--                 thodoris, natalia, stelios          -> κωδικός: student123
--    Καθηγητές  : nikos_prof, elena_prof, mixalis_prof, giorgos_prof,
--                 nikolas_prof, marios_prof, sofia_prof, dimitra_prof,
--                 petros_prof, anna_prof              -> κωδικός: prof123
--    Γραμματεία : secretary, elisavet_sec, ioanna_sec,
--                 marina_sec, popi_sec                -> κωδικός: admin123
-- =====================================================================

DROP DATABASE IF EXISTS university_db;
CREATE DATABASE university_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE university_db;

-- ---------------------------------------------------------------------
-- Πίνακας Χρηστών (Φοιτητές, Καθηγητές, Γραμματεία)
-- ---------------------------------------------------------------------
CREATE TABLE users (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    username    VARCHAR(50)  NOT NULL UNIQUE,
    password    VARCHAR(255) NOT NULL,          -- hashed (Base64 SHA-256)
    salt        VARCHAR(255) NOT NULL,          -- per-user salt (Base64)
    name        VARCHAR(100) NOT NULL,
    surname     VARCHAR(100) NOT NULL,
    department  VARCHAR(100),
    role        ENUM('student','professor','secretary') NOT NULL
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Πίνακας Μαθημάτων
-- ---------------------------------------------------------------------
CREATE TABLE courses (
    course_code  VARCHAR(20) PRIMARY KEY,
    title        VARCHAR(150) NOT NULL,
    semester     INT NOT NULL,
    professor_id INT NULL,
    CONSTRAINT fk_course_professor
        FOREIGN KEY (professor_id) REFERENCES users(id)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- Πίνακας Βαθμολογιών (σχέση Φοιτητή - Μαθήματος)
-- ---------------------------------------------------------------------
CREATE TABLE grades (
    student_id  INT NOT NULL,
    course_code VARCHAR(20) NOT NULL,
    grade       DECIMAL(4,2) NOT NULL,
    PRIMARY KEY (student_id, course_code),
    CONSTRAINT fk_grade_student
        FOREIGN KEY (student_id) REFERENCES users(id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_grade_course
        FOREIGN KEY (course_code) REFERENCES courses(course_code)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

-- =====================================================================
--  Δοκιμαστικά δεδομένα
-- =====================================================================

-- Χρήστες (τα hash/salt αντιστοιχούν στους plaintext κωδικούς του header)
-- 15 φοιτητές (id 1-3, 7-18), 10 καθηγητές (id 4-5, 19-26), 5 γραμματείς (id 6, 27-30)
INSERT INTO users (id, username, password, salt, name, surname, department, role) VALUES
(1, 'giorgos',    'D3GL5RIZronyjB5ywdYP5UE+rFiWDZcnX54qcUI7qPA=', 'qpClmSwQmoUMNb1EWqojSg==', 'Γιώργος',  'Παπαδόπουλος', 'Πληροφορικής', 'student'),
(2, 'maria',      'BgFdzqgQ/pns0a7eYtKXcO2dI85Ci7lz8eckm4JzziE=', '/H2q8933KSyTnn1OpsqBFw==', 'Μαρία',    'Ιωάννου',      'Πληροφορικής', 'student'),
(3, 'kostas',     'z+4LTHHr+Ax6x4yqWn7lsQ8MEFzDU6wL7l70EVJ5y+4=', '2+KXQ8AFy7u4WroqX6QWGw==', 'Κώστας',   'Δημητρίου',    'Πληροφορικής', 'student'),
(4, 'nikos_prof', 'vVbE5TPDm7iziVcs+UC+L2/wdUXDqbOH1hgXFVIEOIw=', 'HyGt/EpcRsY4CgeYkczFhg==', 'Νίκος',    'Αντωνίου',     'Πληροφορικής', 'professor'),
(5, 'elena_prof', 'fiHUL2kP0SU2EZNHrKRMh6cy1W7rQXhdO76nQirFsZQ=', 'w3kUV31BTb5/OBtj2S13KQ==', 'Έλενα',    'Γεωργίου',     'Πληροφορικής', 'professor'),
(6, 'secretary',  'htShL3srFd2QFlMpgREACIPgikLprd5m4RvPWIf3zHs=', 'VbC/cxtkYwIgec47V3aNMg==', 'Σοφία',    'Καραγιάννη',   'Γραμματεία',   'secretary'),
(7, 'eleni',      'FK8hhs5H3M2WgwTyFLMqMXFj/8rzS9B+Pkoz6sn9Oyw=', 'O04+OhRCEMRPYtHbJpUiRQ==', 'Ελένη',    'Παππά',        'Πληροφορικής', 'student'),
(8, 'dimitris',   'U8lOiG9t7hy+izLlflOH+V0cxdKg9pu2rCuQUkxVSUw=', 'It21tLYkKNKwb//kk+NUpA==', 'Δημήτρης', 'Νικολάου',     'Πληροφορικής', 'student'),
(9, 'anna',       'QXMx+3Qz16eS/5j/kgqhC2rcafJVPU7FTvYDGZzZf1E=', '8wj9nXVPFzeqa86J8e6VPQ==', 'Άννα',     'Βασιλείου',    'Πληροφορικής', 'student'),
(10, 'petros',    'XiMVXbQmFOaXkYXV10H7F1u2VPzGR3IW+9NrwasNp60=', 'PPUR+ffVeNOffiFv5tKIsQ==', 'Πέτρος',   'Οικονόμου',    'Πληροφορικής', 'student'),
(11, 'katerina',  'blcEAiWYKFlJMzt4zoV4ga/GPJE4E7vfgqHLNjR/qns=', 'SZCip1ujXHGar1SNi0Vn/A==', 'Κατερίνα', 'Αλεξίου',      'Πληροφορικής', 'student'),
(12, 'giannis',   'qWjEdVKih0zfBmu5OWMiCfQAdeiSTV5cAKgHmxX0fuQ=', 'PedjpFwml+tcsiu+87sprA==', 'Γιάννης',  'Σταθόπουλος',  'Πληροφορικής', 'student'),
(13, 'christina', '4qEAx5c5VVSvU6vm4xDvI2tcq+SkE5n6xC0nxAAPVZQ=', 'EDAh41FdUt4R+KFKQJXXQw==', 'Χριστίνα', 'Μακρή',        'Πληροφορικής', 'student'),
(14, 'alexandros','xgKyv72GX6Jmdsjjhctvipx2bFwE0EDKVAzL+vrT1gU=', 'iYUpipAXp7IXB6dw0PoUrg==', 'Αλέξανδρος','Ρήγας',       'Πληροφορικής', 'student'),
(15, 'evangelia', '1kNOGq3a2PuXobVX4to7SHVRbam3ilN/JZseTnnFVnY=', '1xNWeBTiNVpSHH7uoegE7w==', 'Ευαγγελία','Σαμαρά',       'Πληροφορικής', 'student'),
(16, 'thodoris',  'gg0zVdk53v8LCimuI6wNbb6qkVes5BRWTmOXhn8dEys=', '4jaq2OoiY/LOAKqjfMJugQ==', 'Θοδωρής',  'Λάμπρου',      'Πληροφορικής', 'student'),
(17, 'natalia',   'SyWxvwbIrz/xaMguYT51tiJ30hFQS/73V1efTafJX9Q=', 'UQCczIk+wdrEFHFi0/tSWw==', 'Ναταλία',  'Φωτίου',       'Πληροφορικής', 'student'),
(18, 'stelios',   'VjmPqGqMbRQCFUDaEfSv27nXIIVOL6NvUun/l46YgLs=', 'wB5T3PaawXS6cRJx5sNvEA==', 'Στέλιος',  'Χατζής',       'Πληροφορικής', 'student'),
(19, 'mixalis_prof', 'Zk572/ahd8+Ghs8qSOwjKglCh15+64iI3E940Cbu5U0=', 'wFTM7iDr0/p3UMElQ/y5mg==', 'Μιχάλης', 'Παπαδόπουλος', 'Πληροφορικής', 'professor'),
(20, 'giorgos_prof', 'oQnQiNUozEDj7QCcSSmHRDVbVKfgOpovKE3uhLgEMB0=', 'CCgeFyVmeN/39kFCBFvjVA==', 'Γιώργος', 'Παπάς',        'Πληροφορικής', 'professor'),
(21, 'nikolas_prof', 'z3MfLGH/k79eVyJCvy/O1tCPzzQIKBept+zldSZJWy4=', '5JFMlAh1TQ1JjsNFFlswgA==', 'Νικόλας', 'Δημητρίου',    'Πληροφορικής', 'professor'),
(22, 'marios_prof',  'HIAqtVccPNQA/0cJ4eOkmihAcwpm34CtqUfKu3dP0JI=', 'bOlm0HF36d1yFuua/0421w==', 'Μάριος',  'Ζαχαρία',      'Πληροφορικής', 'professor'),
(23, 'sofia_prof',   '+rIJZLINi7HuIe2Zd0/ceLtrj1H63rpSRiBGHVH+utQ=', 'hdh/lruVtEeYytG1sK1dVg==', 'Σοφία',   'Λεβέντη',      'Πληροφορικής', 'professor'),
(24, 'dimitra_prof', '9NwLbblymyu3Xg3Xy7SDYhosA5dZqGYAjiOazx04wBE=', 'UJG5kUzpCRK+TjRYb/Amng==', 'Δήμητρα', 'Κωστοπούλου',  'Πληροφορικής', 'professor'),
(25, 'petros_prof',  'mVki+4W/CpJCrHPhGPE2Nd18Wk9zGTMrSn46ShEdxwI=', 'MQzJjEJq36vuM4th3pqSZQ==', 'Πέτρος',  'Αναγνώστου',   'Πληροφορικής', 'professor'),
(26, 'anna_prof',    'DuTkfSwNRjuQ62UR788RPBH4P013ycY0Z3O4v9hi8fc=', 'pC4CEB6Rza8tnr5V+oBM+Q==', 'Άννα',    'Μελά',         'Πληροφορικής', 'professor'),
(27, 'elisavet_sec', 'kh4KznPUnH4LnSemRcH3H4Fvxzf6wo+8POM+KIG4x+s=', 'BVeEe6vb/qJcyoqldxb/NQ==', 'Ελισάβετ','Ζέρβα',        'Γραμματεία',   'secretary'),
(28, 'ioanna_sec',   'nsTlFnRMltv9adBUGq7cGyo75uJDb/bM8ceNTPUwIbI=', 'e1etLisOw4dzQwZ9cDWEXQ==', 'Ιωάννα',  'Λιάπη',        'Γραμματεία',   'secretary'),
(29, 'marina_sec',   'XWClA3K5PC8JWdz7qk6QApiZtN7kKc8HJE7oX4YJWnA=', 'SBW13su1Bqgbc5sknRuOig==', 'Μαρίνα',  'Σπύρου',       'Γραμματεία',   'secretary'),
(30, 'popi_sec',     '1lAUlL9tM/QXm4QxtiTuJ+yOu60LDtp9r0aeKCQaIFA=', 'WF+yuoGY1tmTTekH5Oj9cQ==', 'Καλλιόπη','Δούκα',        'Γραμματεία',   'secretary');

-- Μαθήματα - 25 συνολικά, εξάμηνα 1-8 (τα INF301, INF405, MATH201 χωρίς ανατεθειμένο καθηγητή)
INSERT INTO courses (course_code, title, semester, professor_id) VALUES
('INF101',  'Εισαγωγή στον Προγραμματισμό',        1, 4),
('INF102',  'Δομές Δεδομένων',                     2, 4),
('INF103',  'Διακριτά Μαθηματικά',                 1, 19),
('INF104',  'Λογική Σχεδίαση',                     1, 20),
('INF105',  'Αρχιτεκτονική Υπολογιστών',           2, 21),
('INF106',  'Αντικειμενοστρεφής Προγραμματισμός',  2, 22),
('INF201',  'Βάσεις Δεδομένων',                    3, 5),
('INF202',  'Δίκτυα Υπολογιστών',                  4, 5),
('INF203',  'Λειτουργικά Συστήματα',               3, 23),
('INF204',  'Αλγόριθμοι',                          3, 19),
('INF205',  'Θεωρία Υπολογισμού',                  4, 24),
('INF206',  'Ανάλυση Συστημάτων',                  4, 25),
('INF301',  'Τεχνητή Νοημοσύνη',                   5, NULL),
('INF302',  'Μηχανική Μάθηση',                     5, 26),
('INF303',  'Ασφάλεια Πληροφοριακών Συστημάτων',   5, 20),
('INF304',  'Προγραμματισμός στο Διαδίκτυο',       6, 21),
('INF305',  'Κατανεμημένα Συστήματα',              6, 22),
('INF306',  'Γραφικά Υπολογιστών',                 6, 23),
('INF401',  'Εξόρυξη Δεδομένων',                   7, 24),
('INF402',  'Υπολογιστική Νέφους',                 7, 25),
('INF403',  'Επεξεργασία Φυσικής Γλώσσας',         7, 26),
('INF404',  'Ρομποτική',                           8, 4),
('INF405',  'Πτυχιακή Εργασία Ι',                  8, NULL),
('MATH101', 'Μαθηματικά Ι',                        1, 19),
('MATH201', 'Πιθανότητες και Στατιστική',          3, NULL);

-- Βαθμολογίες - 30 εγγραφές (οι φοιτητές 16-18 χωρίς βαθμούς, για δοκιμή κενής κατάστασης)
INSERT INTO grades (student_id, course_code, grade) VALUES
(1,  'INF101',  8.50),
(1,  'INF102',  7.00),
(1,  'INF201',  9.00),
(1,  'INF103',  6.00),
(1,  'INF203',  7.50),
(2,  'INF101',  6.50),
(2,  'INF102',  10.00),
(2,  'INF104',  8.00),
(2,  'MATH101', 9.50),
(3,  'INF101',  5.00),
(3,  'INF102',  6.00),
(3,  'INF103',  4.50),
(7,  'INF101',  7.00),
(7,  'INF102',  8.50),
(7,  'INF203',  9.00),
(8,  'INF101',  9.50),
(8,  'MATH101', 8.00),
(9,  'INF104',  7.50),
(9,  'INF105',  6.00),
(9,  'INF204',  8.50),
(10, 'INF101',  4.00),
(10, 'INF102',  5.50),
(11, 'INF302',  9.00),
(11, 'INF304',  8.50),
(12, 'INF101',  6.00),
(13, 'INF201',  7.00),
(13, 'INF202',  8.00),
(14, 'INF101',  10.00),
(14, 'INF103',  9.50),
(15, 'INF105',  5.50);
