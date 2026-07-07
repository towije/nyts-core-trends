# ------------------------------------------------------------------------------
# title NYTS yearly harmonized intermediate files
# Created by: Tomasz Jerzyński
# Date: 2026-06-01
# ------------------------------------------------------------------------------
rm(list = ls())
library(data.table)
# ------------------------------------------------------------------------------
# sessionInfo()
# ------------------------------------------------------------------------------
# eoh
# ------------------------------------------------------------------------------

root_dir <- getwd()
metadata_dir <- file.path(root_dir, "metadata")
raw_data_dir <- file.path(root_dir, "data", "raw")
intermediate_dir <- file.path(root_dir, "data", "intermediate")
dir.create(intermediate_dir, showWarnings = FALSE, recursive = TRUE)

crosswalk_version <- "v0.1.0"
crosswalk_dir <- file.path(metadata_dir, "harmonization", crosswalk_version)

`%||%` <- function(x, y) {
  if (is.null(x) || length(x) == 0L) y else x
}

slugify <- function(x) {
  x <- iconv(x, from = "", to = "ASCII//TRANSLIT", sub = "")
  x <- tolower(x)
  x <- gsub("[^a-z0-9]+", "_", x)
  x <- gsub("^_+|_+$", "", x)
  x
}

normalise_raw_value <- function(x) {
  if (inherits(x, "haven_labelled")) {
    x <- unclass(x)
  }

  if (is.factor(x)) {
    x <- as.character(x)
  }

  out <- as.character(x)
  out[is.na(x)] <- NA_character_
  out <- trimws(out)
  out <- sub("\\.0+$", "", out)
  out
}

deduplicate_qn_q_pairs <- function(vmap) {
  vmap[, raw_upper := toupper(raw_name)]
  vmap[, qn_pair := fifelse(grepl("^QN[0-9]", raw_upper), sub("^QN", "Q", raw_upper), raw_upper)]
  vmap[, source_rank := fifelse(grepl("^QN[0-9]", raw_upper), 1L, fifelse(grepl("^Q[0-9]", raw_upper), 2L, 3L))]
  vmap[, recode_rank := fifelse(is_recode == TRUE, 2L, 1L)]
  setorder(vmap, year, concept_id, qn_pair, recode_rank, source_rank, variable_order)
  vmap <- vmap[, .SD[1L], by = .(year, concept_id, qn_pair)]
  vmap[, c("raw_upper", "qn_pair", "source_rank", "recode_rank") := NULL]
  vmap[]
}

add_design_roles <- function(vmap) {
  vmap[, design_role := NA_character_]

  vmap[
    domain == "design",
    design_role := fcase(
      grepl("^(studntid|studentid|student_login_id|studentloginid|newid|artificial_id)$", name_lower), "student_id",
      grepl("^(finwgt|finalwgt|wt|wgt|weight|wtd|wtp|wt_analysis)$", name_lower), "weight",
      grepl("^(psu|psu2|v_psu)$", name_lower), "psu",
      grepl("^(stratum|stratum2|v_stratum|v_stratum2)$", name_lower), "stratum",
      grepl("^(schoolid|school_id)$", name_lower), "school_id",
      grepl("^year$", name_lower), "survey_year",
      default = name_lower
    )
  ]

  vmap[]
}

