# Convert table-like R objects to a GitHub-flavored Markdown table.
#
# Usage:
#   source("markdown_table.R")
#   md_table(head(mtcars))
#   md_table(table(mtcars$cyl, mtcars$gear), file = "cyl_gear.md")

md_table <- function(x,
                     file = NULL,
                     clipboard = is.null(file),
                     append = FALSE,
                     row.names = FALSE,
                     na = "",
                     align = NULL) {
  if (inherits(x, "table")) {
    df <- as.data.frame(x, stringsAsFactors = FALSE)
  } else if (is.data.frame(x)) {
    df <- as.data.frame(x, stringsAsFactors = FALSE)
  } else {
    stop("`x` must be a table, data.frame, or data.table.", call. = FALSE)
  }

  if (isTRUE(row.names) && ".row_names" %in% names(df)) {
    stop("Column name `.row_names` is reserved when `row.names = TRUE`.", call. = FALSE)
  }

  if (isTRUE(row.names)) {
    df <- data.frame(.row_names = base::row.names(df), df, check.names = FALSE)
    names(df)[1L] <- ""
  }

  if (ncol(df) == 0L) {
    stop("`x` must have at least one column.", call. = FALSE)
  }

  if (!is.null(align)) {
    align <- match.arg(align, c("left", "center", "right", "none"), several.ok = TRUE)
    if (length(align) == 1L) {
      align <- rep(align, ncol(df))
    }
    if (length(align) != ncol(df)) {
      stop("`align` must have length 1 or the same length as the number of columns.", call. = FALSE)
    }
  } else {
    align <- rep("none", ncol(df))
  }

  format_cell <- function(value) {
    if (length(value) == 0L || is.na(value)) {
      return(na)
    }

    if (length(value) > 1L) {
      value <- paste(value, collapse = ", ")
    }

    if (is.numeric(value)) {
      value <- format(value, trim = TRUE, scientific = FALSE)
    } else {
      value <- as.character(value)
    }

    value <- gsub("\r\n|\r|\n", "<br>", value)
    value <- gsub("\\|", "\\\\|", value)
    value
  }

  format_row <- function(values) {
    paste0("| ", paste(vapply(values, format_cell, character(1L)), collapse = " | "), " |")
  }

  separator_cell <- function(alignment) {
    switch(alignment,
      left = ":---",
      center = ":---:",
      right = "---:",
      none = "---"
    )
  }

  header <- format_row(names(df))
  separator <- paste0("| ", paste(vapply(align, separator_cell, character(1L)), collapse = " | "), " |")

  body <- if (nrow(df) > 0L) {
    vapply(seq_len(nrow(df)), function(i) format_row(df[i, , drop = TRUE]), character(1L))
  } else {
    character(0L)
  }

  out <- paste(c(header, separator, body), collapse = "\n")

  if (!is.null(file)) {
    if (isTRUE(append)) {
      cat(out, file = file, sep = "\n", append = TRUE)
    } else {
      writeLines(out, con = file, sep = "\n", useBytes = TRUE)
    }
  }

  if (isTRUE(clipboard)) {
    write_clipboard(out)
  }

  invisible(out)
}

write_clipboard <- function(text) {
  os <- Sys.info()[["sysname"]]

  ok <- switch(os,
    Darwin = write_clipboard_pipe(text, "pbcopy"),
    Windows = {
      utils::writeClipboard(text)
      TRUE
    },
    Linux = write_clipboard_pipe(text, "wl-copy") || write_clipboard_pipe(text, "xclip", c("-selection", "clipboard")),
    FALSE
  )

  if (!isTRUE(ok)) {
    warning("Could not write to clipboard. The markdown table was still returned invisibly.", call. = FALSE)
  }

  invisible(ok)
}

write_clipboard_pipe <- function(text, command, args = character()) {
  if (!nzchar(Sys.which(command))) {
    return(FALSE)
  }

  con <- pipe(paste(c(command, args), collapse = " "), open = "w")
  on.exit(close(con), add = TRUE)

  tryCatch({
    writeLines(text, con = con, sep = "\n", useBytes = TRUE)
    TRUE
  }, error = function(e) FALSE)
}
