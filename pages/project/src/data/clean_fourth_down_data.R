################################################################
# Script Name: clean_fourth_down_data.R
# Author: Reid Jones
# GitHub: reidjonez
# Date Created: 2026-12-15
#
# Purpose: This script reads the raw 4th down data saved in this
# repo, codes each play as a punt, field goal, or go for it,
# removes plays that are not real coaching decisions, and saves
# the cleaned data. If the raw file is missing, the script first
# downloads NFL play-by-play for the 2006 to 2025 seasons with
# {nflreadr}, keeps regular season 4th downs, and saves them as
# the raw .rds file.
#
# Note on raw data: full play-by-play has hundreds of columns
# and about a million plays, which is too large for the repo.
# The raw file keeps every regular season 4th down play with
# its original values for the columns this project uses.
#
################################################################

################################################################
# Note: When sourcing script files, if you do not want objects
# available in this script, use the source() function along with
# the local = TRUE argument. By default, source() will make
# objects available in the current environment.

################################################################
# Load necessary libraries/source any functions

library(here)
library(dplyr)
# {nflreadr} and {purrr} are only needed to download the raw data
# again, so they are called with :: in that step

################################################################
# Get raw 4th down plays (download only if needed)

# seasons covered by the project
project_seasons <- 2006:2025

# columns this project uses
raw_columns <- c(
  "game_id",
  "season",
  "week",
  "season_type",
  "posteam",
  "defteam",
  "qtr",
  "game_seconds_remaining",
  "yardline_100",
  "ydstogo",
  "down",
  "score_differential",
  "wp",
  "play_type",
  "fourth_down_converted",
  "fourth_down_failed",
  "touchdown",
  "td_team",
  "epa"
)

# where the raw 4th down plays are saved
raw_path <- here(
  "pages",
  "project",
  "data",
  "fourth_down_2006_2025_raw.rds"
)

# only download if the raw file is not already in the repo
if (!file.exists(raw_path)) {
  # load one season at a time so memory stays manageable,
  # keeping only regular season 4th downs and the needed columns
  project_seasons |>
    purrr::map(
      .f = \(one_season) {
        nflreadr::load_pbp(seasons = one_season) |>
          filter(
            season_type == "REG",
            down == 4
          ) |>
          select(all_of(raw_columns))
      }
    ) |>
    purrr::list_rbind() |>
    # save raw 4th down plays for reproducibility
    saveRDS(
      file = raw_path
    )
}

# read the raw 4th down plays
fourth_down_raw <- readRDS(file = raw_path)

################################################################
# Clean: keep real decisions and code each one

fourth_down_clean <- fourth_down_raw |>
  # keep punts, field goals, runs, and passes
  # (drops penalties with no play, kneels, spikes, missing types)
  filter(
    play_type %in% c("punt", "field_goal", "run", "pass")
  ) |>
  # drop spots where the choice is forced: games already decided
  # (win probability under 5% or over 95%) and trailing teams in
  # the final 2 minutes of the 4th quarter
  filter(
    wp >= 0.05,
    wp <= 0.95,
    !(qtr == 4 & game_seconds_remaining <= 120 & score_differential < 0)
  ) |>
  mutate(
    # use current team abbreviations (OAK to LV, SD to LAC, STL to LA)
    team = case_match(
      .x = posteam,
      "OAK" ~ "LV",
      "SD" ~ "LAC",
      "STL" ~ "LA",
      .default = posteam
    ),
    opponent = case_match(
      .x = defteam,
      "OAK" ~ "LV",
      "SD" ~ "LAC",
      "STL" ~ "LA",
      .default = defteam
    ),
    # code the coach's decision
    decision = case_when(
      play_type == "punt" ~ "Punt",
      play_type == "field_goal" ~ "Field goal",
      play_type %in% c("run", "pass") ~ "Go for it"
    ),
    decision = factor(
      x = decision,
      levels = c("Go for it", "Field goal", "Punt")
    ),
    # result when a team went for it
    go_result = case_when(
      decision != "Go for it" ~ NA_character_,
      touchdown == 1 & td_team == posteam ~ "Touchdown",
      fourth_down_converted == 1 ~ "Converted",
      .default = "Failed"
    ),
    # early and recent eras for before and after comparisons
    era = case_when(
      season <= 2010 ~ "2006 to 2010",
      season >= 2021 ~ "2021 to 2025",
      .default = NA_character_
    )
  ) |>
  select(
    game_id,
    season,
    week,
    team,
    opponent,
    qtr,
    game_seconds_remaining,
    yardline_100,
    ydstogo,
    score_differential,
    wp,
    decision,
    go_result,
    epa,
    era
  )

################################################################
# Save cleaned data

dir.create(
  path = here("pages", "project", "data", "cleaned"),
  showWarnings = FALSE
)

saveRDS(
  object = fourth_down_clean,
  file = here(
    "pages",
    "project",
    "data",
    "cleaned",
    "fourth_down_2006_2025_clean.rds"
  )
)

################################################################
# End of script