score_downgrade_sources <- function(vmap) {
  vmap[, source_text := tolower(paste(source_label %||% "", raw_name %||% ""))]
  vmap[, raw_lower := tolower(raw_name)]
  vmap[, downgrade_score := 0]
  vmap[, downgrade_reason := "fallback: earliest questionnaire order"]

  vmap[
    !is.na(concept_id) & concept_id != "",
    downgrade_score := downgrade_score +
      fifelse(grepl("^qn[0-9]", raw_lower), 30L, fifelse(grepl("^q[0-9]", raw_lower), 20L, 0L)) +
      fifelse(is_recode == TRUE, -40L, 10L)
  ]

  vmap[
    !is.na(concept_id) & concept_id != "" &
      grepl("brand|flavou?r|menthol|where|how (do|did|usually)|why|advert|ad |warning|package|coupon|price|refuse|proof of age|internet|store|school property|same room|car w/|live w/|closest friends|breathe|from someone|secondhand|exposed|marijuana|cannabis|thc", source_text),
    `:=`(
      downgrade_score = downgrade_score - 250L,
      downgrade_reason = "penalty: module/context wording, not the narrow construct"
    )
  ]

  vmap[
    measure == "ever_use" &
      grepl("ever (tried|used|smoked)|tried .*even|used .*even|smoked .*even|ever tried|ever use", source_text),
    `:=`(
      downgrade_score = downgrade_score + 180L,
      downgrade_reason = "direct lifetime ever-use item"
    )
  ]

  vmap[
    measure == "past_30_day_frequency" &
      grepl("past 30 days|p30d|30 days", source_text) &
      grepl("# days|number of days|how many days|days (smoke|smoked|use|used)", source_text),
    `:=`(
      downgrade_score = downgrade_score + 180L,
      downgrade_reason = "direct past-30-day frequency item"
    )
  ]

  vmap[
    measure == "age_first_use" &
      grepl("age|how old|first time|1st time|first tried|first smoked|first used", source_text),
    `:=`(
      downgrade_score = downgrade_score + 180L,
      downgrade_reason = "direct first-use age item"
    )
  ]

  vmap[
    measure == "quantity_per_use_day" &
      grepl("per day|each day|on the days", source_text),
    `:=`(
      downgrade_score = downgrade_score + 180L,
      downgrade_reason = "direct quantity-per-use-day item"
    )
  ]

  vmap[
    concept_id == "respondent__race_ethnicity",
    `:=`(
      downgrade_score = fcase(
        raw_lower %in% c("race_s", "race"), 1000,
        raw_lower %in% c("race_m", "mrace"), 900,
        grepl("^qn?4", raw_lower), 300,
        default = downgrade_score
      ),
      downgrade_reason = fcase(
        raw_lower %in% c("race_s", "race"), "preferred published single race/ethnicity recode",
        raw_lower %in% c("race_m", "mrace"), "fallback published multiple-race recode",
        grepl("^qn?4", raw_lower), "fallback raw race/ethnicity questionnaire item",
        default = downgrade_reason
      )
    )
  ]

  vmap[
    concept_id %in% c("respondent__age", "respondent__sex", "respondent__grade_school_level", "respondent_context_covariate"),
    `:=`(
      downgrade_score = downgrade_score +
        fifelse(grepl("^qn?[123]$", raw_lower), 300L, 0L) +
        fifelse(grepl("agegrp|schooltype", raw_lower), -120L, 0L),
      downgrade_reason = "preferred direct demographic questionnaire item"
    )
  ]

  vmap[, c("source_text", "raw_lower") := NULL]
  vmap[]
}

select_downgraded_sources <- function(vmap) {
  vmap <- add_design_roles(vmap)
  vmap <- score_downgrade_sources(vmap)

  concept_map <- vmap[!is.na(concept_id) & concept_id != ""]
  design_map <- vmap[is.na(concept_id) | concept_id == ""]

  selected_concepts <- concept_map[
    order(-downgrade_score, variable_order, raw_name),
    .SD[1L],
    by = .(year, concept_id)
  ]

  selected_design <- design_map[
    order(
      fifelse(name_lower %in% c("wt", "finwgt", "psu", "stratum", "studntid", "schoolid", "year"), 0L, 1L),
      variable_order,
      raw_name
    ),
    .SD[1L],
    by = .(year, design_role)
  ]

  selected <- rbindlist(list(selected_concepts, selected_design), use.names = TRUE, fill = TRUE)
  selected[, selected_source := TRUE]

  dropped <- fsetdiff(
    vmap,
    selected[, names(vmap), with = FALSE],
    all = TRUE
  )
  dropped[, selected_source := FALSE]

  selected_lookup <- selected[
    ,
    .(
      year,
      concept_id,
      design_role,
      selected_raw_name = raw_name,
      selected_source_label = source_label,
      selected_downgrade_score = downgrade_score,
      selected_downgrade_reason = downgrade_reason
    )
  ]

  dropped <- merge(
    dropped,
    selected_lookup,
    by = c("year", "concept_id", "design_role"),
    all.x = TRUE
  )

  list(selected = selected, dropped = dropped)
}

build_output_names <- function(vmap) {
  vmap[, base_name := fifelse(
    !is.na(concept_id) & concept_id != "",
    concept_id,
    fifelse(!is.na(design_role), paste0("design__", design_role), paste0("unmapped__", name_lower))
  )]

  vmap[, output_name := base_name]

  vmap[, output_name := make.unique(output_name, sep = "__dup")]
  vmap[]
}

map_values <- function(raw_vector, value_map) {
  raw <- normalise_raw_value(raw_vector)

  if (nrow(value_map) == 0L) {
    return(raw)
  }

  lookup <- value_map[!is.na(raw_value), .(raw_value, harmonized_value)]
  lookup[, raw_value_norm := normalise_raw_value(raw_value)]
  lookup <- lookup[!duplicated(raw_value_norm)]

  mapped <- lookup$harmonized_value[match(raw, lookup$raw_value_norm)]
  fifelse(is.na(raw), NA_character_, fifelse(is.na(mapped), raw, mapped))
}

variable_crosswalk <- fread(file.path(crosswalk_dir, "variable_crosswalk.csv"))
value_crosswalk <- fread(file.path(crosswalk_dir, "value_crosswalk.csv"))

