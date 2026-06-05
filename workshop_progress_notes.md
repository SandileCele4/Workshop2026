# Workshop Progress Notes — Intro to R for Data Science with LLMs

> Last updated: June 2026

---

## 🧭 How this workspace is organized

```
Workshop2026/
├── notebooks/               # Quarto (.qmd) notebooks — one per module
│   ├── 00-hello-r.qmd       # First notebook — getting started
│   ├── 02-intro-to-r.qmd    # Module 2 — R basics
│   ├── 03-wrangling.qmd     # Module 3 — Data wrangling (in progress)
│   ├── 03-visualization.qmd # Original visualization notebook (not started)
│   ├── 04-wrangling.qmd     # Original wrangling notebook (not started)
│   ├── 04-visualization.qmd # Module 4 — Visualizing distributions (in progress)
│   ├── 05-modeling.qmd      # Module 5 — Modeling (not started)
│   ├── 06-table-one.qmd     # Module 6 — Table 1 (not started)
│   └── 06-figures-with-pvalues.qmd  # Module 6 — Figures with p-values (not started)
├── data/
│   ├── group_a_yogurt/      # Group A's yogurt study dataset (4 CSV files)
│   ├── group_b_menstruation/ # Group B's menstruation dataset (4 CSV files)
│   ├── instructional_dataset/ # Main dataset used across all modules (5 CSV files)
│   └── modeling/            # Extra dataset for the modeling module
├── group_project/
│   ├── README_session1.md   # Session 1: Get to know your data
│   ├── README_session2.md   # Session 2: Table 1 and comparisons
│   ├── README_session3.md   # Session 3: Present your findings
│   └── yogurt_data_dictionary.qmd  # Group A's data dictionary (✅ verified)
└── README.md                # Workshop setup instructions
```

---

## ✅ Module 2 — Intro to R and Quarto

**Status: Mostly complete**

### What we did

- Learned the basics of R as a calculator: `+`, `*`, `**`, `/`, `()`
- Loaded a CSV file with `read_csv()` and the `here` package:
  ```r
  table_02 <- read_csv(here("data/instructional_dataset/02_visit_clinical_measurements_UKZN_workshop_2023.csv"))
  ```
- Explored the dataset with `glimpse()` — saw column names, types, and first values
- Extracted a single column with `$`: `table_02$nugent_score`
- Computed the mean of CRP (a blood inflammation marker):
  ```r
  mean(table_02$crp_blood, na.rm = TRUE)
  ```
- Discovered there are **no missing CRP values** — `mean()` with and without `na.rm = TRUE` gave the same result
- Saved the mean to a variable: `crp_mean <- mean(table_02$crp_blood, na.rm = TRUE)`

### Key concepts covered

| Concept | What it means |
|---------|---------------|
| `library(tidyverse)` | Loads a collection of R packages for data science |
| `library(here)` | Makes file paths "portable" — they work no matter where your project is |
| `read_csv()` | Reads a CSV file into a **data frame** (a table of rows and columns) |
| `glimpse()` | A quick look at your data — like a compact preview |
| `$` | Pulls out one column from a data frame |
| `na.rm = TRUE` | Tells R to ignore missing values when calculating |
| `mean()` | Calculates the average |
| Chunks | Code blocks in Quarto that you can run individually |

---

## ✅ Module 3 — Data Wrangling

**Status: Partially complete (steps 1–3 done, 4–7 need filling in)**

### What we did

- Confirmed the dataset has **132 rows** — one row per visit per participant
- Confirmed there are **44 baseline visits** (filtering by `time_point == "baseline"`)
- Used `count(arm)` to see there are **two treatment arms**: placebo and treatment

### The pipeline so far

```r
# Step 1 — just peek at the data
head(table_02)

# Step 2 — filter to baseline only
table_02 |> filter(time_point == "baseline")

# Step 3 — select specific columns (NEEDS FIXING — currently missing the pipe)
table_02 |> 
  filter(time_point == "baseline") |> 
  select(pid, arm, ph, nugent_score, crp_blood)

# Step 4 — add a new column (not yet written)
# mutate(high_ph = if_else(ph >= 4.5, "yes", "no"))

# Step 5 — sort by pH (not yet written)
# arrange(desc(ph))

# Step 6 — save to a variable (not yet written)
# early_visit <- ...

# Step 7 — count by arm (not yet written)
# table_02 |> count(arm)
```

### Key concepts covered

| Concept | What it means |
|---------|---------------|
| `|>` | The **pipe operator** — pipes the data on the left into the function on the right |
| `filter()` | Keeps only rows that match a condition (like a WHERE clause in SQL) |
| `select()` | Picks specific columns (and drops the rest) |
| `mutate()` | Creates a new column based on existing ones |
| `arrange(desc())` | Sorts the data by a column, in descending order |
| `count()` | Counts how many rows are in each group |
| `if_else()` | Does one thing if a condition is true, another if false |

