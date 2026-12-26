# The Forecast Revisions Database: each forecast's change in public sector net
# borrowing from the forecast before, split into policy, classification and
# underlying changes. One sheet is in GBP billion and one in per cent of GDP,
# laid out the same way: a block of rows for each forecast, years across.

revisions_source <- function(refresh = FALSE) {
  obr_newest(
    "forecast_revisions", "Forecast Revisions Database",
    function(links) database_addresses("forecast-revisions-database", links),
    refresh = refresh
  )
}

REVISION_SHEETS <- list(
  gbp_bn  = c("Revisions (\u00a3 billion)", "^Revisions.*billion"),
  pct_gdp = c("Revisions (Per cent of GDP)", "^Revisions.*GDP")
)

# The first column in one form. Most blocks have "Policy" with rows "of which:
# receipts" and "of which: spending" below it. Four have "of which policy" and
# "of which receipts policy". Returns the row's component and, for a part of
# another, its parent. `NA` is a row that is not a component.
revision_component <- function(label) {
  x <- tolower(strip_footnotes(label))
  x[is.na(x)] <- ""
  top   <- sub("^of which:? ", "", x)
  part  <- sub(" (policy|underlying)$", "", top)
  part  <- sub("debt interest spending", "debt interest", part, fixed = TRUE)
  parts <- c("receipts", "spending", "debt interest", "non-interest spending")

  component <- rep(NA_character_, length(x))
  component[top == "policy"] <- "Policy"
  component[grepl("^classification", top)] <- "Classifications and one-offs"
  component[top == "underlying"] <- "Underlying"

  # A part belongs to the component above it
  parent <- rep(NA_character_, length(x))
  above  <- NA_character_
  for (i in seq_along(x)) {
    if (!is.na(component[i])) {
      above <- component[i]
    } else if (part[i] %in% parts) {
      component[i] <- paste("of which:", part[i])
      parent[i]    <- above
    }
  }
  data.frame(component = component, parent = parent, stringsAsFactors = FALSE)
}

read_revisions <- function(path, unit) {
  name  <- REVISION_SHEETS[[unit]]
  sheet <- resolve_sheet_name(path, name[[1L]], name[[2L]])
  cells <- read_sheet_cells(path, sheet)
  broken <- function(what) {
    cli::cli_abort(c(
      "The sheet {.val {sheet}} of the Forecast Revisions Database could not be read: {what}.",
      "i" = "The OBR may have changed its layout. Please file an issue at https://github.com/charlescoverdale/obr/issues."
    ), call = NULL)
  }

  is_year <- function(i) as_periods(cells[i, ])$period_type %in% "fiscal_year"
  n_years <- vapply(seq_len(nrow(cells)), function(i) sum(is_year(i)), 1L)
  if (length(n_years) == 0L || max(n_years) < 5L) broken("it has no row of years")
  year_row <- which.max(n_years)
  pcols    <- which(is_year(year_row))
  years    <- as_periods(cells[year_row, pcols])$period

  # The database's name for the forecast in the July 2020 Fiscal
  # Sustainability Report, which took in the Summer Economic Update
  label <- sub("^FSR ?\\+ ?SEU 2020$", "July 2020", cells[, 1L])
  label <- sub("^([A-Za-z]+ [0-9]{4}) ?[0-9*]$", "\\1", label)
  restated <- grepl("^[A-Za-z]+ [0-9]{4} restated", label)
  starts   <- which((!is.na(forecast_date_to_index(label)) | restated) &
                      seq_along(label) > year_row)
  if (length(starts) == 0L) broken("it has no forecasts")
  ends <- c(starts[-1L] - 1L, nrow(cells))

  blocks <- Map(function(from, to) {
    rows <- from:to
    what <- revision_component(cells[rows, 1L])
    what$component[1L] <- "Total"
    known <- !is.na(what$component)
    # "of which:" on its own heads the parts, and the notes are at the end
    other <- cells[rows, 1L][!known]
    other <- other[!is.na(other) & !grepl("^(of which:?|\\*? ?Notes?\\b.*|[0-9] .*)$", other)]
    if (length(other)) {
      cli::cli_warn("Rows of the {label[from]} revision were not recognised and are left out: {.val {other}}.")
    }
    one <- lapply(which(known), function(i) {
      value <- cell_number(cells[rows[i], pcols])
      data.frame(forecast_date = label[from], component = what$component[i],
                 parent = what$parent[i], fiscal_year = years, value = value,
                 stringsAsFactors = FALSE)[!is.na(value), ]
    })
    do.call(rbind, one)
  }, starts, ends)

  # "March 2019 restated" is a change of definitions and has only zeros
  empty  <- vapply(blocks, function(b) all(b$value == 0), logical(1L))
  out <- do.call(rbind, blocks[!(empty & restated[starts])])
  key <- do.call(paste, c(out[1:4], sep = "|"))
  if (anyDuplicated(key)) broken("a forecast has the same component twice")
  rownames(out) <- NULL
  check_revisions(out, unit)
}

