# Fixed historical response scales for the mean-use-days sensitivity.
frequency_category_midpoints <- c(
  "0_days" = 0, "1_or_2_days" = 1.5, "3_5_days" = 4, "3_to_5_days" = 4,
  "6_9_days" = 7.5, "6_to_9_days" = 7.5, "3_to_9_days" = 6,
  "10_19_days" = 14.5, "10_to_19_days" = 14.5,
  "20_29_days" = 24.5, "20_to_29_days" = 24.5, "all_30_days" = 30
)

original_frequency_days <- function(x, available = TRUE) {
  if (!available) return(rep(NA_real_, length(x)))
  x <- as.character(x)
  exact <- x %in% as.character(0:30)
  categorical <- x %in% names(frequency_category_midpoints)
  if (any(!is.na(x) & !exact & !categorical)) {
    stop("Unexpected source frequency value: ", paste(unique(x[!is.na(x) & !exact & !categorical]), collapse = ", "))
  }
  # Match script 060: source missingness in an available item is no reported use.
  out <- rep(0, length(x))
  out[exact] <- as.numeric(x[exact])
  out[categorical] <- unname(frequency_category_midpoints[x[categorical]])
  out
}

common_frequency_days <- function(x, available = TRUE, broad_3_9 = FALSE) {
  if (!available) return(rep(NA_real_, length(x)))
  x <- as.character(x)
  out <- original_frequency_days(x)
  if (!broad_3_9 && any(x == "3_to_9_days", na.rm = TRUE)) {
    stop("A 3-9-day response cannot be split into narrower historical categories.")
  }
  exact <- x %in% as.character(0:30)
  breaks <- if (broad_3_9) c(-.5, .5, 2.5, 9.5, 19.5, 29.5, 30.5) else c(-.5, .5, 2.5, 5.5, 9.5, 19.5, 29.5, 30.5)
  midpoints <- if (broad_3_9) c(0, 1.5, 6, 14.5, 24.5, 30) else c(0, 1.5, 4, 7.5, 14.5, 24.5, 30)
  out[exact] <- midpoints[findInterval(as.numeric(x[exact]), breaks)]
  if (broad_3_9) {
    out[x %in% c("3_5_days", "3_to_5_days", "6_9_days", "6_to_9_days", "3_to_9_days")] <- 6
  }
  out
}