---

## ✅ Module 4 — Visualizing Distributions and Summaries

**Status: Partially complete (Plot 1 analysis done, code steps 2–7 scaffolded but empty)**

### What we did

- Analyzed the **jitter plot** (Plot 1) using the "mark, mark property, rows" framework:
  - **Mark**: A point (dot)
  - **Mark properties**: x = group (arm), y = pH value, colour = reinforces group
  - **Rows**: 132 points, one per observation
- Recognised that `geom_jitter()` is just `geom_point()` with sideways nudge to reduce overlap

### The framework for reading plots

For any visualization, ask three questions:

1. **What is the mark?** (point, bar, line, box…)
2. **What mark property comes from what column?** (x position, y position, colour, size, shape…)
3. **How many rows of data made each mark?** (one row per point? Summarised into one bar/box?)

### Scaffolded (empty) steps to come back to

| Step | What it does |
|------|--------------|
| Step 2 | `geom_boxplot()` — boxplots by arm |
| Step 3 | `geom_quasirandom()` — beeswarm plot (all points, no overlap) |
| Step 4 | `geom_violin()` — violin plot (density shape) |
| Step 5 | Summarise to mean ± SD per arm |
| Step 6 | Layered plot: raw points + summary on top |
| Step 7 | Faceted by measurement type |
| Reach | Polished faceted figure + density overlay |

---

## ✅ Group A — Yogurt Study (Group Project)

**Status: Data dictionary created and verified ✅**

### The dataset (4 CSV files, linked by IDs)

```
participant_metadata (one row per person)
        │
        ▼
sample_ids (one row per sample, ~2 per person)
        │
        ├──► qpcr_results (one row per sample — bacterial counts)
        │
        └──► luminex_results (10 rows per sample — cytokines)
```

### File 0: `00_sample_ids_yogurt.csv` — Who gave what, when

- **One row** = one biological sample from one participant at one time point
- Key columns: `pid` (participant ID), `time_point` (baseline / after_antibiotic), `arm` (yogurt / unchanged_diet), `sample_id` (lab identifier)

### File 1: `01_participant_metadata_yogurt.csv` — Demographics

- **One row** = one participant (51 total)
- Columns: `pid`, `arm`, `days_since_last_sex`, `birth_control` (Depoprovera / no hormonal), `age`, `education`, `sex`

### File 2: `02_qpcr_results_yogurt.csv` — Bacterial counts

- **One row** = one sample's qPCR measurements
- Columns: `sample_id`, `qpcr_bacteria` (total bacteria), `qpcr_crispatus` (L. crispatus), `qpcr_iners` (L. iners)
- Values of `0` mean "below detection limit," not literally zero

### File 3: `03_luminex_results_yogurt.csv` — Immune markers

- **One row** = one cytokine measurement for one sample (long format — 10 rows per sample)
- 10 cytokines measured: IL-1a, IL-1b, IL-6, IL-8, IL-10, TNFa, IP-10, MIG, IFN-Y, MIP-3a
- Columns: `sample_id`, `cytokine`, `conc` (pg/mL), `limits` (within limits / out of range)

### How we verified the code

Ran `quarto render group_project/yogurt_data_dictionary.qmd` — all 14 code chunks executed without errors, producing a 1.2 MB HTML file with embedded data.

---

## 📝 Tips for verifying code

1. **Run individual chunks** — click the green play button in RStudio/VS Code
2. **Render the whole file** — `quarto render filename.qmd` to catch everything at once
3. **Check for missing pipes (`|>`)** — a common mistake is writing `select(...)` or `filter(...)` without piping data into it
4. **Check column names** — a typo in a column name will cause an error
5. **Check `na.rm = TRUE`** — many functions need this to handle missing values
6. **Look at the output** — does the row count make sense? Are the values plausible?

---

## 📋 Session 3 presentation guide (Group project)

The final session asks each group to prepare a ~5 minute presentation answering:

1. What **biological question** did your group investigate?
2. Who are the **participants**? (Table 1 takeaways)
3. What did you **compare**, and what did you **find**?
4. Which **figure** most clearly tells the story?
5. What are the **limitations** of your analysis?
6. If you had **another week**, what would you do next?
7. What did you learn about **working with data** that you'll carry forward?

---

## 🔜 What's next / unfinished

- [ ] Module 3 wrangling: fill in steps 4–7 (mutate, arrange, save, count)
- [ ] Module 4 visualization: fill in code steps 2–7 (boxplot, quasirandom, violin, summary, layered plot, faceted)
- [ ] Module 4 Reach: polished faceted figure + density overlay
- [ ] Module 5: Modeling
- [ ] Module 6: Table 1 and Figures with p-values
- [ ] Group A analysis: pick a biological question, build figures, prepare presentation