# Reading one sheet of an OBR workbook. All the readers use the first two
# parts, "Cells" and "Units"; the rest is for the EFO tables.
#
# The OBR lays its sheets out for people: labels sit under merged headings,
# "of which:" opens a list that a blank row (or nothing at all) closes, and
# the unit is in the label, in a heading, above the years, in the title or
# only in the notes. The functions here turn a sheet into the long schema and
# keep what a reader would see: the label as `series`, the headings above it
# as `heading`, and the unit the sheet states. Where the sheet states no
# unit and none is recorded for the table, `unit` is NA. It is never guessed.

# ---------------------------------------------------------------------------
# Cells
# ---------------------------------------------------------------------------

# The name of a sheet as the workbook spells it. Case and the pound sign,
# which some systems cannot write, do not matter; anything else does.
find_sheet <- function(path, sheet) {
  sheets <- readxl::excel_sheets(path)
  plain  <- function(x) tolower(trimws(gsub("[^ -~]+", "?", x)))
  hit    <- sheets[plain(sheets) == plain(sheet)]
  if (length(hit) != 1L) {
    cli::cli_abort(c(
      "The OBR's file has no sheet called {.val {sheet}}.",
      "i" = "It has {.val {sheets}}.",
      "i" = "The OBR may have renamed it. Please report it at {.url {OBR_ISSUES}}."
    ), call = NULL)
  }
  hit
}

# A sheet as a character matrix whose [1, 1] is cell A1. Text is read as
# text, so a number keeps every digit; white space, line breaks and
# non-breaking spaces become single spaces, and blank cells are NA.
read_sheet_cells <- function(path, sheet) {
  raw <- suppressMessages(readxl::read_excel(
    path, sheet = sheet,
    range = readxl::cell_limits(c(1L, 1L), c(NA, NA)),
    col_names = FALSE, col_types = "text", .name_repair = "minimal"
  ))
  if (nrow(raw) == 0L || ncol(raw) == 0L) return(matrix(NA_character_, 0L, 0L))
  x <- vapply(raw, function(col) mend_words(squish(as.character(col))),
              character(nrow(raw)))
  matrix(x, nrow = nrow(raw), ncol = ncol(raw))
}

# Tables 1.1 and 1.2 of 2020 have hyphens typed into their column headings
# to break the lines ("Private consu-mption", "Net acquisiti-on of
# valuables"), not always in the same place.
mend_words <- function(x) {
  if (!any(grepl("[a-z]-[a-z]", x))) return(x)
  for (word in c("consumption", "investment", "acquisition", "expenditure",
                 "discrepancy", "inventories")) {
    x <- gsub(paste(strsplit(word, "")[[1L]], collapse = "-?"), word, x)
  }
  x
}

# Single spaces only; an empty string becomes NA.
squish <- function(x) {
  x <- gsub("[[:space:]\u00a0]+", " ", x)
  x <- sub("^ ", "", sub(" $", "", x))
  x[!is.na(x) & x == ""] <- NA_character_
  x
}

cell_number <- function(x) suppressWarnings(as.numeric(x))

# Drop the footnote markers the OBR types at the end of a word, as in
# "Gross investment1", "BoE3 (b)", "borrowers1,2" and "borrowers3, 4".
# Two letters or a bracket must come before the digits, so "2008Q1",
# "Jan 1987=100" and "(16+)" are safe.
strip_footnotes <- function(x) {
  x <- gsub("(?<=[A-Za-z]{2}|\\))(?<!\\bCO)[0-9](, ?[0-9])*(?=$|[ :)])", "",
            x, perl = TRUE)
  x <- sub("(?<=[A-Za-z)]) [0-9]$", "", x, perl = TRUE)
  squish(x)
}

