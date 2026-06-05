# Data Map — Yogurt Study Only

> Rough draft: what each table contains, what one row looks like, and what each column means.

---

## Group A: Yogurt Study

### `00_sample_ids_yogurt.csv` (102 rows, 4 columns)

One row: `pid_25, baseline, unchanged_diet, UNCH001`

| Column | Meaning |
|---|---|
| `pid` | Participant ID — unique person identifier (e.g. `pid_25`) |
| `time_point` | When the sample was taken: `baseline` or `after_antibiotic` |
| `arm` | Experimental group: `yogurt` (ate yogurt) or `unchanged_diet` (control) |
| `sample_id` | Unique sample code (e.g. `UNCH001`) — used to link to lab results |

This is the **sample registry**. It tells you which participant contributed which sample, at what time point, and which group they were in. The `sample_id` is the key to joining with the other tables.

---

### `01_participant_metadata_yogurt.csv` (52 rows, 7 columns)

One row: `pid_01, unchanged_diet, 2, no hormonal birth control, 28, "grade 10-12, not matriculated", female`

| Column | Meaning |
|---|---|
| `pid` | Participant ID — matches the same `pid` in the sample registry |
| `arm` | Same experimental group as above |
| `days_since_last_sex` | Days since last sexual activity (a vaginal microbiome confounder) |
| `birth_control` | Type of hormonal birth control used (or `no hormonal birth control`) |
| `age` | Age in years |
| `education` | Education level (self-reported) |
| `sex` | All `female` — study inclusion criterion |

One row per **participant**. This describes the people in the study — their demographics and lifestyle factors that might affect the vaginal microbiome.

---

### `02_qpcr_results_yogurt.csv` (102 rows, 4 columns)

One row: `UNCH092, 3093064.2, 0, 26.84`

| Column | Meaning |
|---|---|
| `sample_id` | Links to the sample registry |
| `qpcr_bacteria` | Total bacterial load (qPCR quantification, in some unit of DNA/abundance) |
| `qpcr_crispatus` | Abundance of *Lactobacillus crispatus* — a "good" vaginal bacterium |
| `qpcr_iners` | Abundance of *Lactobacillus iners* — another *Lactobacillus* species |

qPCR = a lab technique that measures how much of a specific DNA target is present. Higher numbers = more of that bacterium. One row per sample.

---

### `03_luminex_results_yogurt.csv` (1020 rows, 4 columns)

One row: `UNCH092, IL-1a, 5.85, within limits`

| Column | Meaning |
|---|---|
| `sample_id` | Links to the sample registry |
| `cytokine` | Name of the immune signaling protein measured (e.g. `IL-1a`, `IL-10`, `TNFa`) |
| `conc` | Concentration of that cytokine in the sample |
| `limits` | Whether the measurement was `within limits` (reliable) or `out of range` (below/above what the assay can measure) |

**Long format** — each row is one cytokine measurement for one sample. So one `sample_id` appears many times (once per cytokine). The 10 cytokines measured are: IL-1a, IL-1b, IL-6, IL-8, IL-10, TNFa, IP-10, MIG, IFN-Y, MIP-3a — all involved in inflammation and immune response.

---

## Relationships

```
00_sample_ids_yogurt.csv  ──pid──▶  01_participant_metadata_yogurt.csv
      │ sample_id
      ├──▶  02_qpcr_results_yogurt.csv
      └──▶  03_luminex_results_yogurt.csv
```

**How to join them:**
- `sample_ids` ↔ `participant_metadata`: join on `pid`
- `sample_ids` ↔ `qpcr_results`: join on `sample_id`
- `sample_ids` ↔ `luminex_results`: join on `sample_id`

---

## Exploratory Data Analysis — Deep Dive

> All plots saved as `.png` files in the workspace root.

---

### 1. Missing Data

**None.** Zero missing values across all four tables. Every field is complete.

---

### 2. Study Design

- **51 participants**: 25 unchanged_diet (control), 26 yogurt
- **102 samples**: every participant contributed *exactly* 2 samples (baseline + after_antibiotic)
- Balanced: 25×2 = 50 samples in control, 26×2 = 52 in yogurt

---

### 3. Participant Metadata (confounders)

**Age:** Range 24–37, median 31, very symmetric. No red flags.

**Days since last sex:** Range 1–48, median 5, mean 8.5. Right-skewed (6 people reported 1 day, 5 people > 20 days). This is a known confounder for vaginal microbiome studies — worth checking if extreme values associate with outliers in qPCR.

**Birth control:** Almost perfectly split — 25 Depoprovera, 26 none. No imbalance by arm.