variable_crosswalk <- variable_crosswalk[
  include_in_harmonized == TRUE &
    !(measure == "brand") &
    !(candidate_priority %in% c("low_open_text"))
]

years <- sort(unique(variable_crosswalk$year))

all_logs <- list()
all_availability <- list()
all_downgrade_logs <- list()

for (year in years) {
  target_year <- year
  raw_file <- file.path(raw_data_dir, sprintf("nyts_%s_raw.rds", target_year))
  if (!file.exists(raw_file)) {
    warning("Missing raw file for year ", target_year, ": ", raw_file)
    next
  }

  message("Harmonizing year: ", target_year)
  raw_dt <- as.data.table(readRDS(raw_file))
  raw_names <- names(raw_dt)

  vmap <- copy(variable_crosswalk[year == target_year & raw_name %in% raw_names])
  vmap <- deduplicate_qn_q_pairs(vmap)
  selected_sources <- select_downgraded_sources(vmap)
  vmap <- selected_sources$selected
  downgrade_log <- selected_sources$dropped
  vmap <- build_output_names(vmap)

  out <- data.table(
    nyts_survey_year = target_year,
    nyts_row_id = seq_len(nrow(raw_dt)),
    nyts_source_file = raw_file
  )

  raw_stats <- rbindlist(lapply(vmap$raw_name, function(x) {
    data.table(
      raw_name = x,
      n_raw_nonmissing = sum(!is.na(raw_dt[[x]])),
      n_raw_unique = uniqueN(raw_dt[[x]], na.rm = TRUE)
    )
  }))

  variable_log <- merge(
    vmap[
      ,
      .(
        crosswalk_version,
        year,
        raw_name,
        output_name,
        concept_id,
        domain,
        product_primary,
        measure,
        time_frame,
        source_label,
        is_recode,
        variable_status,
        include_in_harmonized,
        design_role,
        downgrade_score,
        downgrade_reason
      )
    ],
    raw_stats,
    by = "raw_name",
    all.x = TRUE
  )

  for (i in seq_len(nrow(vmap))) {
    year_i <- vmap$year[i]
    raw_name_i <- vmap$raw_name[i]
    concept_id_i <- vmap$concept_id[i]
    output_name <- vmap$output_name[i]

    value_map <- value_crosswalk[
      year == year_i &
        raw_name == raw_name_i &
        concept_id == concept_id_i
    ]

    out[, (output_name) := map_values(raw_dt[[raw_name_i]], value_map)]
  }

  availability <- vmap[
    ,
    .(
      crosswalk_version,
      year,
      output_name,
      concept_id,
      raw_name,
      available = TRUE,
      variable_status,
      source_label,
      downgrade_score,
      downgrade_reason
    )
  ]

  saveRDS(out, file.path(intermediate_dir, sprintf("nyts_%s_harmonized.rds", target_year)), compress = "xz")
  fwrite(variable_log, file.path(intermediate_dir, sprintf("nyts_%s_harmonized_variable_log.csv", target_year)))

  all_logs[[as.character(target_year)]] <- variable_log
  all_availability[[as.character(target_year)]] <- availability
  all_downgrade_logs[[as.character(target_year)]] <- downgrade_log
}

harmonized_log <- rbindlist(all_logs, use.names = TRUE, fill = TRUE)
harmonized_availability <- rbindlist(all_availability, use.names = TRUE, fill = TRUE)
downgrade_log <- rbindlist(all_downgrade_logs, use.names = TRUE, fill = TRUE)

concept_year_counts <- harmonized_availability[
  ,
  .(
    n_output_columns = .N,
    output_names = paste(output_name, collapse = " | "),
    raw_names = paste(raw_name, collapse = " | ")
  ),
  by = .(concept_id, year)
]

fwrite(harmonized_log, file.path(metadata_dir, "nyts_harmonized_yearly_log.csv"))
fwrite(harmonized_availability, file.path(metadata_dir, "nyts_harmonized_availability.csv"))
fwrite(concept_year_counts, file.path(metadata_dir, "nyts_harmonized_concept_year_counts.csv"))
fwrite(downgrade_log, file.path(metadata_dir, "nyts_harmonized_downgrade_log.csv"))

message("Wrote yearly harmonized RDS files to: ", intermediate_dir)
message("Wrote: ", file.path(metadata_dir, "nyts_harmonized_yearly_log.csv"))
message("Wrote: ", file.path(metadata_dir, "nyts_harmonized_availability.csv"))
message("Wrote: ", file.path(metadata_dir, "nyts_harmonized_concept_year_counts.csv"))
message("Wrote: ", file.path(metadata_dir, "nyts_harmonized_downgrade_log.csv"))