# Read cells as periods. Returns a data frame with one row per cell: the
# period in its usual form and its type, both NA where the cell is not a
# period. "2028-292" is 2028-29 with footnote 2, so the second year must
# follow the first.
as_periods <- function(x) {
  out <- data.frame(period = rep(NA_character_, length(x)),
                    period_type = NA_character_, stringsAsFactors = FALSE)
  x[is.na(x)] <- ""

  quarter <- grepl("^[12][0-9]{3} ?Q[1-4]$", x)
  out$period[quarter] <- sub(" ", "", x[quarter])
  flipped <- grepl("^Q[1-4] ?[12][0-9]{3}$", x)
  out$period[flipped] <- sub("^(Q[1-4]) ?([0-9]{4})$", "\\2\\1", x[flipped])
  out$period_type[quarter | flipped] <- "quarter"

  year <- grepl("^(19|20)[0-9]{2}$", x)
  out$period[year] <- x[year]
  out$period_type[year] <- "calendar_year"

  fiscal <- grepl("^(19|20)[0-9]{2}[-/][0-9]{2}[0-9]?$", x)
  start  <- cell_number(substr(x, 1L, 4L))
  fiscal <- fiscal & cell_number(substr(x, 6L, 7L)) == (start + 1) %% 100
  fiscal[is.na(fiscal)] <- FALSE
  out$period[fiscal] <- sub("/", "-", substr(x[fiscal], 1L, 7L))
  out$period_type[fiscal] <- "fiscal_year"
  out
}

# The periods along one row or down one column, with the OBR's mistyped
# years put right. Several tables have one: rents in October 2026 run
# "2028-29", "2023-30", "2030-31"; unsecured debt in October 2024 runs
# "2027", "2029", "2028". Such a run is corrected only where its other labels
# are consecutive and fix what the odd one must be, and the odd one could not
# be right: it is not a year, it repeats another label, or two labels have
# changed places. A label that merely skips ahead is left as it is. The user
# is told of every change.
read_periods <- function(x, title = "") {
  per <- as_periods(x)
  malformed <- is.na(per$period) & grepl("^(19|20)[0-9]{2}[-/][0-9]{2}$", x)
  type <- ifelse(malformed, "fiscal_year", per$period_type)
  type[is.na(type)] <- ""
  run <- cumsum(c(TRUE, type[-1L] != type[-length(type)]))
  for (r in unique(run[type != ""])) {
    at <- which(run == r)
    n <- period_number(per$period[at])
    ahead <- n - seq_along(at)
    votes <- table(ahead)
    if (length(at) < 5L || length(votes) == 0L) next
    offset <- as.integer(names(votes)[[which.max(votes)]])
    want <- offset + seq_along(at)
    odd <- which(is.na(n) | n != want)
    if (length(odd) == 0L || length(odd) > 2L) next
    repeated <- n[odd] %in% n[-odd] | duplicated(n[odd]) & !is.na(n[odd])
    swapped <- setequal(n[odd], want[odd])
    if (!all(is.na(n[odd]) | repeated) && !swapped) next
    fixed <- period_label(want[odd], type[at[[1L]]])
    cli::cli_inform(c(
      "i" = "The OBR's table {.val {title}} has {.val {x[at[odd]]}} where the years around {cli::qty(length(odd))}{?it/them} call for {.val {fixed}}; read as {.val {fixed}}."
    ))
    per$period[at[odd]] <- fixed
    per$period_type[at[odd]] <- type[at[[1L]]]
  }
  per
}

# Periods as consecutive whole numbers, and back again.
period_number <- function(p) {
  y <- cell_number(substr(p, 1L, 4L))
  q <- grepl("Q", p, fixed = TRUE)
  ifelse(q, y * 4 + suppressWarnings(as.numeric(substr(p, 6L, 6L))) - 1, y)
}
period_label <- function(n, type) {
  switch(type,
         quarter       = sprintf("%dQ%d", n %/% 4L, n %% 4L + 1L),
         calendar_year = as.character(n),
         fiscal_year   = sprintf("%d-%02d", n, (n + 1L) %% 100L))
}

# ---------------------------------------------------------------------------
# Units
# ---------------------------------------------------------------------------

