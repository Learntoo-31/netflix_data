-- ============================================================
-- Layer 2: SQL — Transform & Model (PostgreSQL)
-- Netflix Titles Analysis Project
-- ============================================================
-- Run these steps in order inside pgAdmin (Query Tool).
-- The Python notebook (01_python_cleaning.ipynb) must have
-- already run and saved genre_clean.csv, master_clean.csv,
-- and sort_clean.csv into your clean_output/ folder.
-- Load those three CSVs into Postgres first using the method
-- below, then run from STEP 1 onwards.
-- ============================================================


-- ============================================================
-- LOAD DATA INTO POSTGRES (run once)
-- ============================================================
-- In pgAdmin: right-click your database → Query Tool, then:

-- Create genre table
CREATE TABLE IF NOT EXISTS genre_raw (
    genre          TEXT,
    title          TEXT,
    type           TEXT,
    release_year   INT,
    runtime        INT,
    description    TEXT,
    imdb_rating    FLOAT,
    imdb_votes     INT,
    tmdb_rating    FLOAT,
    tmdb_popularity FLOAT,
    jw_rating      FLOAT,
    jw_rating_pct  FLOAT
);

-- Create master table
CREATE TABLE IF NOT EXISTS master_raw (
    sort_mode       TEXT,
    title           TEXT,
    type            TEXT,
    release_year    INT,
    runtime         INT,
    description     TEXT,
    imdb_rating     FLOAT,
    imdb_votes      INT,
    tmdb_rating     FLOAT,
    tmdb_popularity FLOAT,
    jw_rating       FLOAT,
    genre           TEXT,
    jw_rating_pct   FLOAT
);

-- Create sort table
CREATE TABLE IF NOT EXISTS sort_raw (
    sort_mode       TEXT,
    title           TEXT,
    type            TEXT,
    release_year    INT,
    runtime         INT,
    description     TEXT,
    imdb_rating     FLOAT,
    imdb_votes      INT,
    tmdb_rating     FLOAT,
    tmdb_popularity FLOAT,
    jw_rating       FLOAT,
    jw_rating_pct   FLOAT
);

-- After creating tables, import each CSV via pgAdmin:
-- Right-click table → Import/Export Data → select your CSV file → enable Header → OK


-- ============================================================
-- STEP 1: Inspect what was loaded
-- ============================================================
SELECT COUNT(*) AS genre_rows  FROM genre_raw;
SELECT COUNT(*) AS master_rows FROM master_raw;
SELECT COUNT(*) AS sort_rows   FROM sort_raw;

-- Check for any nulls in critical columns
SELECT
    COUNT(*)                              AS total_rows,
    SUM(CASE WHEN title IS NULL THEN 1 ELSE 0 END)        AS null_title,
    SUM(CASE WHEN imdb_rating IS NULL THEN 1 ELSE 0 END)  AS null_imdb,
    SUM(CASE WHEN genre IS NULL THEN 1 ELSE 0 END)        AS null_genre
FROM genre_raw;


-- ============================================================
-- STEP 2: Create a clean unified titles table (from master_raw)
-- This is the single source of truth — one row per title.
-- ============================================================
DROP TABLE IF EXISTS titles_clean;
CREATE TABLE titles_clean AS
SELECT
    title,
    type,
    release_year,
    runtime,
    description,
    imdb_rating,
    imdb_votes,
    tmdb_rating,
    tmdb_popularity,
    jw_rating,
    jw_rating_pct,
    genre,
    sort_mode
FROM master_raw;

-- Verify
SELECT COUNT(*) FROM titles_clean;
SELECT * FROM titles_clean LIMIT 5;


-- ============================================================
-- STEP 3: Add content rating tier (derived column)
-- Categorizes each title into quality buckets based on IMDB.
-- Great for Power BI slicers and category-based filtering.
-- ============================================================
ALTER TABLE titles_clean ADD COLUMN IF NOT EXISTS rating_tier TEXT;

UPDATE titles_clean
SET rating_tier = CASE
    WHEN imdb_rating >= 8.0 THEN 'Excellent (8+)'
    WHEN imdb_rating >= 7.0 THEN 'Good (7-8)'
    WHEN imdb_rating >= 6.0 THEN 'Average (6-7)'
    WHEN imdb_rating >= 5.0 THEN 'Below Average (5-6)'
    WHEN imdb_rating IS NOT NULL THEN 'Poor (<5)'
    ELSE 'Not Rated'
END;

-- Check distribution
SELECT rating_tier, COUNT(*) AS count
FROM titles_clean
GROUP BY rating_tier
ORDER BY count DESC;


-- ============================================================
-- STEP 4: Add era / decade column
-- ============================================================
ALTER TABLE titles_clean ADD COLUMN IF NOT EXISTS decade TEXT;

UPDATE titles_clean
SET decade = CASE
    WHEN release_year < 1980 THEN 'Pre-1980'
    WHEN release_year < 1990 THEN '1980s'
    WHEN release_year < 2000 THEN '1990s'
    WHEN release_year < 2010 THEN '2000s'
    WHEN release_year < 2020 THEN '2010s'
    ELSE '2020s'
END;

SELECT decade, COUNT(*) FROM titles_clean GROUP BY decade ORDER BY decade;


