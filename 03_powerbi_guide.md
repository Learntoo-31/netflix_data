# Layer 3: Power BI — Netflix Dashboard Guide

Pipeline so far:
`3 raw CSVs` → `01_python_cleaning.ipynb` (cleaned) → `02_sql_transform.sql` (modeled) → **Power BI (this guide)**

---

## Step 1: Connect Power BI to PostgreSQL

1. Open **Power BI Desktop** → **Home → Get Data → More → PostgreSQL database**
2. Enter **Server:** `localhost` and **Database:** your database name → click **OK**
3. Choose **Import** mode
4. In the Navigator, tick these 6 objects:
   - `titles_clean`
   - `genre_bridge`
   - `dim_year`
   - `vw_genre_summary`
   - `vw_yearly_content`
   - `vw_top_titles`
5. Click **Transform Data** (not Load yet)

---

## Step 2: Power Query Cleanup

In the **Power Query Editor**, do this for each table:

**titles_clean:**
- `release_year` → change type to **Whole Number**
- `imdb_rating`, `tmdb_rating`, `jw_rating_pct` → **Decimal Number**
- `imdb_votes`, `runtime` → **Whole Number**
- `title`, `type`, `genre`, `rating_tier`, `decade` → **Text**

**genre_bridge:**
- Same numeric types as above
- `genre` → **Text**

**dim_year:**
- `year` → **Whole Number**
- `decade`, `era` → **Text**

**Rename queries** in the right-side Properties pane:
- `vw_genre_summary` → `GenreSummary`
- `vw_yearly_content` → `YearlyContent`
- `vw_top_titles` → `TopTitles`

Click **Close & Apply**

---

## Step 3: Build the Data Model

Switch to **Model view** (left sidebar diagram icon).

Create these relationships by dragging:

| From | To | On Column |
|---|---|---|
| `titles_clean[release_year]` | `dim_year[year]` | release_year |
| `genre_bridge[title]` | `titles_clean[title]` | title |

Set both as:
- Cardinality: **Many to one**
- Cross filter direction: **Single**

---

## Step 4: Write DAX Measures

In **Report view** → Fields pane → right-click `titles_clean` → **New measure**. Add these one by one:

```dax
Total Titles =
COUNTROWS(titles_clean)
```

```dax
Total Movies =
CALCULATE(
    COUNTROWS(titles_clean),
    titles_clean[type] = "Movie"
)
```

```dax
Total Shows =
CALCULATE(
    COUNTROWS(titles_clean),
    titles_clean[type] = "Show"
)
```

```dax
Avg IMDB Rating =
AVERAGE(titles_clean[imdb_rating])
```

```dax
Avg IMDB Movies =
CALCULATE(
    AVERAGE(titles_clean[imdb_rating]),
    titles_clean[type] = "Movie"
)
```

```dax
Avg IMDB Shows =
CALCULATE(
    AVERAGE(titles_clean[imdb_rating]),
    titles_clean[type] = "Show"
)
```

```dax
Avg Runtime (Min) =
AVERAGE(titles_clean[runtime])
```

```dax
Titles Last 5 Years =
CALCULATE(
    COUNTROWS(titles_clean),
    titles_clean[release_year] >= 2020
)
```

```dax
% Excellent Rated =
DIVIDE(
    CALCULATE(COUNTROWS(titles_clean), titles_clean[rating_tier] = "Excellent (8+)"),
    COUNTROWS(titles_clean),
    0
)
```

---

## Step 5: Build Page 1 — Overview Dashboard

**Page name:** rename the tab at the bottom to `Overview`

| Visual | Type | Fields |
|---|---|---|
| Total Titles | **Card** | `Total Titles` measure |
| Total Movies | **Card** | `Total Movies` measure |
| Total Shows | **Card** | `Total Shows` measure |
| Avg IMDB Rating | **Card** | `Avg IMDB Rating` measure |
| Movies vs Shows | **Donut chart** | Legend: `type`, Values: `Total Titles` |
| Rating Tier Breakdown | **Stacked bar** | X: `Total Titles`, Y: `rating_tier`, Legend: `type` |
| Top Genres (count) | **Bar chart** | X: `title_count` from GenreSummary, Y: `genre` — sort descending |
| Year slicer | **Slicer** | `dim_year[decade]` |
| Type slicer | **Slicer** | `titles_clean[type]` |

