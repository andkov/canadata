rm(list = ls(all.names = TRUE)) # Clear the memory of variables from previous run.
cat("\014") # Clear the console
cat("Working directory: ", getwd()) # Must be set to Project Directory

# ---- load-packages -----------------------------------------------------------
library(dplyr)
library(ggplot2)
library(tidyr)

# ---- load-sources ------------------------------------------------------------
source("scripts/graphing/graph-presets.R")

# ---- declare-globals ---------------------------------------------------------
database_path <- "data-private/derived/main-database.sqlite"
caseload_source <- "data-private/raw/income-support-caseload-2026-06.csv"
caseload_md5 <- "821b8a77db00f78deef0308efd139204"
local_root <- "analysis/income-support-ab"
prints_folder <- file.path(local_root, "prints")
for (folder in c(prints_folder, file.path(local_root, "data-local"))) {
  if (!dir.exists(folder)) dir.create(folder)
}
client_types <- c(
  bfe_cases = "Barriers to Full Employment",
  etw_working_cases = "Expected to Work: working",
  etw_available_cases = "Expected to Work: available",
  etw_unavailable_cases = "Expected to Work: unavailable"
)
comparison_base <- 2006L
profile_month <- as.Date("2026-06-01")
example_year <- 2025L
months_per_year <- 12L
quarters_per_year <- 4L
residents_unit <- 1000L

# ---- declare-functions -------------------------------------------------------
read_provisional_tables <- function(path) {
  if (!file.exists(path)) stop("Missing local SQLite input: ", path)
  con <- DBI::dbConnect(RSQLite::SQLite(), path, flags = RSQLite::SQLITE_RO)
  on.exit(DBI::dbDisconnect(con))
  list(
    caseload = DBI::dbReadTable(con, "alberta_income_support_monthly"),
    gdp = DBI::dbReadTable(con, "alberta_real_gdp_annual"),
    population = DBI::dbReadTable(con, "alberta_population_quarterly")
  )
}

show_graph <- function(graph, filename) {
  print(graph)
  ggsave(file.path(prints_folder, filename), graph, width = 8.5, height = 5.5, dpi = 300)
}

# ---- load-data ---------------------------------------------------------------
ds_provisional <- read_provisional_tables(database_path)
ds_caseload <- ds_provisional$caseload |>
  mutate(month = as.Date(month)) |>
  arrange(month)
ds_gdp <- ds_provisional$gdp |> arrange(year)
ds_population <- ds_provisional$population |>
  mutate(quarter_start = as.Date(quarter_start)) |>
  arrange(quarter_start)

if (!file.exists(caseload_source) ||
    !identical(unname(tools::md5sum(caseload_source)), caseload_md5)) {
  stop("The pinned Alberta caseload CSV is missing or differs from the documented release.")
}
ds_source <- read.csv(
  caseload_source, skip = 2L, header = FALSE, colClasses = "character",
  col.names = c("date", "geography", "breakdown", "category", "value")
)

# ---- data-context-tables -----------------------------------------------------
cat("Output out1: Data sources and period keys\n")
ds_grain <- tibble(
  measure = c("Household caseload", "Real GDP", "Population"),
  key = c("Month", "Year", "Quarter start"),
  rows = c(nrow(ds_caseload), nrow(ds_gdp), nrow(ds_population)),
  unique_periods = c(n_distinct(ds_caseload$month), n_distinct(ds_gdp$year),
    n_distinct(ds_population$quarter_start))
)
stopifnot(
  all(ds_grain$rows > 0L), all(ds_grain$rows == ds_grain$unique_periods),
  !anyNA(ds_caseload$month), !anyNA(ds_gdp$year), !anyNA(ds_population$quarter_start),
  all(format(ds_caseload$month, "%d") == "01"),
  all(format(ds_population$quarter_start, "%m-%d") %in% c("01-01", "04-01", "07-01", "10-01")),
  all(ds_caseload$total_cases > 0), all(ds_gdp$real_gdp_millions_2017_cad > 0),
  all(ds_population$population_persons > 0)
)
print(as.data.frame(ds_grain), row.names = FALSE)

