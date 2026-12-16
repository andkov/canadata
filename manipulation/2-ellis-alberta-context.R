rm(list = ls(all.names = TRUE))
cat("\014")
cat("Working directory: ", getwd(), "\n")

# ---- setup -------------------------------------------------------------------
local({
  # ---- declare-globals -------------------------------------------------------
  settings <- config::get("alberta_context")
  db_path <- config::get("database")$income_support$main

  # ---- load-data -------------------------------------------------------------
  read_series <- function(source, vector, unit, scale, expected_periods) {
    if (!identical(unname(tools::md5sum(source$snapshot_path)), source$source_md5)) {
      stop("Run Ferry first: missing or unverified snapshot ", source$snapshot_path)
    }
    csv <- unz(source$snapshot_path, source$csv_member, open = "rt")
    on.exit(close(csv))
    raw <- utils::read.csv(csv, colClasses = "character", na.strings = NULL)
    series <- raw[which(raw$VECTOR == vector & raw$REF_DATE >= source$first_period &
      raw$REF_DATE <= source$last_period), ]
    series <- series[order(series$REF_DATE), ]

    # ---- validate ------------------------------------------------------------
    stopifnot(
      identical(series$REF_DATE, expected_periods),
      all(series$GEO == "Alberta"), all(series$UOM == unit),
      all(series$SCALAR_FACTOR == scale), all(series$STATUS == ""),
      all(series$SYMBOL == ""), all(series$TERMINATED == ""),
      all(grepl("^[0-9]+$", series$VALUE))
    )
    series
  }

  # ---- tweak-data ------------------------------------------------------------
  gdp_years <- seq.int(as.integer(settings$gdp$first_period), as.integer(settings$gdp$last_period))
  quarters <- format(seq(as.Date(settings$population$first_period),
    as.Date(settings$population$last_period), by = "quarter"))
  gdp <- read_series(settings$gdp, "v62788314", "Dollars", "millions", as.character(gdp_years))
  population <- read_series(settings$population, "v15", "Persons", "units", quarters)
  stopifnot(all(gdp$Prices == "Chained (2017) dollars"),
    all(gdp$Estimates == "Gross domestic product at market prices"))
  panels <- list(
    alberta_real_gdp_annual = data.frame(
      year = gdp_years, real_gdp_millions_2017_cad = as.integer(gdp$VALUE)
    ),
    alberta_population_quarterly = data.frame(
      quarter_start = quarters, population_persons = as.integer(population$VALUE)
    )
  )
  stopifnot(all(panels$alberta_real_gdp_annual$real_gdp_millions_2017_cad > 0L),
    all(panels$alberta_population_quarterly$population_persons > 0L))

  # ---- save-to-disk ----------------------------------------------------------
  if (!dir.exists(dirname(db_path))) dir.create(dirname(db_path), recursive = TRUE)
  db <- DBI::dbConnect(RSQLite::SQLite(), db_path)
  on.exit(DBI::dbDisconnect(db))
  DBI::dbWithTransaction(db, {
    for (table in names(panels)) {
      panel <- panels[[table]]
      key <- names(panel)[1L]
      DBI::dbWriteTable(db, table, panel, overwrite = TRUE)
      DBI::dbExecute(db, paste0("CREATE UNIQUE INDEX ", table, "_key ON ", table, " (", key, ")"))
      stopifnot(identical(DBI::dbGetQuery(db, paste("SELECT * FROM", table, "ORDER BY", key)), panel))
    }
    DBI::dbWriteTable(db, "alberta_context_build", DBI::dbGetQuery(db,
      "SELECT lower(hex(randomblob(16))) AS build_id,
        strftime('%Y-%m-%dT%H:%M:%SZ', 'now') AS built_at_utc, ? AS gdp_source_md5,
        ? AS population_source_md5",
      params = list(settings$gdp$source_md5, settings$population$source_md5)), overwrite = TRUE)
  })
  message("Wrote ", nrow(gdp), " GDP years and ", nrow(population), " population quarters to ", db_path)
})
