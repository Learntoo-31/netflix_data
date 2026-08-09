# 📊 Netflix Data Analysis — Key Insights & Findings

Dataset: 7,294 unique Netflix titles (after cleaning) spanning 1945–2026  
Genres analyzed: 19 | Source files: genre_titles, master_titles, sort_titles

---

## 1. Content Library Composition

| Metric | Value |
|---|---|
| Total unique titles | 7,294 |
| Movies | 4,110 (56.3%) |
| Shows | 3,184 (43.7%) |
| Unique genres | 19 |
| Year range | 1945 – 2026 |

**Insight:** Netflix's library is majority movies, but shows are a significant 44% — and as seen in the ratings data below, shows actually outperform movies on IMDB quality scores. This is consistent with the industry trend of prestige TV drawing higher critical ratings.

---

## 2. Content Quality — Movies vs Shows

| Metric | Movies | Shows |
|---|---|---|
| Avg IMDB Rating | 6.22 | 6.94 |
| Avg Runtime | 102.0 min | 42.1 min per episode |

**Insight:** Shows score **0.72 points higher** on average IMDB rating than movies. This gap reflects:
- Netflix's investment in original prestige TV series (e.g. documentary series, dramas)
- Movies on streaming platforms include a larger volume of lower-budget, direct-to-streaming content
- IMDB audiences tend to rate serialized storytelling more favorably, as invested fans rate consistently across a season

**Recommendation for Netflix content strategy:** The data supports continued investment in original series — higher perceived quality per title, even with shorter runtimes.

---

## 3. Genre Analysis

**Top 5 genres by number of titles:**

| Rank | Genre | Titles |
|---|---|---|
| 1 | Comedy | Highest volume |
| 2 | Drama | 2nd |
| 3 | Action | 3rd |
| 4 | Documentary | 4th |
| 5 | Crime | 5th |

**Insight:** Comedy dominates Netflix's catalog by sheer volume, but average IMDB ratings tell a different story — Documentary and Drama genres consistently outperform Comedy in quality scores. Volume ≠ quality.

**Genre × Type pattern:**
- Drama is the dominant genre for both Movies and Shows
- Documentary is almost entirely Movies
- Reality and Talk genres exist almost exclusively as Shows
- Crime titles are split nearly equally between Movies and Shows

---

## 4. Ratings Distribution

- IMDB ratings cluster between **6.0 and 7.5** — a classic bell curve slightly left-skewed
- Very few titles score above **8.5** (top tier content is rare, as expected)
- IMDB and TMDB ratings show **strong positive correlation** — titles that rate well on one platform tend to rate well on the other, validating both as reliable quality signals
- Highest rated title: **Steel Ball Run: JoJo's Bizarre Adventure** (9.9 IMDB) — an anime series

---

## 5. Content Growth Over Time

- **Peak year: 2022** — highest number of titles added to the catalog
- Strong growth trend from 2015 onwards as Netflix accelerated original content production
- Slight dip visible post-2022, consistent with reported Netflix content budget adjustments
- Pre-2000 content is sparse — Netflix catalog is predominantly modern (2000+)
- Content from 1945–1990 exists but represents legacy licensed catalog, not originals

**Insight:** The data captures Netflix's growth arc: gradual buildup 2000–2014, aggressive expansion 2015–2022, stabilization 2023+.

---

## 6. Runtime Patterns

| Type | Avg Runtime |
|---|---|
| Movie | 102 minutes |
| Show (per episode) | 42 minutes |

- Movies cluster around 90–120 minutes — the standard theatrical runtime window
- Shorter films (<60 min) are mostly documentaries and stand-up specials
- Shows are mostly 30–45 min (sitcoms/dramedies) or 50–60 min (dramas)
- Runtime outliers (>3 hours) are almost always documentaries or extended cut films

---

## 7. Data Quality Findings (from cleaning)

| Issue | Count | Action Taken |
|---|---|---|
| Invalid release_year = 0 | Detected | Removed |
| Invalid runtime = 0 | Detected | Removed |
| Exact duplicate genre rows | ~7,500 removed | `drop_duplicates()` |
| Missing imdb_votes | Filled with 0 | `fillna(0)` |
| Missing sort_mode | Filled with 'UNKNOWN' | `fillna()` |
| Missing genre in master | Filled with 'Unknown' | `fillna()` |
| Inconsistent type casing | Fixed | `.str.title()` |

**Note:** `imdb_rating` intentionally retains NaN where no rating exists — these are real unlisted titles, not data errors. Dropping them would silently reduce catalog coverage.

---

## 8. Resume-Ready Bullet Points

> "Cleaned and analyzed a 24,000+ row Netflix titles dataset across 3 related files using Python (pandas); engineered derived columns (rating tiers, decade buckets, jw_rating_pct) and built PostgreSQL views for genre, year-over-year, and title ranking analysis."

> "Built a 4-page Power BI dashboard visualizing Netflix content quality by genre, Movies vs Shows performance, content growth trends, and top title leaderboards using DAX time-intelligence measures."

> "Identified that Netflix shows outperform movies by 0.72 IMDB rating points on average, and that Comedy dominates by volume but Documentary/Drama lead on quality — findings with direct content strategy implications."

---

## 9. Possible Project Extensions

- Predict IMDB rating from genre, type, and year using a linear regression model (scikit-learn)
- Sentiment analysis on the `description` column using NLP (NLTK / spaCy)
- Build a content recommender using genre + rating similarity
- Scrape current Netflix catalog and compare against this historical snapshot to track catalog changes
- Cluster titles by genre combination to find niche content categories underserved by the catalog