**Education:** 4 levels, well-distributed. Nothing suspicious.

**Sex:** All 51 entries are "female" — consistent with inclusion criteria but a useless column otherwise (no variance).

---

### 4. qPCR: Bacterial Load — Deep Dive (with Iterations)

#### Distributions & Skew

Total bacterial load (`qpcr_bacteria`) is **massively right-skewed**:
- Min: 4,252 — Median: 2,236,996 — Mean: 9,351,185 — Max: **126,400,280**
- The mean is 4× the median, which tells you the tail is pulling hard
- Top sample (YOG078) is 30× the median and 13× the 3rd quartile — a genuine extreme

**Plot iteration sequence:**

**V1** (`plot_qpcr_v1.png`): Raw histogram — completely useless. One giant bar at x≈0 with a few tiny bars you can barely see. Classic "all data crammed into the first bin" problem.

**V2** (`plot_qpcr_v2.png`): Log10 x-axis — *now* we see the shape. Bimodal-ish: a peak around 10⁴–10⁵ and another broader peak around 10⁶–10⁷ with a long tail stretching to 10⁸. This suggests two subpopulations of samples (low vs high bacterial load).

**V3** (`plot_qpcr_v3.png`): Faceted by arm × time_point on log scale. All 4 panels show similar shape, but the after_antibiotic panels have fewer samples in the very low range and more in the mid-to-high range.

**V3b** (`plot_qpcr_v3b.png`): Density overlay — same story but easier to compare. The after_antibiotic distributions are shifted slightly right (higher bacterial load) compared to baseline.

#### Zero-inflation in *Lactobacillus* species

| Species | Zeros (%) | Max value | Notes |
|---------|-----------|-----------|-------|
| *L. crispatus* | **64 / 102 (64.7%)** | 6,572,278 | Two-thirds of samples have zero crispatus — it's either absent or dominant |
| *L. iners* | 8 / 102 (7.8%) | 3,854,097 | Nearly ubiquitous, but highly variable |
| Both = 0 | 8 / 102 (7.8%) | — | These are the "no Lactobacillus" samples |

crispatus is a binary-or-burst variable — either zero or very abundant. iners is almost always present but spans 4 orders of magnitude.

#### Bacterial Composition — Plot Iteration (Versions 4 → 8)

**V4** (`plot_qpcr_v4.png`): Scatter plot — *L. crispatus* vs *L. iners* on log-log axes. Points cluster along the axes (one or the other is zero), with a few points near the 1:1 line. No obvious arm effect.

**V5** (`plot_qpcr_v5.png`): Stacked bar chart — 100% composition per sample. 4 panels (arm × time_point). Already shows the pattern: baseline panels are mostly "mixed" (blue+red+green), after_antibiotic panels have more crispatus- or iners-dominated samples. But the sample ordering is random, making patterns hard to see.

**V6** (`plot_qpcr_v6.png`): Same stacked bars, but **samples sorted by dominance type** within each panel. Now the pattern jumps out: the after_antibiotic panels have clear blocks of pure green (crispatus) and pure red (iners) at the left, transitioning to mixed samples. Baseline panels are mostly mixed with a bit of "no Lactobacillus" at the right.

**V7** (`plot_qpcr_v7.png`): Added category labels and dashed boundary lines. Crispatus count: barely any at baseline, but 4+6 = 10 after antibiotics across both arms. Iners count: 0 at baseline, 11+13 = **24** after antibiotics.

**V8 — Final** (`plot_qpcr_v8_final.png`): Polished with the key finding in the subtitle:

> **At baseline, zero samples are crispatus- or iners-dominant.** After antibiotics, roughly half become dominated by a single *Lactobacillus* species — mostly *L. iners* (24 samples) and some *L. crispatus* (10).

| Dominance type | Baseline | After antibiotic |
|---|---|---|
| Crispatus-dominant | 0 | 10 |
| Iners-dominant | 0 | 24 |
| Mixed Lactobacillus | 43 | 17 |
| No Lactobacillus | 8 | 0 |

This is a real biological finding: **antibiotics disrupt the vaginal microbiome, and *Lactobacillus* species (especially *iners*) rebound competitively.** The yogurt vs control difference looks subtle — yogurt arm had 7 "no Lactobacillus" at baseline vs control's 1, and slightly more crispatus after antibiotics (6 vs 4). But the main story is antibiotic-driven dominance, not yogurt.

---

### 5. Luminex: Cytokines — A Data Quality Story

#### The "out of range" problem

The Luminex data has a serious measurement quality issue. 498 of 1020 measurements (48.8% — exactly 49%) are flagged as "out of range" (OOR).