# The unit a piece of text states outright, as c(metric_type, unit), or NULL.
# Growth is looked for first: "Average weekly earnings growth (per cent)" is
# a growth rate, and "per cent change on a year earlier" is not a share.
stated_unit <- function(x) {
  if (length(x) != 1L || is.na(x)) return(NULL)
  s <- tolower(x)
  rules <- list(
    list("year.on.year|per ?cent(age)? change|\\bgrowth\\b|% change|change on a year earlier",
         "yoy_pct", "pct"),
    list("(per ?cent|%),?( of)? gdp",               "pct",   "pct"),
    list("= ?100\\b",                               "index", "index"),
    list("percentage points?",                      "pct_pts", "pct_pts"),
    list("\\(per ?cent|^per ?cent|per ?cent\\b.*\\)|\\(%\\)|^%$",
         "pct",   "pct"),
    list("\u00a3 per hour",                         "level", "gbp_per_hour"),
    list("\u00a3 thousands?\\b",                    "level", "gbp_k"),
    list("\u00a3 ?(billion|bn)",                    "level", "gbp_bn"),
    list("\u00a3 ?(million|m\\b)",                  "level", "gbp_mn"),
    list("pence per mwh",                           "level", "pence_per_mwh"),
    list("pounds per mwh|\u00a3 ?(per|/) ?mwh",     "level", "gbp_per_mwh"),
    list("us\\$ ?/ ?\u00a3",                        "level", "usd_per_gbp"),
    list("\u20ac ?/ ?\u00a3",                       "level", "eur_per_gbp"),
    list("\\bmillions?\\b",                         "level", "count_mn"),
    list("parts per thousand",                      "level", "weight"),
    list("\\b000s\\b|^thousands?$|\\(thousands?\\b", "level", "count_k")
  )
  for (r in rules) if (grepl(r[[1L]], s)) return(c(r[[2L]], r[[3L]]))
  NULL
}

# Words that settle the unit of a bare label: a rate or an inflation measure
# is in per cent. Used only after nothing states the unit outright.
implied_unit <- function(x) {
  if (length(x) != 1L || is.na(x)) return(NULL)
  s <- tolower(x)
  if (grepl("\\binflation\\b", s)) return(c("yoy_pct", "pct"))
  if (grepl("\\b(interest|unemployment|employment|participation|mortgage|deposit|turnover) rates?\\b",
            s)) {
    return(c("pct", "pct"))
  }
  NULL
}

# Units the OBR's sheets leave to the reader, by table. Each was read off the
# sheet's notes or checked against the numbers. Patterns match the label; the
# first match wins.
efo_table_units <- function(table_id) {
  switch(
    table_id,
    "1.6" = list(
      # weekly hours per worker, and total weekly hours in millions
      c("^average hours worked", "level", "hours"),
      c("^total hours worked",   "level", "hours_mn")
    ),
    "1.9" = list(
      c("^bank rate|libor|interest rates|mortgage rate|deposit rate", "pct", "pct"),
      c("effective exchange rate|^trade-weighted sterling", "index", "index"),
      c("^oil prices",             "level", "usd_per_barrel"),
      c("^gas prices",             "level", "gbp_per_therm"),
      c("^equity prices",          "index", "index")
    ),
    "1.15" = list(
      c("^population",             "level", "count_k"),
      c("average hours",           "level", "hours"),
      # quarterly output over average weekly hours, so pounds of output a
      # quarter for each weekly hour worked, not pounds an hour
      c("productivity per hour",   "level", "gbp_per_weekly_hour")
    ),
    "1.16" = list(
      c("housing (starts|completions)", "level", "count")
    ),
    NULL
  )
}

# Metric type and unit of one series, from the nearest evidence: the label,
# then its headings, then the record above, then the unit line over the years,
# then the title, and last the catalogue's default for the table. `heading`
# is outermost first.
series_unit <- function(meta, series, heading = character(0),
                        line = NA_character_, title = NA_character_) {
  near_first <- rev(heading)
  first_of <- function(fun, xs) {
    for (x in xs) {
      u <- fun(x)
      if (!is.null(u)) return(u)
    }
    NULL
  }
  # "Total hours worked (millions)" states millions of hours, not of people
  curated <- NULL
  for (r in efo_table_units(meta$table_id)) {
    if (grepl(r[[1L]], tolower(series))) { curated <- r[-1L]; break }
  }
  in_brackets <- sub("^[^(]*", "", title)
  u <- if (!is.null(curated) && identical(curated[[2L]], "hours_mn")) curated
  u <- u %||% stated_unit(series)
  u <- u %||% first_of(stated_unit, near_first)
  u <- u %||% curated
  u <- u %||% implied_unit(series)
  u <- u %||% first_of(implied_unit, near_first)
  u <- u %||% stated_unit(line)
  u <- u %||% stated_unit(in_brackets)
  u %||% c(meta$default_metric_type, meta$default_unit)
}

# The first of several texts that states a unit, without its footnote marks.
first_unit_line <- function(x) {
  x <- strip_footnotes(x[!is.na(x)])
  for (text in x) if (!is.null(stated_unit(text))) return(text)
  NA_character_
}