**Layout tip:** Put the 4 KPI cards in a row across the top. Donut + rating tier bar side by side in the middle. Genre bar full width at the bottom.

---

## Step 6: Build Page 2 — Ratings & Quality

**Page name:** `Ratings & Quality`

| Visual | Type | Fields |
|---|---|---|
| Avg IMDB by Genre | **Horizontal bar** | Y: `genre` from GenreSummary, X: `avg_imdb` — sort desc |
| IMDB vs TMDB scatter | **Scatter chart** | X: `imdb_rating`, Y: `tmdb_rating`, Details: `title`, Legend: `type` |
| Rating tier donut | **Donut chart** | Legend: `rating_tier`, Values: `Total Titles` |
| % Excellent Rated | **Card** | `% Excellent Rated` — format as percentage |
| Top 20 Titles table | **Table** | From `TopTitles`: `title`, `type`, `genre`, `imdb_rating`, `imdb_votes`, `rating_tier` — filter rank_by_type ≤ 10 |
| Genre slicer | **Slicer** | `genre_bridge[genre]` |

---

## Step 7: Build Page 3 — Trends Over Time

**Page name:** `Content Trends`

| Visual | Type | Fields |
|---|---|---|
| Titles per year | **Line chart** | X: `release_year` from YearlyContent, Y: `title_count`, Legend: `type` |
| Avg IMDB per year | **Line chart** | X: `release_year`, Y: `avg_imdb`, Legend: `type` |
| Avg runtime per year | **Line chart** | X: `release_year`, Y: `avg_runtime_min` |
| Decade breakdown | **Clustered column** | X: `decade` from dim_year, Y: `Total Titles`, Legend: `type` |
| Year range slicer | **Slicer → Between** | `dim_year[year]` |

---

## Step 8: Build Page 4 — Genre Deep Dive

**Page name:** `Genre Explorer`

| Visual | Type | Fields |
|---|---|---|
| Genre × Type matrix | **Matrix** | Rows: `genre`, Columns: `type`, Values: `Total Titles` |
| Top genre bubble | **Bubble/Scatter** | X: `avg_imdb`, Y: `title_count`, Size: `avg_jw_pct` from GenreSummary, Details: `genre` |
| Genre avg JW rating | **Bar chart** | X: `genre`, Y: `avg_jw_pct` from GenreSummary |
| Genre slicer | **Slicer** | `genre_bridge[genre]` — multi-select |
| Type slicer | **Slicer** | `titles_clean[type]` |

---

## Step 9: Formatting Pass

Do this across all 4 pages:

1. **Canvas background:** Format → Canvas background → pick a dark navy (#0d1117) or clean white — be consistent across all pages
2. **One color for Movies** (e.g. #E50914 — Netflix red), **one for Shows** (e.g. #221F1F or steel blue) — apply in every visual that splits by type
3. **Title every visual** — click the visual → Format → General → Title → turn On, type a clear label
4. **Turn off unnecessary axes** on cards and donut charts
5. **Add a page title text box** at the top of each page (Insert → Text box): "Overview", "Ratings & Quality" etc.
6. **Sync slicers** across pages: View → Sync Slicers → tick all pages for the Type and Decade slicers so one selection filters everything

---

## Step 10: Publish for Portfolio

1. **File → Export → Export to PDF** — attach to job applications
2. **Screenshot each page** at full resolution for your GitHub README
3. **File → Publish → Publish to Power BI** (free account at powerbi.microsoft.com) → get a shareable link
   - Paste the link in your GitHub README and LinkedIn post
   - Recruiters can interact with the live dashboard directly — this is the strongest portfolio signal

---

## What to Say in an Interview

Be ready to explain:
- Why there are **3 separate SQL views** (genre_bridge for genre-level, titles_clean as fact, dim_year for time) instead of one big flat table
- What the **RANK() OVER (PARTITION BY type ...)** in vw_top_titles does
- Why **genre_bridge is a Many-to-One** relationship with titles_clean (one title can have many genres)
- What `DIVIDE()` does in DAX and why you use it instead of plain division (handles divide-by-zero safely)
- What the **rating_tier** column represents as a business decision (quality segmentation for content strategy)
