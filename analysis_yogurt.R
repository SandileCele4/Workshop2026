# Yogurt Study — Full Analysis
# Save this, open in RStudio, and run it anytime to re-create everything.

# ---- 0. Load data ----
ids   <- read.csv("data/group_a_yogurt/00_sample_ids_yogurt.csv")
meta  <- read.csv("data/group_a_yogurt/01_participant_metadata_yogurt.csv")
qpcr  <- read.csv("data/group_a_yogurt/02_qpcr_results_yogurt.csv")
lum   <- read.csv("data/group_a_yogurt/03_luminex_results_yogurt.csv")

library(ggplot2)
library(dplyr)

# ---- 1. Basic checks ----
# No missing data
colSums(is.na(ids))
colSums(is.na(meta))
colSums(is.na(qpcr))
colSums(is.na(lum))

# Sample counts
table(ids$arm, ids$time_point)

# Participant counts
table(meta$arm)

# ---- 2. Participant metadata ----
summary(meta$age)
summary(meta$days_since_last_sex)
table(meta$birth_control)
table(meta$education)

# ---- 3. qPCR distributions ----
summary(qpcr$qpcr_bacteria)
summary(qpcr$qpcr_crispatus)
summary(qpcr$qpcr_iners)

# Zero-inflation
sum(qpcr$qpcr_crispatus == 0) / nrow(qpcr) * 100  # 64.7%
sum(qpcr$qpcr_iners == 0) / nrow(qpcr) * 100       # 7.8%

# ---- 4. Merge data for plotting ----
d <- merge(qpcr, ids, by = "sample_id")
d <- merge(d, meta, by = c("pid", "arm"))

# ---- 5. Bacterial composition (stacked bars) ----
d <- d |>
  mutate(
    prop_crispatus = qpcr_crispatus / qpcr_bacteria * 100,
    prop_iners     = qpcr_iners / qpcr_bacteria * 100,
    prop_other     = 100 - prop_crispatus - prop_iners,
    lacto_type = case_when(
      prop_crispatus > 50 ~ "Crispatus-dominant",
      prop_iners > 50     ~ "Iners-dominant",
      prop_crispatus + prop_iners > 0 ~ "Mixed Lactobacillus",
      TRUE ~ "No Lactobacillus"
    )
  )

# Sort samples by dominance within each facet group
d <- d |>
  mutate(sort_grp = case_when(
    lacto_type == "Crispatus-dominant" ~ "1",
    lacto_type == "Iners-dominant"     ~ "2",
    lacto_type == "Mixed Lactobacillus" ~ "3",
    TRUE ~ "4"
  )) |>
  mutate(within_grp = ifelse(lacto_type == "Crispatus-dominant",
    100 - prop_crispatus,
    ifelse(lacto_type == "Iners-dominant",
      100 - prop_iners,
      qpcr_crispatus + qpcr_iners
    )
  ), .by = c(arm, time_point)) |>
  arrange(arm, time_point, sort_grp, desc(within_grp)) |>
  mutate(sample_num = row_number())

# Reshape to long format for stacked bars
d_long <- d |>
  select(sample_num, sample_id, arm, time_point, lacto_type,
         prop_crispatus, prop_iners, prop_other) |>
  tidyr::pivot_longer(cols = c(prop_crispatus, prop_iners, prop_other),
    names_to = "species", values_to = "percent") |>
  mutate(species = gsub("prop_", "prop.", species) |>
    factor(levels = c("prop.crispatus", "prop.iners", "prop.other")))

# Category boundaries
boundaries <- d |>
  group_by(arm, time_point, sort_grp) |>
  summarise(start = min(sample_num), end = max(sample_num), .groups = "drop") |>
  group_by(arm, time_point) |>
  mutate(next_start = lead(start)) |>
  filter(!is.na(next_start)) |>
  mutate(boundary = (end + next_start) / 2 + 0.5)

# ---- 6. FINAL PLOT: Bacterial composition ----
ggplot(d_long, aes(x = sample_num, y = percent, fill = species)) +
  geom_col(width = 1) +
  geom_vline(data = boundaries, aes(xintercept = boundary),
    linetype = "dashed", color = "gray40", linewidth = 0.5, alpha = 0.6) +
  facet_grid(arm ~ time_point, scales = "free_x", space = "free") +
  scale_fill_manual(
    values = c("prop.crispatus" = "#4DAF4A",
               "prop.iners"     = "#E41A1C",
               "prop.other"    = "#377EB8"),
    labels = c("L. crispatus", "L. iners", "Other bacteria")) +
  labs(title = "Lactobacillus Dominance Shifts After Antibiotics",
    x = "Samples (sorted by dominance within each panel)",
    y = "% of total bacteria",
    fill = "") +
  theme_minimal() +
  theme(axis.text.x = element_blank(),
    axis.ticks.x = element_blank(),
    panel.spacing = unit(0.3, "lines"),
    strip.text = element_text(size = 10, face = "bold"),
    legend.position = "bottom")

ggsave("plot_bacterial_composition.png", width = 12, height = 5.5)

# ---- 7. Luminex: check out-of-range rates ----
table(lum$limits)
prop.table(table(lum$limits))

# By cytokine
aggregate(limits ~ cytokine, data = lum, FUN = function(x) mean(x == "out of range"))

# ---- 8. Reliable cytokines only ----
keep <- c("IL-1a", "IL-8", "IP-10", "MIG", "MIP-3a")
lum_good <- merge(lum, ids, by = "sample_id")
lum_good <- lum_good[lum_good$cytokine %in% keep, ]
lum_good$oor <- lum_good$limits == "out of range"

ggplot(lum_good, aes(x = arm, y = conc, fill = arm)) +
  geom_boxplot(alpha = 0.6, outlier.color = NA) +
  geom_jitter(aes(color = oor), width = 0.15, alpha = 0.5, size = 1.5) +
  scale_y_log10(labels = scales::label_comma()) +
  scale_color_manual(values = c("TRUE" = "red", "FALSE" = "black")) +
  facet_wrap(~ cytokine, scales = "free_y", ncol = 3) +
  labs(title = "Cytokines Worth Measuring (by Arm)",
    x = "", y = "Concentration (log10)") +
  theme_minimal() +
  theme(legend.position = "bottom")

ggsave("plot_cytokines.png", width = 9, height = 6)

cat("Done! Plots saved to workspace root.\n")