# ---------------------------------------------------------------------------
# Rows of the result
# ---------------------------------------------------------------------------

# One series in the columns that all the tables share. `unit` is the pair from
# series_unit(). `heading` is outermost first.
obr_long <- function(period, period_type, series, value, unit, heading = NULL) {
  n <- length(period)
  out <- data.frame(
    period      = as.character(period),
    period_type = rep_len(period_type, n),
    series      = rep_len(series, n),
    metric_type = rep_len(unit[[1L]], n),
    value       = as.numeric(value),
    unit        = rep_len(unit[[2L]], n),
    stringsAsFactors = FALSE
  )
  if (!is.null(heading)) out$heading <- rep_len(paste(heading, collapse = " > "), n)
  out
}

bind_long <- function(parts) {
  parts <- parts[vapply(parts, NROW, integer(1L)) > 0L]
  if (length(parts) == 0L) return(NULL)
  out <- do.call(rbind, parts)
  rownames(out) <- NULL
  out
}

# Every row must be told apart by its period, series, heading and unit. If the
# OBR adds a row that is filed under the wrong heading, two series could
# otherwise merge without a word.
warn_repeated_rows <- function(data, what) {
  key <- data[intersect(c("period", "series", "heading", "metric_type", "unit", "sub_sector"),
                        names(data))]
  dup <- unique(data$series[duplicated(key)])
  if (length(dup)) {
    cli::cli_warn(c(
      "There is more than one row for the same period under {.val {dup}} in {what}.",
      "i" = "The OBR may have changed the layout. Compare with the source before using {cli::qty(length(dup))}{?this series/these series}."
    ), call = NULL)
  }
}

# ---------------------------------------------------------------------------
# Finding a table in a workbook
# ---------------------------------------------------------------------------

# The title of the table on each sheet: the first cell below the "Back to
# contents" link that starts with a table number.
workbook_titles <- function(path, sheets) {
  title <- vapply(sheets, function(s) {
    top <- tryCatch(
      suppressMessages(readxl::read_excel(
        path, sheet = s, range = "A1:D3",
        col_names = FALSE, col_types = "text", .name_repair = "minimal"
      )),
      error = function(e) NULL
    )
    if (is.null(top)) return(NA_character_)
    cells <- squish(as.character(unlist(top)))
    hit <- grep("^[0-9]+\\.[0-9]+[a-z]? ", cells, value = TRUE)
    if (length(hit)) hit[[1L]] else NA_character_
  }, character(1L), USE.NAMES = FALSE)
  data.frame(sheet = sheets, title = strip_footnotes(title),
             stringsAsFactors = FALSE)
}

# The sheet that holds a table, as a list with `sheet` and `title`. The OBR
# renumbers its tables between editions (household disposable income is 1.13
# in October 2024 and 1.12 from March 2025), so the title decides and the
# sheet with the same number is only a first guess. Reading the other titles
# takes a few seconds. Sheets the OBR has marked as old are ignored.
find_table_sheet <- function(path, meta, edition) {
  names <- readxl::excel_sheets(path)
  names <- names[!grepl("old", names, ignore.case = TRUE)]
  fits  <- function(x) x[!is.na(x$title) & grepl(meta$title_pattern, x$title, ignore.case = TRUE), ]
  hit   <- fits(workbook_titles(path, names[trimws(names) == meta$table_id]))
  if (nrow(hit) == 1L) return(hit)
  sheets <- workbook_titles(path, names)
  hit    <- fits(sheets)
  if (nrow(hit) != 1L) {
    cli::cli_abort(c(
      if (nrow(hit) == 0L) "The {edition} edition does not have table {meta$table_id} ({meta$title})."
      else "The {edition} edition has more than one table that could be {meta$table_id} ({meta$title}).",
      "i" = "The OBR adds, drops and renames tables between editions. This one has {sum(!is.na(sheets$title))} in {.file {path}}."
    ), call = NULL)
  }
  hit
}

# ---------------------------------------------------------------------------
# Periods down the side (economy tables)
# ---------------------------------------------------------------------------