# Two things to look for in the file itself. The October 2026 edition gives
# zero for both parts of the March 2026 policy changes in GBP billion, though
# their total is not zero: such parts were not filled in, so they are left out.
# Its October 2018 totals in per cent of GDP are not the sum of their
# components: these stay as published, with a warning.
check_revisions <- function(x, unit) {
  whole <- x[is.na(x$parent) & x$value != 0, ]
  group <- paste(x$forecast_date, x$parent)
  blank <- !is.na(x$parent) &
    group %in% paste(whole$forecast_date, whole$component) &
    stats::ave(x$value != 0, group, FUN = sum) == 0
  if (any(blank)) {
    which_ <- unique(paste(x$forecast_date, tolower(x$parent))[blank])
    cli::cli_inform(c("!" = "The database has only zeros for the parts of these changes, so they are left out: {.val {which_}}."))
    x <- x[!blank, ]
    rownames(x) <- NULL
  }

  key   <- paste(x$forecast_date, x$fiscal_year)
  total <- x$component == "Total"
  parts <- is.na(x$parent) & !total
  added <- tapply(x$value[parts], key[parts], sum)[key[total]]
  off   <- abs(added - x$value[total]) > if (unit == "gbp_bn") 1 else 0.05
  if (any(off, na.rm = TRUE)) {
    which_ <- unique(x$forecast_date[total][which(off)])
    cli::cli_warn("In the database, these totals are not the sum of their components: {.val {which_}}. They are returned as published.")
  }
  x
}

#' Get OBR forecast revisions
#'
#' Downloads (and caches) the OBR's Forecast Revisions Database. For every
#' forecast since November 2010, it splits the change in public sector net
#' borrowing from the forecast before into policy measures, classification
#' changes and one-offs, and everything else ("underlying": the economy, new
#' outturn data and the OBR's own judgements).
#'
#' The policy rows include the indirect effects of policy that the OBR has
#' identified, so they differ from the sums in [get_policy_measures()], which
#' has only the direct cost of each measure.
#'
#' The first year of a revision is sometimes the one that has just ended, with
#' a total and no components. The last often has policy rows and no total,
#' because no earlier forecast went that far; the OBR measures those policy
#' changes against departmental spending that keeps its share of GDP.
#'
#' `"July 2020"` is the forecast in that month's *Fiscal sustainability
#' report*, updated for the Summer Economic Update. The database calls it
#' "FSR+SEU 2020". It is not an *Economic and fiscal outlook*, so
#' [obr_efo_vintages()] does not list it.
#'
#' @param unit Character. Either `"gbp_bn"` (GBP billion, the default) or
#'   `"pct_gdp"` (per cent of GDP).
#' @param refresh Logical. If `TRUE`, re-download even if a cached copy
#'   exists. Defaults to `FALSE`.
#'
#' @return An `obr_tbl` with columns:
#' \describe{
#'   \item{forecast_date}{The forecast that made the change, e.g.
#'     `"November 2025"` (character).}
#'   \item{component}{`"Total"`, `"Policy"`, `"Classifications and one-offs"`
#'     or `"Underlying"`, or a part of one of these, such as
#'     `"of which: receipts"` (character).}
#'   \item{parent}{For a part, the component it belongs to: `"Policy"` or
#'     `"Underlying"`. `NA` for the four components (character).}
#'   \item{fiscal_year}{The year whose forecast changed, e.g. `"2024-25"`
#'     (character).}
#'   \item{value}{The change, in GBP billion or per cent of GDP (numeric).
#'     Positive means more borrowing: higher spending or lower receipts.}
#' }
#'
#' @examples
#' \donttest{
#' op <- options(obr.cache_dir = tempdir())
#' try({
#'   rev <- get_forecast_revisions()
#'   # The components, without their parts
#'   rev[rev$forecast_date == "November 2025" & is.na(rev$parent), ]
#'   # How much underlying changes in receipts added to borrowing
#'   rev[rev$forecast_date == "November 2025" &
#'         rev$component == "of which: receipts" &
#'         rev$parent %in% "Underlying", ]
#' })
#' options(op)
#' }
#'
#' @family forecasts
#' @export
get_forecast_revisions <- function(unit = c("gbp_bn", "pct_gdp"),
                                   refresh = FALSE) {
  unit <- match.arg(unit)
  src  <- revisions_source(refresh)
  obr_result(
    read_revisions(src$path, unit), "FRD", src,
    notes = sprintf("Change in net borrowing from the forecast before, %s. Positive is more borrowing.",
                    if (unit == "gbp_bn") "GBP billion" else "per cent of GDP")
  )
}
