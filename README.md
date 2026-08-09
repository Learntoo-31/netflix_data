# 🎬 Netflix Titles Data Analysis Project

An end-to-end data analysis project covering data cleaning (Python), SQL transformation and modeling (PostgreSQL), and an interactive dashboard (Power BI) — built on a real Netflix titles dataset.

## Pipeline

```
netflix_genre_titles.csv   ─┐
netflix_master_titles.csv  ─┼─► 01_python_cleaning.ipynb ─► clean_output/ CSVs
netflix_sort_titles.csv    ─┘              │
                                           ▼
                              02_sql_transform.sql (PostgreSQL)
                                           │
                              titles_clean + genre_bridge + dim_year + views
                                           │
                                           ▼
                              03_powerbi_guide.md ─► 4-page Power BI Dashboard
```

## Files

| File | Layer | Purpose |
|---|---|---|
| `netflix_genre_titles.csv` | Raw | 24,598 rows — one row per title × genre |
| `netflix_master_titles.csv` | Raw | 7,301 rows — one row per title |
| `netflix_sort_titles.csv` | Raw | 5,896 rows — title + sort_mode |
| `01_python_cleaning.ipynb` | Python | Clean all 3 files, EDA charts, save CSVs |
| `02_sql_transform.sql` | SQL | Load → model → 6 reporting views |
| `03_powerbi_guide.md` | Power BI | Step-by-step 4-page dashboard guide |
| `04_insights.md` | Analysis | Key findings and business insights |
| `clean_output/` | Output | 3 cleaned CSVs + 10 analysis charts |

## Tech Stack

`Python 3` · `pandas` · `matplotlib` · `seaborn` · `PostgreSQL` · `Power BI Desktop`

## Key Findings

- **7,294 unique titles** — 56% Movies, 44% Shows
- **Shows rate 0.72 IMDB points higher** than movies on average (6.94 vs 6.22)
- **Comedy is #1 genre by volume** but Documentary/Drama lead on quality scores
- **2022 was the peak year** for Netflix catalog content
- **Average movie runtime: 102 min** | Average show episode: 42 min
- **Strong IMDB–TMDB correlation** — both rating systems agree on quality

## Dashboard Pages

1. **Overview** — KPI cards, Movies vs Shows split, top genres, rating tier breakdown
2. **Ratings & Quality** — IMDB by genre, scatter plot, top titles leaderboard
3. **Content Trends** — Titles/year, avg rating over time, decade breakdown
4. **Genre Explorer** — Genre × Type matrix, bubble chart, JustWatch popularity

## SQL Concepts Demonstrated

- Window function: `RANK() OVER (PARTITION BY type ORDER BY imdb_rating DESC)`
- Derived columns via `CASE WHEN` (rating_tier, decade, era)
- Multiple reporting `VIEW`s for clean BI consumption
- Date dimension table pattern
- Genre bridge table for Many-to-Many relationship modeling

## How to Run

1. Open `01_python_cleaning.ipynb` in Jupyter/Colab → Run All
2. Load CSVs from `clean_output/` into PostgreSQL using pgAdmin Import
3. Run `02_sql_transform.sql` step-by-step in pgAdmin
4. Follow `03_powerbi_guide.md` to build the Power BI dashboard

## Resume Bullet

> "Built an end-to-end Netflix content analysis pipeline (Python, PostgreSQL, Power BI) across 3 related datasets; applied SQL window functions and genre bridge tables; identified that Netflix shows outperform movies by 0.72 IMDB points and that Comedy dominates volume while Documentary leads quality."

## Author

**[Your Name]** · [LinkedIn](#) · [GitHub](#)