# Labels are in the rows above the first period, one or more deep. In each
# column the lowest label names the series and the labels above it, carried
# across from the left as in a merged cell, are its headings. Text between
# two runs of periods re-labels the run below it: 1.5 changes its index base
# there, and 1.4 turns to a year centred on end-March.
read_periods_down <- function(cells, meta, title) {
  series_name <- efo_single_series_name(meta$table_id)
  n_periods <- apply(cells, 2L, function(col) sum(!is.na(as_periods(col)$period)))
  if (length(n_periods) == 0L || max(n_periods) < 2L) return(NULL)
  pcol <- which.max(n_periods)
  per  <- read_periods(cells[, pcol], title)
  is_p <- structure(!is.na(per$period), label = per$period)
  if (pcol >= ncol(cells)) return(NULL)
  vcols <- (pcol + 1L):ncol(cells)

  top   <- title_row(cells) + 1L
  first <- which(is_p)[[1L]]
  head_rows <- if (top < first) top:(first - 1L) else integer(0)
  header <- cells[head_rows, , drop = FALSE]
  header <- header[rowSums(!is.na(header)) > 0L, , drop = FALSE]

  warn_no_period(cells[, vcols, drop = FALSE], is_p, is.na(cells[, pcol]), "row", title)

  runs <- cumsum(is_p & !c(FALSE, is_p[-length(is_p)]))
  out <- list()
  run_label <- NA_character_
  for (k in seq_len(max(runs))) {
    rows <- which(is_p & runs == k)
    if (k > 1L) {
      between <- (max(which(is_p & runs == k - 1L)) + 1L):(rows[[1L]] - 1L)
      for (b in between) {
        if (!is.na(cells[b, pcol])) run_label <- strip_footnotes(cells[b, pcol])
        header <- replace_header(header, cells[b, ], vcols)
      }
    }
    labels <- header_labels(header, vcols)
    for (j in seq_along(vcols)) {
      value <- cell_number(cells[rows, vcols[[j]]])
      if (all(is.na(value))) next
      # In a one-series table the only label is the unit
      series  <- series_name %||% labels$series[[j]]
      heading <- if (is.null(series_name)) labels$heading[[j]] else character(0)
      if (is.na(series)) next
      if (!is.na(run_label) && !grepl("^calendar year$", run_label, ignore.case = TRUE)) {
        heading <- c(run_label, heading)
      }
      line <- if (is.null(series_name)) NA_character_ else header[!is.na(header)][1L]
      unit <- series_unit(meta, series, heading, line, title)
      keep <- !is.na(value)
      out[[length(out) + 1L]] <- obr_long(per$period[rows][keep], per$period_type[rows][keep],
                                          series, value[keep], unit, heading)
    }
  }
  bind_long(out)
}

# A line of figures next to the periods whose own period the OBR left blank, as
# in its table of household income in November 2020. It cannot be read without
# guessing the year, so it is left out, and the user is told. `x` has the lines
# as its rows.
warn_no_period <- function(x, is_p, blank, line, title) {
  is_number <- !is.na(cell_number(x))
  dim(is_number) <- dim(x)
  usual <- stats::median(rowSums(is_number)[is_p])
  after <- c(FALSE, is_p[-length(is_p)])
  odd   <- which(after & blank & usual > 0 & rowSums(is_number) >= usual / 2)
  for (i in odd) {
    cli::cli_warn(c(
      "The OBR's table {.val {title}} has a {line} of figures with no period, after the one for {.val {attr(is_p, 'label')[[i - 1L]]}}. It is left out.",
      "i" = "Look at the OBR's file if you need it: {.code attr(x, \"source\")} has the address."
    ), call = NULL)
  }
}

# The row that holds the table's title, or 0.
title_row <- function(cells) {
  hit <- which(apply(cells, 1L, function(r) any(grepl("^[0-9]+\\.[0-9]+[a-z]? ", r))))
  if (length(hit)) hit[[1L]] else 0L
}

