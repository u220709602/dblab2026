-- Week 11: movie_db denormalize -> normalize (recitation)
-- movie_db_denormalize_model.mwb'deki şema: tek bir `denormalized` tablosu ve
-- week6'daki normalize tablolar. Önce CSV denormalized tabloya yükleniyor,
-- sonra INSERT ... SELECT DISTINCT ile normalize tablolar dolduruluyor.
-- CSV'de başlık satırı yok, ayraç ';', satır sonu CRLF.
-- week6'daki movie_db ile çakışmasın diye ayrı bir veritabanı kullanılıyor.

CREATE DATABASE IF NOT EXISTS movie_db_normalize;
USE movie_db_normalize;

-- 1) Denormalize tablo
CREATE TABLE denormalized (
  movie_id               INT,
  title                  VARCHAR(100),
  ranking                INT,
  rating                 DECIMAL(3,1),
  year                   INT,
  votes                  INT,
  duration               INT,
  oscars                 INT,
  budget                 BIGINT,
  language_name          VARCHAR(30),
  genre_name             VARCHAR(30),
  producer_country_id    INT,
  producer_country_name  VARCHAR(45),
  director_id            INT,
  director_country_id    INT,
  director_country_name  VARCHAR(45),
  director_name          VARCHAR(60),
  star_id                INT,
  star_country_id        INT,
  star_country_name      VARCHAR(45),
  star_name              VARCHAR(60)
);

-- Workbench'te çalışması için bağlantıda OPT_LOCAL_INFILE=1 ve
-- sunucuda local_infile=ON olmalı.
LOAD DATA LOCAL INFILE 'week11_movie_db/movie_db_denormalized.csv' INTO TABLE denormalized
  FIELDS TERMINATED BY ';' LINES TERMINATED BY '\r\n';

SELECT COUNT(*) FROM denormalized;   -- 513

-- 2) Normalize tablolar (week6 ile aynı şema)
CREATE TABLE countries (
  country_id    INT         NOT NULL,
  country_name  VARCHAR(45) NOT NULL,
  PRIMARY KEY (country_id)
);

CREATE TABLE movies (
  movie_id  INT          NOT NULL,
  title     VARCHAR(100) NOT NULL,
  ranking   INT,
  rating    DECIMAL(3,1),
  year      INT,
  votes     INT,
  duration  INT,
  oscars    INT,
  budget    BIGINT,
  PRIMARY KEY (movie_id)
);

CREATE TABLE directors (
  director_id    INT         NOT NULL,
  country_id     INT,
  director_name  VARCHAR(60) NOT NULL,
  PRIMARY KEY (director_id),
  FOREIGN KEY (country_id) REFERENCES countries (country_id)
);

CREATE TABLE stars (
  star_id     INT         NOT NULL,
  country_id  INT,
  star_name   VARCHAR(60) NOT NULL,
  PRIMARY KEY (star_id),
  FOREIGN KEY (country_id) REFERENCES countries (country_id)
);

CREATE TABLE genres (
  movie_id    INT         NOT NULL,
  genre_name  VARCHAR(30) NOT NULL,
  PRIMARY KEY (movie_id, genre_name),
  FOREIGN KEY (movie_id) REFERENCES movies (movie_id)
);

CREATE TABLE languages (
  movie_id       INT         NOT NULL,
  language_name  VARCHAR(30) NOT NULL,
  PRIMARY KEY (movie_id, language_name),
  FOREIGN KEY (movie_id) REFERENCES movies (movie_id)
);

CREATE TABLE producer_countries (
  movie_id    INT NOT NULL,
  country_id  INT NOT NULL,
  PRIMARY KEY (movie_id, country_id),
  FOREIGN KEY (movie_id)   REFERENCES movies (movie_id),
  FOREIGN KEY (country_id) REFERENCES countries (country_id)
);

CREATE TABLE movie_directors (
  movie_id     INT NOT NULL,
  director_id  INT NOT NULL,
  PRIMARY KEY (movie_id, director_id),
  FOREIGN KEY (movie_id)    REFERENCES movies (movie_id),
  FOREIGN KEY (director_id) REFERENCES directors (director_id)
);

CREATE TABLE movie_stars (
  movie_id  INT NOT NULL,
  star_id   INT NOT NULL,
  PRIMARY KEY (movie_id, star_id),
  FOREIGN KEY (movie_id) REFERENCES movies (movie_id),
  FOREIGN KEY (star_id)  REFERENCES stars (star_id)
);

-- 3) Denormalize tablodan normalize tabloları doldurma (sıra foreign key'lere göre)

-- Ülkeler üç ayrı yerden geliyor: yapımcı, yönetmen ve oyuncu ülkesi.
-- UNION tekrarları zaten kaldırıyor.
INSERT INTO countries (country_id, country_name)
SELECT producer_country_id, producer_country_name FROM denormalized
UNION
SELECT director_country_id, director_country_name FROM denormalized
UNION
SELECT star_country_id, star_country_name FROM denormalized;

INSERT INTO movies (movie_id, title, ranking, rating, year, votes, duration, oscars, budget)
SELECT DISTINCT movie_id, title, ranking, rating, year, votes, duration, oscars, budget
FROM denormalized;

INSERT INTO directors (director_id, country_id, director_name)
SELECT DISTINCT director_id, director_country_id, director_name
FROM denormalized;

INSERT INTO stars (star_id, country_id, star_name)
SELECT DISTINCT star_id, star_country_id, star_name
FROM denormalized;

INSERT INTO genres (movie_id, genre_name)
SELECT DISTINCT movie_id, TRIM(genre_name)
FROM denormalized;

INSERT INTO languages (movie_id, language_name)
SELECT DISTINCT movie_id, TRIM(language_name)
FROM denormalized;

INSERT INTO producer_countries (movie_id, country_id)
SELECT DISTINCT movie_id, producer_country_id
FROM denormalized;

INSERT INTO movie_directors (movie_id, director_id)
SELECT DISTINCT movie_id, director_id
FROM denormalized;

INSERT INTO movie_stars (movie_id, star_id)
SELECT DISTINCT movie_id, star_id
FROM denormalized;

-- 4) Kontrol
SELECT COUNT(*) FROM movies;              -- 20
SELECT COUNT(*) FROM countries;           -- 11 (week6'da 12: Spain hiçbir filmde/kişide geçmediği için denormalize veride yok)
SELECT COUNT(*) FROM directors;           -- 17
SELECT COUNT(*) FROM stars;               -- 52
SELECT COUNT(*) FROM genres;              -- 52
SELECT COUNT(*) FROM languages;           -- 41
SELECT COUNT(*) FROM producer_countries;  -- 27
SELECT COUNT(*) FROM movie_directors;     -- 21
SELECT COUNT(*) FROM movie_stars;         -- 60
