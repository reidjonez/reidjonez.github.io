################################################################
# Script Name: clean_nfl_data.R
# Author: Reid Jones
# GitHub: reidjonez
# Date Created: 2026-11-30
#
# Purpose: This script downloads 2025 NFL weekly player stats
# with {nflreadr}, saves the raw data as an .rds file, keeps
# regular season games and the variables needed for the
# project, and saves the cleaned data.
#
################################################################

################################################################
# Note: When sourcing script files, if you do not want objects
# available in this script, use the source() function along with
# the local = TRUE argument. By default, source() will make
# objects available in the current environment.

################################################################################
# Load necessary libraries/source any functions

library(here)
library(dplyr)
library(nflreadr)

################################################################################
# Download and save raw data

# Download 2025 weekly player stats
player_stats_raw <- load_player_stats(seasons = 2025)

# Save raw data for reproducibility
saveRDS(
  object = player_stats_raw,
  file = here("pages", "project", "data", "player_stats_2025_raw.rds")
)

################################################################################
# Clean data

# Keep regular season games and the columns needed for the project
player_stats_clean <- player_stats_raw |>
  filter(season_type == "REG") |>
  rename(any_of(c(team = "recent_team"))) |>
  select(any_of(c(
    "player_display_name",
    "position",
    "team",
    "season",
    "week",
    "passing_yards",
    "rushing_yards",
    "receiving_yards",
    "fantasy_points_ppr"
  )))

################################################################################
# Save cleaned data

# Create the cleaned data folder if it does not exist
dir.create(
  path = here("pages", "project", "data", "cleaned"),
  showWarnings = FALSE
)

saveRDS(
  object = player_stats_clean,
  file = here("pages", "project", "data", "cleaned", "player_stats_2025_clean.rds")
)

################################################################################
# End of script