# Series and headings for each value column, from the header rows.
header_labels <- function(header, vcols) {
  of_which <- function(x) grepl("^of which:?$", x, ignore.case = TRUE)
  series  <- rep(NA_character_, length(vcols))
  heading <- rep(list(character(0)), length(vcols))
  if (nrow(header) == 0L) return(list(series = series, heading = heading))
  h <- header[, vcols, drop = FALSE]
  h[!is.na(h)] <- strip_footnotes(h[!is.na(h)])
  filled <- t(apply(h, 1L, function(row) {
    at <- cummax(ifelse(is.na(row), 0L, seq_along(row)))
    c(NA_character_, row)[at + 1L]
  }))
  dim(filled) <- dim(h)
  for (j in seq_along(vcols)) {
    own <- which(!is.na(h[, j]) & !of_which(h[, j]))
    if (length(own) == 0L) next
    low <- max(own)
    above <- filled[seq_len(low - 1L), j]
    above <- above[!is.na(above) & !of_which(above)]
    label <- h[low, j]
    # "of which: potential participation rate" in the potential output table;
    # October 2026 has the same column without the prefix
    label <- sub("^of which:? (?=.)", "", label, ignore.case = TRUE, perl = TRUE)
    series[[j]] <- label
    heading[[j]] <- above
  }
  list(series = series, heading = heading)
}

# A row of labels between two runs of periods takes the place of the header
# row it resembles: the one whose cells in the same columns start the same
# way ("Index: 2008Q1=100" and "Index: 2008=100").
replace_header <- function(header, row, vcols) {
  at <- vcols[!is.na(row[vcols]) & is.na(cell_number(row[vcols]))]
  if (length(at) == 0L || nrow(header) == 0L) return(header)
  start <- function(x) tolower(substr(x, 1L, 5L))
  alike <- apply(header, 1L, function(h) sum(start(h[at]) == start(row[at]), na.rm = TRUE))
  if (max(alike) == 0L) return(header)
  r <- which.max(alike)
  header[r, at] <- row[at]
  header
}

# ---------------------------------------------------------------------------
# Periods across the top (fiscal tables, wages, rents)
# ---------------------------------------------------------------------------

read_periods_across <- function(cells, meta, title) {
  counts <- apply(cells, 1L, function(row) sum(!is.na(as_periods(row)$period)))
  year_row <- which(counts >= 2L)
  if (length(year_row) == 0L) return(NULL)
  year_row <- year_row[[1L]]
  per <- read_periods(cells[year_row, ], title)
  is_p  <- structure(!is.na(per$period), label = per$period)
  pcols <- which(is_p)
  first <- pcols[[1L]]
  below <- seq_len(nrow(cells)) > year_row
  warn_no_period(t(cells[below, , drop = FALSE]), is_p, is.na(cells[year_row, ]), "column", title)

  # Lines above the years: the unit, "Outturn" and "Forecast" and, in one
  # table, the basis of the year.
  top <- title_row(cells) + 1L
  above <- if (top < year_row) as.vector(t(cells[top:(year_row - 1L), , drop = FALSE])) else character(0)
  above <- strip_footnotes(above[!is.na(above)])
  line  <- first_unit_line(above)
  basis <- regmatches(above, regexpr("[A-Za-z]+-[A-Za-z]+ year basis", above))
  type  <- unique(per$period_type[pcols])
  if (length(basis)) type <- gsub("[- ]", "_", tolower(sub(" basis$", "", basis[[1L]])))
  if (any(grepl("provided in academic years", cells, fixed = TRUE))) type <- "academic_year"

  body <- if (year_row < nrow(cells)) (year_row + 1L):nrow(cells) else integer(0)
  rows <- fiscal_rows(cells, body, pcols, first, efo_table_rules(meta$table_id), line)
  bind_long(lapply(rows, function(b) {
    keep <- !is.na(b$value)
    unit <- series_unit(meta, b$series, b$heading, b$line, title)
    obr_long(per$period[pcols][keep], type[[1L]], b$series, b$value[keep], unit, b$heading)
  }))
}

