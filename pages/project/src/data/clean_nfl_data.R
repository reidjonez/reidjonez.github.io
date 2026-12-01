################################################################
# Script Name: clean_nfl_data.R
# Author: Reid Jones
# GitHub: reidjonez
# Date Created: 2026-11-30
#
# Purpose: This script downloads 2025 NFL weekly player stats
# and 2025 rosters with {nflreadr}, saves both raw data sets as
# .rds files, keeps regular season games and the variables
# needed for the project, flags rookies, and saves the cleaned
# data.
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

# Download 2025 rosters (used to identify rookies)
rosters_raw <- load_rosters(seasons = 2025)

# Save raw data for reproducibility
saveRDS(
  object = player_stats_raw,
  file = here("pages", "project", "data", "player_stats_2025_raw.rds")
)

saveRDS(
  object = rosters_raw,
  file = here("pages", "project", "data", "rosters_2025_raw.rds")
)

################################################################################
# Clean data

# IDs of players whose rookie season was 2025
rookie_ids <- rosters_raw |>
  filter(rookie_year == 2025) |>
  distinct(gsis_id) |>
  pull(var = gsis_id)

# Keep regular season games, flag rookies, and keep needed columns
player_stats_clean <- player_stats_raw |>
  filter(season_type == "REG") |>
  rename(any_of(c(team = "recent_team"))) |>
  mutate(is_rookie = player_id %in% rookie_ids) |>
  select(any_of(c(
    "player_id",
    "player_display_name",
    "position",
    "team",
    "season",
    "week",
    "passing_yards",
    "rushing_yards",
    "receiving_yards",
    "fantasy_points_ppr",
    "is_rookie"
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