| Cytokine | % out of range | Interpretation |
|----------|---------------|----------------|
| IL-10 | 100.0% | **All measurements are unreliable** |
| IFN-Y | 99.0% | Essentially all unreliable |
| TNFa | 98.0% | Essentially all unreliable |
| IL-6 | 75.5% | Most unreliable |
| IL-1b | 72.5% | Most unreliable |
| MIP-3a | 23.5% | Some reliable |
| MIG | 12.7% | Mostly reliable |
| IL-1a | 0.0% | All reliable |
| IL-8 | 3.9% | Almost all reliable |
| IP-10 | 2.9% | Almost all reliable |

**5 of 10 cytokines are essentially unanalyzable** — the assay couldn't detect them in most samples (likely below detection limit). This means those 5 cytokines are effectively constants (all at the same floor value) and carry zero information.

**Plot iteration:**

**V1** (`plot_luminex_v1.png`): Raw boxplot — completely useless. MIG maxes at 25,000 while most cytokines sit below 10. The y-axis is dominated by 2 cytokines.

**V2** (`plot_luminex_v2.png`): Log10 y-axis — each cytokine now visible. Red dots (out-of-range) cluster at the bottom of each boxplot, confirming they're detection-limit floor values.

**V3** (`plot_luminex_v3.png`): Only the 5 "reliable" cytokines (IL-1a, IL-8, IP-10, MIG, MIP-3a), faceted by arm. Red dots still present but sparse. IL-1a looks slightly elevated in the yogurt arm. MIG and IP-10 have enormous spread (3–4 orders of magnitude).

**V4** (`plot_luminex_v4.png`): Tile/heatmap of mean concentration by arm (within-limits only). Simple visual — IL-1a and MIG appear higher in the yogurt arm; IP-10 is higher in control.

#### The concentration ranges of the reliable 5:

| Cytokine | Median | Range | Spread |
|----------|--------|-------|-------|
| IL-1a | 9.1 | 1.9–80.4 | 40× |
| IL-8 | 25.2 | 0.16–2500 | 15,800× |
| IP-10 | 100 | 0.31–5000 | 16,000× |
| MIG | 373 | 1.5–25,000 | 16,000× |
| MIP-3a | 29.4 | 5.2–343 | 66× |

IL-8, IP-10, and MIG have enormous dynamic range (4 orders of magnitude) — typical for chemokines that spike during inflammation. IL-1a and MIP-3a are more constrained.

---

### 6. Key Findings Summary

1. **No missing data anywhere** — clean dataset, ready for analysis.

2. **qPCR is the richest assay**: bacterial load spans 4 orders of magnitude, and the antibiotic-driven shift to *Lactobacillus* dominance is the strongest signal in the data.

3. **L. crispatus is nearly binary**: present in only 35% of samples, but when present, it often dominates (up to 99% of total bacteria). *L. iners* is more consistently present (92% of samples) but also more variable.

4. **Antibiotics, not yogurt, drive the composition shift**: both arms shift from "mixed" at baseline to "dominant" after antibiotics. The yogurt effect, if any, is subtle — possibly more crispatus recovery.

5. **Half the Luminex data is unusable**: 5 of 10 cytokines are >70% out-of-range. The reliable 5 (IL-1a, IL-8, IP-10, MIG, MIP-3a) still have good data worth modeling.

6. **Potential confounder**: `days_since_last_sex` ranges from 1 to 48 days (5 outliers > 20). Worth checking if those extreme values are also qPCR extremes.

---

### Plots Generated

| File | Description |
|------|-------------|
| `plot_qpcr_v1.png` | Histogram of total bacteria (raw scale — useless) |
| `plot_qpcr_v2.png` | Histogram of total bacteria (log scale) |
| `plot_qpcr_v3.png` | Histogram faceted by arm × time_point (log scale) |
| `plot_qpcr_v3b.png` | Density overlay (log scale) |
| `plot_qpcr_v4.png` | Scatter: L. crispatus vs L. iners |
| `plot_qpcr_v5.png` | Stacked bars: composition per sample |
| `plot_qpcr_v6.png` | Stacked bars sorted by dominance |
| `plot_qpcr_v7.png` | Stacked bars + category labels |
| `plot_qpcr_v8_final.png` | FINAL: polished with key finding annotation |
| `plot_luminex_v1.png` | Cytokine boxplot (raw scale) |
| `plot_luminex_v2.png` | Cytokine boxplot (log scale) |
| `plot_luminex_v3.png` | Reliable cytokines only, by arm |
| `plot_luminex_v4.png` | Heatmap of mean concentration by arm |