# ---- data-context-person -----------------------------------------------------
cat("Output out2: One reference period at each frequency\n")
print(ds_caseload |>
  filter(month == as.Date(sprintf("%d-07-01", example_year))) |>
  select(month, total_cases), row.names = FALSE)
print(ds_gdp |> filter(year == example_year), row.names = FALSE)
print(ds_population |>
  filter(quarter_start == as.Date(sprintf("%d-07-01", example_year))), row.names = FALSE)

# ---- data-context-distributions ----------------------------------------------
cat("Output out3: Range of observed values\n")
ranges <- rbind(
  `Monthly cases (households)` = range(ds_caseload$total_cases),
  `Annual real GDP (millions of chained 2017 CAD)` = range(ds_gdp$real_gdp_millions_2017_cad),
  `Quarterly population (persons)` = range(ds_population$population_persons)
)
colnames(ranges) <- c("Minimum", "Maximum")
print(ranges)

# ---- g1-data-prep ------------------------------------------------------------
ds_monthly <- ds_caseload |>
  mutate(across(all_of(names(client_types)), as.numeric))

# ---- g1 ----------------------------------------------------------------------
g1_caseload <- ggplot(ds_monthly, aes(month, total_cases)) +
  geom_line(colour = abcol[["magenta"]], linewidth = 0.8) +
  scale_y_continuous(labels = scales::label_comma()) +
  labs(title = "Graph g1: Alberta Income Support caseload", x = NULL,
    y = "Households receiving Income Support") +
  theme_minimal()
show_graph(g1_caseload, "g1_caseload.png")

# ---- g11 ---------------------------------------------------------------------
ds_client_type <- ds_monthly |>
  pivot_longer(all_of(names(client_types)), names_to = "type", values_to = "cases",
    values_drop_na = TRUE) |>
  mutate(type = factor(client_types[type], levels = unname(client_types)))
g11_client_type <- ggplot(ds_client_type, aes(month, cases, colour = type)) +
  geom_line(linewidth = 1.2) +
  scale_colour_manual(
    values = setNames(unname(acru_colors_9[c("purple", "blue", "green", "brown")]),
      unname(client_types)),
    guide = "none"
  ) +
  facet_wrap(vars(type), ncol = 2) +
  expand_limits(y = 0) +
  scale_y_continuous(labels = scales::label_comma()) +
  labs(title = "Graph g11: Caseload by client type", x = NULL, y = "Households") +
  theme_minimal()
show_graph(g11_client_type, "g11_client_type.png")

# ---- g2-data-prep ------------------------------------------------------------
# A monthly stock is averaged, not summed; incomplete years are excluded.
ds_annual_cases <- ds_monthly |>
  mutate(year = as.integer(format(month, "%Y"))) |>
  summarise(months = n(), mean_cases = mean(total_cases), .by = year) |>
  filter(months == months_per_year)
ds_annual_population <- ds_population |>
  mutate(year = as.integer(format(quarter_start, "%Y"))) |>
  summarise(quarters = n(), mean_population = mean(population_persons), .by = year) |>
  filter(quarters == quarters_per_year)
ds_annual <- ds_annual_cases |>
  inner_join(ds_gdp, by = "year", relationship = "one-to-one") |>
  inner_join(ds_annual_population, by = "year", relationship = "one-to-one") |>
  arrange(year)
stopifnot(nrow(ds_annual) >= 2L, comparison_base %in% ds_annual$year,
  all(diff(ds_annual$year) == 1L))

indexed_series <- function(data, measures) {
  indexed <- data |>
    select(year, all_of(unname(measures))) |>
    pivot_longer(-year, names_to = "series", values_to = "value") |>
    mutate(index = 100 * value / value[year == comparison_base], .by = series) |>
    mutate(series = factor(series, levels = unname(measures), labels = names(measures)))
  stopifnot(!anyNA(indexed$series), all(is.finite(indexed$index)))
  indexed
}

plot_annual_index <- function(data, title) {
  ggplot(data, aes(year, index, colour = series, linetype = series)) +
    geom_hline(yintercept = 100, colour = "grey75") +
    geom_line(linewidth = 0.9) +
    scale_colour_manual(values = unname(abcol[c("magenta", "grey")])) +
    labs(title = title, x = NULL, y = paste0("Index (", comparison_base, " = 100)"),
      colour = NULL, linetype = NULL) +
    theme_minimal() +
    theme(legend.position = "bottom")
}