# Walk down the rows and give each its headings. A label with no numbers
# opens a block. "of which:" makes the row before it the heading of the rows
# after it, until a blank row or until the labels move back to an outer
# column. The OBR often leaves neither, so `rules` names the rows of a table
# that end a list (see efo_table_rules()).
fiscal_rows <- function(cells, body, pcols, first, rules, line = NA_character_) {
  block  <- character(0)  # a label with no numbers
  opened <- character(0)  # a row with numbers that heads the rows below it
  lists  <- list()        # open "of which:" lists, outermost first
  last   <- NULL          # path of the last row with numbers
  owner  <- NULL          # the same, leaving out inline "of which X" rows
  out <- list()
  matches <- function(x, pattern) !is.null(pattern) && grepl(pattern, x, ignore.case = TRUE)

  for (i in body) {
    row <- cells[i, ]
    lab_col <- which(!is.na(row[seq_len(first - 1L)]))
    value <- cell_number(row[pcols])

    if (length(lab_col) == 0L) {
      # No label: a blank row, or a new unit or heading over the numbers
      text <- row[pcols][!is.na(row[pcols]) & is.na(value)]
      if (length(text)) {
        text <- strip_footnotes(text[[1L]])
        if (!is.null(stated_unit(text))) line <- text else block <- text
      }
      if (all(is.na(row[pcols])) || length(text)) {
        lists <- list()
        if (length(text)) opened <- character(0)
      }
      next
    }
    lab_col <- lab_col[[1L]]
    label <- strip_footnotes(row[[lab_col]])

    if (grepl("^of which:?$", label, ignore.case = TRUE)) {
      if (!is.null(last)) lists <- c(lists, list(list(path = last, col = NA_integer_)))
      next
    }
    if (all(is.na(value))) {
      if (!is_note(label)) {
        block <- sub(" ?:$", "", label)
        opened <- character(0)
        lists <- list()
      }
      next
    }

    if (matches(label, rules$top)) {
      block <- opened <- character(0)
      lists <- list()
    } else if (matches(label, rules$back) && length(lists)) {
      lists <- lists[-length(lists)]
    } else if (length(lists)) {
      n <- length(lists)
      if (is.na(lists[[n]]$col)) lists[[n]]$col <- lab_col
      if (lab_col < lists[[n]]$col) lists <- lists[-n]
    }
    opens <- matches(label, rules$opens)
    if (opens) {
      opened <- character(0)
      lists <- list()
    }

    inline <- grepl("^of which:? ", label, ignore.case = TRUE)
    if (inline) {
      # "of which Onshore" belongs to the row above that is not itself a part
      heading <- owner
      label <- squish(sub("^of which:? ", "", label, ignore.case = TRUE))
    } else if (length(lists)) {
      heading <- lists[[length(lists)]]$path
    } else {
      heading <- c(block, opened)
    }
    path <- c(heading, label)
    if (!inline) last <- owner <- path
    if (opens) opened <- label
    out[[length(out) + 1L]] <- list(series = label, heading = heading,
                                    value = value, line = line)
  }
  out
}

# Notes under a table carry no numbers, so a label with none is a note or a
# heading. Notes start with "Note", "Source" or a footnote number, or run to
# a sentence.
is_note <- function(x) {
  grepl("^(notes?|sources?|definitions?|correction)\\b|^[0-9] ", x, ignore.case = TRUE) ||
    nchar(x) > 120L
}

# Rows that close a list or head the rows below them, by table. The OBR's
# own indents and bold type are inconsistent between editions, so these were
# set by reading every edition from March 2024 to October 2026.
#   top   - belongs to no block
#   back  - closes an "of which:" list but stays in the block
#   opens - has numbers and heads the rows that follow
efo_table_rules <- function(table_id) {
  switch(
    table_id,
    "6.1"  = list(top = "^(public sector (current expenditure|net investment)|depreciation|total managed expenditure)"),
    "6.3"  = list(top = "^(net borrowing|public sector net borrowing|depreciation|surplus on current budget|current budget deficit)"),
    "6.4"  = list(top = "^(net borrowing|psnb|depreciation|surplus on current budget|current budget deficit)"),
    "6.5"  = list(top = "^net borrowing"),
    "6.6"  = list(back = "^memo"),
    "6.7"  = list(opens = "\\(ps(cr|ce)\\)", top = "^effect on"),
    "6.9"  = list(back = "^gross cash"),
    "6.11" = list(back = "^memo"),
    "6.13" = list(
      opens = "^public sector (debt liabilities|liquid assets)",
      top   = "^(public sector net debt|boe |memo)",
      back  = "^(local government|public corporations)"
    ),
    "6.14" = list(top = "^(total|public sector net worth)"),
    "6.15" = list(top = "^cg"),
    "6.16" = list(top = "^(debt interest|conventional gilts held|index-linked gilts|other debt interest|total)"),
    list()
  )
}

# ---------------------------------------------------------------------------
# One year, sub-sectors across the top (6.4)
# ---------------------------------------------------------------------------

