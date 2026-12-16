rm(list = ls(all.names = TRUE))
cat("\014")
cat("Working directory: ", getwd(), "\n")

# ---- setup -------------------------------------------------------------------
# ---- declare-globals ---------------------------------------------------------
sources <- c(list(caseload = config::get("income_support")), config::get("alberta_context"))

# ---- load-data ---------------------------------------------------------------
stage_snapshot <- function(settings) {
  snapshot <- settings$snapshot_path

  if (!file.exists(snapshot)) {
    if (!dir.exists(dirname(snapshot))) {
      dir.create(dirname(snapshot), recursive = TRUE)
    }
    candidate <- tempfile(".ferry-", tmpdir = dirname(snapshot))
    on.exit(unlink(candidate))
    status <- utils::download.file(settings$source_url, candidate, mode = "wb")
    if (status != 0L) stop("Download failed for ", settings$source_url, ": ", status)
  } else {
    candidate <- snapshot
  }

  # ---- validate --------------------------------------------------------------
  if (!identical(unname(tools::md5sum(candidate)), settings$source_md5)) {
    stop("Snapshot does not match the pinned release: ", snapshot)
  }

  # ---- save-to-disk ----------------------------------------------------------
  if (candidate != snapshot && !file.copy(candidate, snapshot, overwrite = FALSE)) {
    stop("Could not stage the Income Support snapshot: ", snapshot)
  }
  message("Verified staged file: ", snapshot, " (", file.size(snapshot), " bytes)")
}

invisible(lapply(sources, stage_snapshot))
