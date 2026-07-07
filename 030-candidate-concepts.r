# ------------------------------------------------------------------------------
# title NYTS candidate concepts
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

`%||%` <- function(x, y) {
  if (is.null(x) || length(x) == 0L) y else x
}

has_pat <- function(x, pattern) {
  grepl(pattern, x, ignore.case = TRUE, perl = TRUE)
}

collapse_unique <- function(x) {
  x <- unique(x[!is.na(x) & x != ""])
  if (length(x) == 0L) NA_character_ else paste(x, collapse = " | ")
}

first_match <- function(conditions, values, default = NA_character_) {
  hit <- which(conditions)[1L]
  if (is.na(hit)) default else values[hit]
}

metadata <- fread(file.path(metadata_dir, "nyts_variable_metadata.csv"))
value_labels <- fread(file.path(metadata_dir, "nyts_value_labels.csv"))

label_summary <- value_labels[
  ,
  .(
    n_value_labels = .N,
    value_label_source = collapse_unique(label_source),
    value_label_preview = paste(head(paste0(raw_value, "=", raw_value_label), 12L), collapse = " || ")
  ),
  by = .(year, raw_name)
]

dt <- merge(metadata, label_summary, by = c("year", "raw_name"), all.x = TRUE)
dt[is.na(n_value_labels), n_value_labels := 0L]
dt[, has_value_labels := n_value_labels > 0L]
dt[, label_text := tolower(paste(raw_name, label, sep = " "))]

dt[, is_open_text := has_pat(raw_name, "_other$|_text$|other$") | has_pat(label_text, "\\(specify\\)|specified other|write-in|write in")]
dt[, is_recode := has_pat(label_text, "\\brecode\\b|the percentage of all students|percentage of all students")]
dt[, is_design := name_lower %in% c(
  "year", "psu", "psu2", "stratum", "stratum2", "v_stratum", "v_stratum2",
  "wt", "wtd", "wtp", "finwgt", "wt_analysis", "hsms", "schoolid", "studntid",
  "studentloginid", "newid", "artificial_id"
)]
dt[, is_demographic := has_pat(label_text, "how old are you|what is your sex|what grade|race or races|hispanic|latino|latina|ethnic|transgender|gender|sexual orientation|schooltype|race_eth|race/eth|agegrp")]

dt[, product_e_cigarette := has_pat(label_text, "e-cig|electronic cigarette|\\bvape\\b|vaping|vaped|e-liquid|e liquid|juul|vuse|puff bar|suorin|njoy")]
dt[, product_nicotine_pouch := has_pat(label_text, "nicotine pouch|nicotine pouches")]
dt[, product_oral_nicotine := has_pat(label_text, "oral nicotine")]
dt[, product_heated_tobacco := has_pat(label_text, "heated tobacco|heat-not-burn|heat not burn")]
dt[, product_cigarette := has_pat(label_text, "cigarette|cigt|cigt smk|smkg cigarette|smoked cigarette") & !product_e_cigarette]
dt[, product_cigar := has_pat(label_text, "cigar|cigarillo|little cigar")]
dt[, product_smokeless := has_pat(label_text, "smokeless|chew tobacco|chewing tobacco|snuff|\\bdip\\b")]
dt[, product_pipe := has_pat(label_text, "pipe tobacco|tobacco in a pipe|smoked tobacco from a pipe|pipes filled with tobacco|smoke pipes filled with tobacco")]
dt[, product_hookah := has_pat(label_text, "hookah|waterpipe|water pipe") & !product_pipe]
dt[, product_roll_your_own := has_pat(label_text, "roll-your-own|roll your own")]
dt[, product_snus := has_pat(label_text, "\\bsnus\\b")]
dt[, product_dissolvable := has_pat(label_text, "dissolvable")]
dt[, product_bidis := has_pat(label_text, "\\bbidis?\\b")]
dt[, product_any_tobacco := has_pat(label_text, "any tobacco|tobacco product|tobacco products|all tobacco")]

product_columns <- grep("^product_", names(dt), value = TRUE)
product_names <- sub("^product_", "", product_columns)
dt[
  ,
  product_all := apply(.SD, 1L, function(x) {
    hit <- product_names[as.logical(x)]
    if (length(hit) == 0L) NA_character_ else paste(hit, collapse = " | ")
  }),
  .SDcols = product_columns
]

product_priority <- c(
  "e_cigarette", "nicotine_pouch", "oral_nicotine", "heated_tobacco",
  "cigarette", "cigar", "smokeless", "hookah", "pipe", "roll_your_own",
  "snus", "dissolvable", "bidis", "any_tobacco"
)
dt[
  ,
  product_primary := apply(.SD, 1L, function(x) {
    hit <- product_names[as.logical(x)]
    hit <- product_priority[product_priority %in% hit]
    if (length(hit) == 0L) NA_character_ else hit[1L]
  }),
  .SDcols = product_columns
]

