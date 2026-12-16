rm(list = ls(all.names = TRUE))
cat("\014")
cat("Working directory: ", getwd(), "\n")

# ---- setup -------------------------------------------------------------------
local({
  # ---- declare-globals -------------------------------------------------------
  settings <- config::get("income_support")
  db_path <- config::get("database")$income_support$main
  group_names <- c(
    bfe_cases = "BFE - Total",
    etw_working_cases = "ETW - Working Total",
    etw_available_cases = "ETW - Not Working (Available for Work) Total",
    etw_unavailable_cases = "ETW - Not Working (Unavailable for Work) Total"
  )
  output <- "alberta_income_support_monthly"

  # ---- load-data -------------------------------------------------------------
  if (!identical(unname(tools::md5sum(settings$snapshot_path)), settings$source_md5)) {
    stop("Run Ferry first: the staged CSV is missing or does not match the pinned release.")
  }
  raw <- utils::read.csv(
    settings$snapshot_path, skip = 2L, header = FALSE, colClasses = "character",
    na.strings = NULL, col.names = c("date", "geography", "measure_type", "measure", "value")
  )

  # ---- tweak-data ------------------------------------------------------------
  early <- raw$measure_type == "Total Caseload" & raw$measure == "Total Caseload"
  later <- raw$measure_type == "Client Type Level"
  selected <- raw[early | later, ]
  selected$series <- ifelse(selected$measure_type == "Total Caseload" |
    selected$measure == "Client Caseload Total", "total_cases",
    names(group_names)[match(selected$measure, group_names)])
  month_number <- match(substr(selected$date, 4L, 6L), month.abb)
  values <- trimws(selected$value)
  stopifnot(
    all(selected$geography == "Alberta"), !anyNA(selected$series),
    all(grepl("^[0-9]{2}-[A-Za-z]{3}$", selected$date)), !anyNA(month_number),
    all(grepl("^([0-9]+|[0-9]{1,3}(,[0-9]{3})+)$", values))
  )
  selected$month <- sprintf("20%s-%02d-01", substr(selected$date, 1L, 2L), month_number)
  selected$cases <- as.integer(gsub(",", "", values, fixed = TRUE))
  months <- format(seq(as.Date(settings$first_month), as.Date(settings$last_month), by = "month"))
  modern <- months >= settings$first_client_type_month
  panel <- data.frame(month = months)

  # ---- validate --------------------------------------------------------------
  stopifnot(!anyNA(selected$cases), !anyDuplicated(selected[c("month", "series")]))
  for (series in c("total_cases", names(group_names))) {
    rows <- selected[selected$series == series, ]
    expected <- if (series == "total_cases") months else months[modern]
    if (!setequal(rows$month, expected)) stop("Unexpected month coverage for ", series)
    panel[[series]] <- rows$cases[match(months, rows$month)]
  }
  expected_total_type <- ifelse(
    months < settings$first_client_type_month, "Total Caseload", "Client Type Level"
  )
  totals <- selected[selected$series == "total_cases", ]
  stopifnot(
    identical(totals$measure_type[match(months, totals$month)], expected_total_type),
    all(rowSums(panel[modern, names(group_names)]) == panel$total_cases[modern])
  )

  # ---- save-to-disk ----------------------------------------------------------
  if (!dir.exists(dirname(db_path))) dir.create(dirname(db_path), recursive = TRUE)
  db <- DBI::dbConnect(RSQLite::SQLite(), db_path)
  on.exit(DBI::dbDisconnect(db))
  DBI::dbWithTransaction(db, {
    DBI::dbWriteTable(db, output, panel, overwrite = TRUE)
    DBI::dbExecute(db, paste("CREATE UNIQUE INDEX", paste0(output, "_month"),
      "ON", output, "(month)"))
    DBI::dbWriteTable(db, paste0(output, "_build"), DBI::dbGetQuery(db,
      "SELECT lower(hex(randomblob(16))) AS build_id,
        strftime('%Y-%m-%dT%H:%M:%SZ', 'now') AS built_at_utc, ? AS source_md5",
      params = list(settings$source_md5)), overwrite = TRUE)
    stopifnot(identical(DBI::dbGetQuery(db, paste("SELECT * FROM", output, "ORDER BY month")), panel))
  })
  message("Wrote ", nrow(panel), " months to ", db_path, ": ", output)
})
