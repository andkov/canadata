rm(list = ls(all.names = TRUE)) # Clear the memory of variables from previous run.
cat("\014") # Clear the console
cat("Working directory: ", getwd()) # Must be set to Project Directory

# ---- load-packages -----------------------------------------------------------
library(dplyr)
library(DBI)
library(RSQLite)

# ---- declare-globals ---------------------------------------------------------
database_path <- "./data-private/derived/main-database.sqlite"

# ---- load-data ---------------------------------------------------------------
# Database reads are deferred until the configured validation report confirms
# the current output identity and CACHE-manifest fingerprint.

# ---- inspect-data-0 ----------------------------------------------------------
# Document source provenance and table schemas from approved evidence.

# ---- inspect-data-1 ----------------------------------------------------------
# Confirm table grains and period coverage after the data handoff is verified.

# ---- inspect-data-2 ----------------------------------------------------------
# Inspect illustrative aggregate records; this dataset has no person-level rows.