dt[, time_frame := fifelse(
  has_pat(label_text, "past 30 days|p30d|during the past 30 days|last 30 days"), "past_30_day",
  fifelse(
    has_pat(label_text, "past 7 days|past week|last 7 days"), "past_7_day",
    fifelse(
      has_pat(label_text, "past 12 months|p12m|past year|last year"), "past_12_month",
      fifelse(
        has_pat(label_text, "entire life|lifetime|in total|ever used|ever tried|ever smoked|have you ever"), "lifetime",
        fifelse(has_pat(label_text, "now smokes|currently use|currently smoke|current"), "current_unspecified", NA_character_)
      )
    )
  )
)]

dt[, measure := fifelse(
  has_pat(label_text, "curious|try .* soon|next year|offered .* would|suscept"), "susceptibility",
  fifelse(
    has_pat(label_text, "why did you first|why do you currently|reasons? that you have used|reasons? why"), "use_reason",
    fifelse(
      has_pat(label_text, "breathe the vapor from someone|secondhand|someone who was using|seen anyone using|same room|live w|# closest friends|friends who|family member uses|parent .* smoke|school property"), "social_environment_exposure",
      fifelse(
        has_pat(label_text, "brand|type of .* smoke|usual brand"), "brand",
        fifelse(
          has_pat(label_text, "how old.*first|\\bage\\b.*first|\\bage\\b.*smk|\\bage\\b.*smoke|first time|first tried|first used|first smoked"), "age_first_use",
          fifelse(
            has_pat(label_text, "ever used|ever tried|ever smoked|tried .* even|have you ever"), "ever_use",
              fifelse(
                has_pat(label_text, "on the days .*#|cigarettes .* per day|smoke per day|smoked per day"), "quantity_per_use_day",
                fifelse(
                  is_recode & has_pat(label_text, ">=\\s*1 of the past 30 days|at least (one|1).*past 30 days|current use"), "current_use",
                  fifelse(
                    has_pat(label_text, "on how many days|# days|number of days|how often|frequency|freq|days did you use|days smoke|days smoked"), "frequency",
                fifelse(
                  has_pat(label_text, "last time|how soon do you"), "recency",
                  fifelse(
                    has_pat(label_text, "flavor|flavoured|flavored|menthol|mint|\\bice\\b"), "flavor",
                    fifelse(
                      has_pat(label_text, "how did you get|how get|how usu get|where did you buy|where buy|bought|purchase|source|asked proof|refuse to sell"), "access_purchase",
                      fifelse(
                        has_pat(label_text, "quit|stop using|stop smk|stop smoking"), "cessation",
                        fifelse(
                          has_pat(label_text, "crav|need .* cigarette|addict|depend|contain nicotine|nicotine salts"), "dependence_nicotine",
                          fifelse(
                            has_pat(label_text, "harm|danger|risk|safe|less harmful|cool|fit in|believe|think"), "belief_perception",
                            fifelse(
                              has_pat(label_text, "ad |ads|advertis|commercial|promotion|coupon|internet|social media|tv|movie|radio|campaign|real cost|warning"), "media_marketing_exposure",
                              fifelse(
                                has_pat(label_text, "grades in school|mental|emotional|depressed|anxious|orientation|gender|transgender|neighborhood|language other than english"), "context_covariate",
                                NA_character_
                              )
                            )
                          )
                        )
                      )
                    )
                  )
                  )
                )
              )
            )
          )
        )
      )
    )
  )
)]

dt[measure == "frequency" & time_frame == "past_30_day", measure := "past_30_day_frequency"]
dt[measure == "frequency" & time_frame == "lifetime", measure := "lifetime_frequency"]

dt[, domain := fcase(
  is_design, "design",
  is_demographic, "respondent_demographics",
  is_open_text, "open_text",
  !is.na(product_primary) & measure %in% c("ever_use", "current_use", "age_first_use", "lifetime_frequency", "past_30_day_frequency", "recency", "quantity_per_use_day"), "product_use",
  !is.na(product_primary) & measure %in% c("brand", "flavor", "access_purchase", "cessation", "dependence_nicotine", "use_reason"), "product_module",
  measure %in% c("media_marketing_exposure", "social_environment_exposure", "belief_perception", "susceptibility"), "exposure_attitudes",
  measure == "context_covariate", "context_covariate",
  default = "needs_review"
)]

