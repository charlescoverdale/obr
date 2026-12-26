# Welfare Trends Report: charts and tables.
# Each WTR has its own theme, so its chart numbering is not stable across
# editions. The October 2024 report is the one on incapacity benefits; the
# June 2026 report is on fraud and error and has no spending or caseload
# charts at all. Resolving "the latest WTR" therefore returned the wrong
# charts under the right names. The incapacity functions are pinned to the
# October 2024 edition, and read_welfare_chart() checks each chart title.
WTR_INCAPACITY_URL      <- "https://obr.uk/download/welfare-trends-report-october-2024-charts-and-tables/"
WTR_INCAPACITY_FILENAME <- "welfare_trends_october_2024.xlsx"

wtr_source <- function(refresh = FALSE) {
  obr_fetch(WTR_INCAPACITY_URL, WTR_INCAPACITY_FILENAME, refresh,
            label = "the Welfare Trends Report (October 2024)")
}

# The data behind one chart. The title is in row 2 of column 2, and below the
# picture come a row of years and a row for each series. The sheets do not
# state units, so each function gives them: `units` is a named list of
# c(metric_type, unit), and `other` covers the rest.
read_welfare_chart <- function(path, sheet, title_pattern, units) {
  cells <- read_sheet_cells(path, resolve_sheet_name(path, sheet))
  file_issue <- "The OBR may have changed the workbook. Please file an issue at https://github.com/charlescoverdale/obr/issues."

  # The OBR numbers charts by their place in the report, so make sure this is
  # the right one.
  title <- if (all(dim(cells) >= 2L)) cells[2L, 2L] else NA_character_
  if (is.na(title) || !grepl(title_pattern, title, ignore.case = TRUE)) {
    cli::cli_abort(c(
      "Sheet {.val {sheet}} of the Welfare Trends Report does not hold the expected chart.",
      "i" = "Expected a title matching {.val {title_pattern}}; found {.val {title}}.",
      "i" = file_issue
    ), call = NULL)
  }

  fiscal   <- lapply(seq_len(nrow(cells)), function(i) as_periods(cells[i, ]))
  n_years  <- vapply(fiscal, function(p) sum(p$period_type %in% "fiscal_year"), 1L)
  year_row <- which.max(n_years)
  pcols    <- which(fiscal[[year_row]]$period_type %in% "fiscal_year")
  rows     <- which(!is.na(cells[, 2L]) & seq_len(nrow(cells)) > year_row)
  out <- bind_long(lapply(rows, function(i) {
    value  <- cell_number(cells[i, pcols])
    keep   <- !is.na(value)
    series <- strip_footnotes(cells[i, 2L])
    unit   <- units[[series]] %||% units[["other"]]
    obr_long(fiscal[[year_row]]$period[pcols][keep], "fiscal_year", series,
             value[keep], unit[[2L]], unit[[1L]])
  }))
  if (is.null(out) || nrow(out) == 0L) {
    cli::cli_abort(c("Sheet {.val {sheet}} of the Welfare Trends Report has no data.",
                     "i" = file_issue), call = NULL)
  }
  out
}

PCT_GDP <- list(other = c("pct", "pct"))

#' Get working-age welfare spending
#'
#' Annual working-age welfare spending as a share of GDP, split into
#' incapacity benefits and other spending, from Chart 1.3 of the OBR's October
#' 2024 Welfare Trends Report.
#'
#' The data run from 1978-79 to 2028-29, so the last years are forecasts, made
#' in 2024. That report is the OBR's latest on incapacity benefits. Later ones
#' cover other subjects and do not update the chart.
#'
#' @param refresh Logical. If `TRUE`, re-download even if a cached copy
#'   exists. Defaults to `FALSE`.
#'
#' @return An `obr_tbl` with columns `period`, `period_type`, `series`,
#'   `metric_type`, `value` and `unit`. Values are per cent of GDP
#'   (`metric_type` and `unit` are `"pct"`).
#'
#' @examples
#' \donttest{
#' op <- options(obr.cache_dir = tempdir())
#' try({
#'   welfare <- get_welfare_spending()
#'   welfare[welfare$series == "Working-age incapacity benefits spending" &
#'             welfare$period >= "2000-01", ]
#' })
#' options(op)
#' }
#'
#' @family welfare
#' @export
get_welfare_spending <- function(refresh = FALSE) {
  src <- wtr_source(refresh)
  obr_result(read_welfare_chart(src$path, "C1.3", "working-age spending", PCT_GDP),
             "WTR", src, notes = "Per cent of GDP")
}

#' Get incapacity benefits spending by type
#'
#' Annual spending on each incapacity benefit as a share of GDP, from Chart
#' 1.1 of the OBR's October 2024 Welfare Trends Report.
#'
#' The data run from 1978-79 to 2028-29, so the last years are forecasts, made
#' in 2024. The seven benefits are sickness benefit, invalidity benefit,
#' severe disablement allowance, incapacity benefit, income support for
#' incapacity, employment and support allowance, and the health part of
#' universal credit. An eighth series, `"Incapacity benefits (total)"`, is
#' their sum, so leave it out before adding up.
#'
#' @inheritParams get_welfare_spending
#'
#' @return An `obr_tbl` with columns `period`, `period_type`, `series` (the
#'   benefit), `metric_type`, `value` and `unit`. Values are per cent of GDP
#'   (`metric_type` and `unit` are `"pct"`).
#'
#' @examples
#' \donttest{
#' op <- options(obr.cache_dir = tempdir())
#' try({
#'   ib <- get_incapacity_spending()
#'   unique(ib$series)
#' })
#' options(op)
#' }
#'
#' @family welfare
#' @export
get_incapacity_spending <- function(refresh = FALSE) {
  src <- wtr_source(refresh)
  obr_result(read_welfare_chart(src$path, "C1.1", "incapacity benefits spending", PCT_GDP),
             "WTR", src, notes = "Per cent of GDP")
}

#' Get incapacity benefit caseloads
#'
#' How many people claim an incapacity benefit, in thousands and as a share
#' of the working-age population, for 2008-09 to 2023-24. From Chart 3.1 of
#' the OBR's October 2024 Welfare Trends Report.
#'
#' @inheritParams get_welfare_spending
#'
#' @return An `obr_tbl` with columns `period`, `period_type`, `series`,
#'   `metric_type`, `value` and `unit`. `"Claimants"` is in thousands
#'   (`unit` is `"count_k"`) and `"Share of working age population"` is a
#'   percentage (`"pct"`).
#'
#' @examples
#' \donttest{
#' op <- options(obr.cache_dir = tempdir())
#' try({
#'   cases <- get_incapacity_caseloads()
#'   cases[cases$series == "Claimants", ]
#' })
#' options(op)
#' }
#'
#' @family welfare
#' @export
get_incapacity_caseloads <- function(refresh = FALSE) {
  src <- wtr_source(refresh)
  units <- list(Claimants = c("level", "count_k"), other = c("pct", "pct"))
  obr_result(read_welfare_chart(src$path, "C3.1", "incapacity benefits caseload", units),
             "WTR", src)
}