read_subsectors <- function(cells, meta, title) {
  per <- matrix(as_periods(as.vector(cells))$period, nrow(cells), ncol(cells))
  at <- which(!is.na(per), arr.ind = TRUE)
  if (nrow(at) == 0L) return(NULL)
  at <- at[order(at[, "row"], at[, "col"]), , drop = FALSE]
  year_row <- at[1L, "row"]
  year <- per[year_row, at[1L, "col"]]
  if (year_row >= nrow(cells)) return(NULL)
  sub <- strip_footnotes(cells[year_row + 1L, ])
  cols <- which(!is.na(sub))
  if (length(cols) < 2L) return(NULL)
  line <- first_unit_line(cells[seq_len(year_row), ])

  rows <- fiscal_rows(cells, (year_row + 2L):nrow(cells), cols, cols[[1L]],
                      efo_table_rules(meta$table_id), line)
  bind_long(lapply(rows, function(b) {
    keep <- !is.na(b$value)
    unit <- series_unit(meta, b$series, b$heading, b$line, title)
    d <- obr_long(rep(year, sum(keep)), "fiscal_year", b$series, b$value[keep], unit, b$heading)
    d$sub_sector <- sub[cols][keep]
    d
  }))
}

# ---------------------------------------------------------------------------
# Putting it together
# ---------------------------------------------------------------------------

# One catalogue table from a downloaded workbook, as a list with `data` and
# the `sheet` and `title` that the OBR gives it.
read_efo_table <- function(path, meta, edition) {
  at    <- find_table_sheet(path, meta, edition)
  cells <- read_sheet_cells(path, at$sheet)

  pointer <- grep("^See Table [0-9]+\\.[0-9]+[a-z]? of our .* Economic and fiscal outlook",
                  cells, value = TRUE, ignore.case = TRUE)
  if (length(pointer)) {
    cli::cli_abort(c(
      "Table {meta$table_id} ({meta$title}) has no numbers in the {edition} edition.",
      "i" = "The sheet only says: {pointer[[1L]]}."
    ), call = NULL)
  }

  data <- switch(
    meta$layout,
    quarterly_wide     = ,
    annual_period_wide = ,
    quarterly_single   = ,
    quarterly_indented = read_periods_down(cells, meta, at$title),
    annual_year_wide   = ,
    cross_reference    = ,
    fiscal_year_wide   = read_periods_across(cells, meta, at$title),
    subsector_matrix   = read_subsectors(cells, meta, at$title)
  )
  if (is.null(data)) stop_layout(paste("table", meta$table_id, "of the", edition, "edition"))
  data <- fix_stated_units(data, meta$table_id, edition)
  warn_repeated_rows(data, paste("table", meta$table_id))
  list(data = data, sheet = trimws(at$sheet), title = at$title)
}

# Names for tables that hold one series and label it only in the title.
efo_single_series_name <- function(table_id) {
  switch(table_id,
         "1.4"  = "Nominal GDP",
         "1.14" = "Output gap",
         "1.20" = "Electricity price",
         "6.10" = "Proxy for prevailing market rates")
}

# Units the OBR's sheets state wrongly or leave out.
fix_stated_units <- function(data, table_id, edition) {
  if (table_id == "1.15" && isTRUE(edition_number(edition) <= edition_number("March 2024"))) {
    # Headed "Growth rates" in every edition. Up to March 2024 the quarters are
    # growth on the quarter before, as the levels in the same table show. The
    # annual rows, and the quarters since October 2024, are on a year earlier.
    quarterly <- data$metric_type == "yoy_pct" & data$period_type == "quarter"
    data$metric_type[quarterly %in% TRUE] <- "qoq_pct"
  }
  if (table_id == "1.20") {
    # Headed "Pence per MWh" until March 2026 and "Pounds per MWh" from
    # October 2026, with the same history: about 45 in 2012, which is pounds.
    data$unit[data$unit == "pence_per_mwh"] <- "gbp_per_mwh"
  }
  if (table_id == "6.11" && any(grepl("nominal GDP", data$series))) {
    # March 2024 has two blocks, both headed "\u00a3 billion". The first is the
    # ratio to GDP: it runs at about 96 where the second runs at 2,700, and
    # one of its rows is the effect of nominal GDP.
    level <- data$series == data$series[[1L]]
    if (any(data$value[level] < 200) && any(data$value[level] > 1000)) {
      first <- seq_len(which(level & data$value > 1000)[[1L]] - 1L)
      data$metric_type[first] <- "pct"
      data$unit[first] <- "pct"
    }
  }
  data
}