-- ============================================================
-- STEP 5: Build a Date dimension table
-- ============================================================
DROP TABLE IF EXISTS dim_year;
CREATE TABLE dim_year AS
SELECT DISTINCT
    release_year          AS year,
    CASE
        WHEN release_year < 1980 THEN 'Pre-1980'
        WHEN release_year < 1990 THEN '1980s'
        WHEN release_year < 2000 THEN '1990s'
        WHEN release_year < 2010 THEN '2000s'
        WHEN release_year < 2020 THEN '2010s'
        ELSE '2020s'
    END                   AS decade,
    CASE
        WHEN release_year >= 2015 THEN 'Recent'
        WHEN release_year >= 2000 THEN 'Modern'
        ELSE 'Classic'
    END                   AS era
FROM titles_clean
ORDER BY year;

SELECT * FROM dim_year LIMIT 10;


-- ============================================================
-- STEP 6: Explode genres — one row per title × genre
-- This is the genre_raw table already does this, so we clean
-- and standardize it into a proper genre bridge table.
-- ============================================================
DROP TABLE IF EXISTS genre_bridge;
CREATE TABLE genre_bridge AS
SELECT
    title,
    type,
    release_year,
    TRIM(genre)  AS genre,
    imdb_rating,
    tmdb_rating,
    jw_rating_pct
FROM genre_raw
ORDER BY title, genre;

SELECT COUNT(*) AS total_genre_rows FROM genre_bridge;
SELECT DISTINCT genre FROM genre_bridge ORDER BY genre;


-- ============================================================
-- STEP 7: Reporting view — genre summary
-- ============================================================
CREATE OR REPLACE VIEW vw_genre_summary AS
SELECT
    genre,
    type,
    COUNT(DISTINCT title)          AS title_count,
    ROUND(AVG(imdb_rating)::NUMERIC, 2)   AS avg_imdb,
    ROUND(AVG(tmdb_rating)::NUMERIC, 2)   AS avg_tmdb,
    ROUND(AVG(jw_rating_pct)::NUMERIC, 2) AS avg_jw_pct
FROM genre_bridge
GROUP BY genre, type
ORDER BY title_count DESC;

SELECT * FROM vw_genre_summary;


-- ============================================================
-- STEP 8: Reporting view — year-over-year content growth
-- ============================================================
CREATE OR REPLACE VIEW vw_yearly_content AS
SELECT
    release_year,
    type,
    COUNT(*)                              AS title_count,
    ROUND(AVG(imdb_rating)::NUMERIC, 2)   AS avg_imdb,
    ROUND(AVG(runtime)::NUMERIC, 0)       AS avg_runtime_min
FROM titles_clean
WHERE release_year >= 2000
GROUP BY release_year, type
ORDER BY release_year, type;

SELECT * FROM vw_yearly_content ORDER BY release_year DESC LIMIT 10;


-- ============================================================
-- STEP 9: Reporting view — rating tier breakdown
-- ============================================================
CREATE OR REPLACE VIEW vw_rating_tiers AS
SELECT
    type,
    rating_tier,
    decade,
    COUNT(*)                            AS title_count,
    ROUND(AVG(imdb_rating)::NUMERIC, 2) AS avg_imdb,
    ROUND(AVG(imdb_votes)::NUMERIC, 0)  AS avg_votes
FROM titles_clean
GROUP BY type, rating_tier, decade
ORDER BY type, avg_imdb DESC;

SELECT * FROM vw_rating_tiers LIMIT 15;


-- ============================================================
-- STEP 10: Reporting view — top titles (for a "Top 20" table visual)
-- ============================================================
CREATE OR REPLACE VIEW vw_top_titles AS
SELECT
    title,
    type,
    release_year,
    genre,
    imdb_rating,
    imdb_votes,
    tmdb_rating,
    jw_rating_pct,
    rating_tier,
    decade,
    RANK() OVER (PARTITION BY type ORDER BY imdb_rating DESC, imdb_votes DESC) AS rank_by_type
FROM titles_clean
WHERE imdb_rating IS NOT NULL;

SELECT * FROM vw_top_titles WHERE rank_by_type <= 10 ORDER BY type, rank_by_type;


-- ============================================================
-- STEP 11: Reporting view — sort mode analysis
-- How does content perform depending on how Netflix surfaces it?
-- ============================================================
CREATE OR REPLACE VIEW vw_sort_mode_performance AS
SELECT
    sort_mode,
    type,
    COUNT(*)                              AS title_count,
    ROUND(AVG(imdb_rating)::NUMERIC, 2)   AS avg_imdb,
    ROUND(AVG(jw_rating_pct)::NUMERIC, 2) AS avg_jw_pct,
    ROUND(AVG(tmdb_popularity)::NUMERIC, 2) AS avg_tmdb_popularity
FROM titles_clean
WHERE sort_mode IS NOT NULL AND sort_mode != 'UNKNOWN'
GROUP BY sort_mode, type
ORDER BY avg_imdb DESC;

SELECT * FROM vw_sort_mode_performance;


-- ============================================================
-- STEP 12: Final check — what Power BI will connect to
-- ============================================================
SELECT 'titles_clean'       AS table_name, COUNT(*) AS rows FROM titles_clean
UNION ALL
SELECT 'genre_bridge',       COUNT(*) FROM genre_bridge
UNION ALL
SELECT 'dim_year',           COUNT(*) FROM dim_year;

-- Power BI connects to:
--   titles_clean          (main fact table)
--   genre_bridge          (for genre-level breakdowns)
--   dim_year              (for time slicers)
--   vw_genre_summary      (aggregated genre view)
--   vw_yearly_content     (year-over-year trend)
--   vw_top_titles         (leaderboard visual)
-- ============================================================
-- Done. Open 03_powerbi_guide.md for the dashboard steps.
-- ============================================================