# ---- g2 ----------------------------------------------------------------------
ds_gdp_index <- indexed_series(ds_annual,
  c("Average monthly caseload" = "mean_cases", "Real GDP" = "real_gdp_millions_2017_cad"))
g2_gdp <- plot_annual_index(ds_gdp_index, "Graph g2: Income Support and real GDP")
show_graph(g2_gdp, "g2_gdp.png")

# ---- g21 ---------------------------------------------------------------------
ds_per_resident <- ds_annual |>
  mutate(
    cases_per_1000 = residents_unit * mean_cases / mean_population,
    gdp_per_resident = 1e6 * real_gdp_millions_2017_cad / mean_population
  ) |>
  indexed_series(c("Cases per 1,000 residents" = "cases_per_1000",
    "Real GDP per resident" = "gdp_per_resident"))
g21_population <- plot_annual_index(
  ds_per_resident, "Graph g21: Income Support and real GDP relative to population"
)
show_graph(g21_population, "g21_population.png")

# ---- g22-data-prep -----------------------------------------------------------
profile_date <- paste(format(profile_month, "%y"), month.abb[as.integer(format(profile_month, "%m"))],
  sep = "-")
ds_profile <- ds_source |>
  filter(date == profile_date, geography == "Alberta",
    breakdown %in% c("Average Age", "Client Gender", "Family Composition"),
    !category %in% c("All Ages Total", "All Gender Total", "All Types Total")) |>
  mutate(value = trimws(value))

ds_profile_total <- ds_monthly$total_cases[ds_monthly$month == profile_month]
stopifnot(
  length(ds_profile_total) == 1L, n_distinct(ds_profile$breakdown) == 3L,
  !anyDuplicated(ds_profile[c("breakdown", "category")]),
  all(grepl("^([0-9]+|[0-9]{1,3}(,[0-9]{3})+)$", ds_profile$value))
)
ds_profile <- ds_profile |>
  mutate(
    cases = as.integer(gsub(",", "", value, fixed = TRUE)),
    category = case_when(
      category %in% c("Age 18 - 19", "Age 20 - 24", "Age 25 - 29") ~ "Age 18-29",
      category %in% c("Age 30 - 34", "Age 35 - 39") ~ "Age 30-39",
      category %in% c("Age 40 - 44", "Age 45 - 49") ~ "Age 40-49",
      category %in% c("Age 50 - 54", "Age 55 - 59") ~ "Age 50-59",
      category %in% paste("Age", 60:64) ~ "Age 60-64",
      category == "Age 65 +" ~ "Age 65+",
      TRUE ~ sub(" Total$", "", category)
    ),
    breakdown = recode(breakdown, "Average Age" = "Age group")
  ) |>
  summarise(cases = sum(cases), .by = c(breakdown, category)) |>
  mutate(share = cases / ds_profile_total)
stopifnot(all((ds_profile |> summarise(total = sum(cases), .by = breakdown))$total ==
  ds_profile_total))

# ---- g22 ---------------------------------------------------------------------
ds_profile <- ds_profile |>
  mutate(
    breakdown = factor(breakdown, levels = c("Age group", "Client Gender", "Family Composition"),
      labels = c("Age group", "Client gender", "Family composition")),
    category = factor(category, levels = rev(unique(category)))
  )
g22_profile <- ggplot(ds_profile, aes(share, category)) +
  geom_col(fill = abcol[["grey"]], width = 0.65) +
  facet_grid(rows = vars(breakdown), scales = "free_y", space = "free_y", switch = "y") +
  geom_text(aes(label = scales::percent(share, accuracy = 0.1)), hjust = -0.15, size = 2.8) +
  scale_x_continuous(labels = scales::label_percent(), expand = expansion(mult = c(0, 0.15))) +
  labs(title = "Graph g22: Who is represented in the June 2026 caseload?",
    x = "Share of all Income Support cases", y = NULL) +
  theme_minimal() +
  theme(panel.grid.major.y = element_blank(), strip.placement = "outside")
show_graph(g22_profile, "g22_caseload_composition.png")