dt[, concept_id := fifelse(
  domain == "respondent_demographics",
  paste("respondent", gsub("[^a-z0-9]+", "_", measure), sep = "_"),
  fifelse(
    !is.na(product_primary) & !is.na(measure),
    paste(product_primary, measure, fifelse(is.na(time_frame) | time_frame == "", "unspecified", time_frame), sep = "__"),
    NA_character_
  )
)]
dt[is.na(concept_id) & is_demographic & has_pat(label_text, "how old are you|agegrp"), concept_id := "respondent__age"]
dt[is.na(concept_id) & is_demographic & has_pat(label_text, "what is your sex|\\bsex\\b"), concept_id := "respondent__sex"]
dt[is.na(concept_id) & is_demographic & has_pat(label_text, "grade|schooltype"), concept_id := "respondent__grade_school_level"]
dt[is.na(concept_id) & is_demographic & has_pat(label_text, "race|hispanic|latino|latina|ethnic"), concept_id := "respondent__race_ethnicity"]
dt[is_demographic & has_pat(label_text, "how old are you|agegrp"), concept_id := "respondent__age"]
dt[is_demographic & has_pat(label_text, "what is your sex|\\bsex\\b") & !has_pat(label_text, "sexual orientation"), concept_id := "respondent__sex"]
dt[is_demographic & has_pat(label_text, "grade|schooltype") & !has_pat(label_text, "grades in school"), concept_id := "respondent__grade_school_level"]
dt[is_demographic & has_pat(label_text, "race|hispanic|latino|latina|ethnic"), concept_id := "respondent__race_ethnicity"]

dt[, candidate_priority := fcase(
  domain %in% c("design", "respondent_demographics"), "core_keep",
  domain == "product_use" & measure %in% c("ever_use", "current_use", "past_30_day_frequency", "lifetime_frequency", "age_first_use", "quantity_per_use_day"), "core_product_candidate",
  domain == "product_module", "module_candidate",
  domain == "exposure_attitudes", "context_candidate",
  domain == "open_text", "low_open_text",
  default = "review"
)]

dt[, review_note := fifelse(
  is_open_text, "Open-text/specify variable; keep metadata, usually exclude from harmonized categorical crosswalk.",
  fifelse(
    is_recode, "Published recode/derived indicator; useful for validation, but do not mix mechanically with raw questionnaire items.",
    fifelse(
      domain == "needs_review" & !is.na(product_primary), "Product keyword found, but measure not classified.",
      fifelse(
        domain == "needs_review", "No strong product/domain classification; inspect manually.",
        fifelse(
          !has_value_labels & !is_design & !is_open_text, "No value labels found; inspect before harmonization.",
          NA_character_
        )
      )
    )
  )
)]

candidate_variables <- dt[
  candidate_priority != "review" |
    !is.na(product_primary) |
    is_demographic |
    is_design
]

candidate_variables <- candidate_variables[
  ,
  .(
    year,
    raw_name,
    name_lower,
    variable_order,
    label,
    domain,
    product_primary,
    product_all,
    measure,
    time_frame,
    concept_id,
    has_value_labels,
    n_value_labels,
    value_label_source,
    value_label_preview,
    is_recode,
    candidate_priority,
    review_note,
    sas_format,
    r_class,
    storage_mode
  )
]
setorder(candidate_variables, year, candidate_priority, domain, product_primary, measure, variable_order)

concept_availability <- candidate_variables[
  !is.na(concept_id),
  .(
    first_year = min(year),
    last_year = max(year),
    n_years = uniqueN(year),
    years = paste(sort(unique(year)), collapse = ","),
    n_variables = .N,
    domains = collapse_unique(domain),
    products = collapse_unique(product_primary),
    measures = collapse_unique(measure),
    candidate_priorities = collapse_unique(candidate_priority),
    example_labels = paste(head(unique(label), 5L), collapse = " || ")
  ),
  by = concept_id
][order(products, measures, first_year)]

product_measure_availability <- candidate_variables[
  !is.na(product_primary) & !is.na(measure),
  .(
    first_year = min(year),
    last_year = max(year),
    n_years = uniqueN(year),
    years = paste(sort(unique(year)), collapse = ","),
    n_variables = .N,
    example_labels = paste(head(unique(label), 5L), collapse = " || ")
  ),
  by = .(product_primary, measure, time_frame)
][order(product_primary, measure, time_frame)]

fwrite(candidate_variables, file.path(metadata_dir, "nyts_candidate_variables.csv"))
fwrite(concept_availability, file.path(metadata_dir, "nyts_candidate_concept_availability.csv"))
fwrite(product_measure_availability, file.path(metadata_dir, "nyts_product_measure_availability.csv"))

message("Wrote: ", file.path(metadata_dir, "nyts_candidate_variables.csv"))
message("Wrote: ", file.path(metadata_dir, "nyts_candidate_concept_availability.csv"))
message("Wrote: ", file.path(metadata_dir, "nyts_product_measure_availability.csv"))
