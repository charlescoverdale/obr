# Comparing two editions of an EFO table, and forecasts with outturn.

# The table id for a `what` value: a shortcut or any id in the catalogue.
compare_table_id <- function(what) {
  shortcut <- c(fiscal = "6.5", inflation = "1.7", labour = "1.6",
                output_gap = "1.14")
  if (what %in% names(shortcut)) return(shortcut[[what]])
  if (what %in% efo_catalogue_table()$table_id) return(what)
  cli::cli_abort(c(
    "Unknown {.arg what} value: {.val {what}}.",
    "i" = "Use {.or {.val {names(shortcut)}}}, or a table id from {.fn obr_efo_catalogue}, e.g. {.val 6.13}."
  ), call = NULL)
}

# Labels as compared between editions, which differ in capitals and spacing:
# "CPI (2015 = 100)" and "CPI (2015=100)".
match_label <- function(x) gsub(" ?= ?", "=", tolower(x))

#' Compare two EFO vintages
#'
#' Gets the same EFO table from two editions and returns the values side by
#' side with the revision, `value_b - value_a`.
#'
#' @details
#' Rows are matched on period, series, heading and unit, ignoring capitals.
#' Only rows in both editions are returned. Series that are in one edition
#' and not the other, because the OBR added, dropped or renamed them, are
#' counted in a message. For instance the current budget balance is "Surplus
#' on current budget" up to November 2025 and "Current budget deficit" since;
#' [obr_headroom()] gives it on one basis.
#'
#' An index is only matched with an index on the same base. When the OBR
#' moves its base year, compare the growth rates.
#'
#' @param vintage_a,vintage_b EFO editions, e.g. `"October 2024"` and
#'   `"March 2026"`. [obr_efo_vintages()] shows which edition has which
#'   tables.
#' @param what The table to compare: `"fiscal"` (Table 6.5, the default),
#'   `"inflation"` (1.7), `"labour"` (1.6), `"output_gap"` (1.14), or any
#'   `table_id` from [obr_efo_catalogue()], e.g. `"6.13"`.
#' @param refresh Logical. If `TRUE`, download again even if cached copies
#'   exist. Defaults to `FALSE`.
#' @param period_type Which rows to compare, as in [get_efo_table()]. By
#'   default the quarterly rows if the table has any and every row if not.
#'
#' @return An `obr_tbl` with columns `period`, `period_type`, `series`,
#'   `metric_type`, `unit`, `heading`, `value_a`, `value_b` and `revision`
#'   (`value_b - value_a`), plus `sub_sector` for Table 6.4. Labels are those
#'   of `vintage_b`. The provenance is that of `vintage_b`, with the other
#'   edition in the `notes`.
#'
#' @examples
#' \donttest{
#' op <- options(obr.cache_dir = tempdir())
#' try({
#'   change <- obr_compare_vintages("March 2026", "October 2026")
#'   change[change$series == "Net borrowing", ]
#'
#'   # Annual inflation forecasts
#'   obr_compare_vintages("March 2026", "October 2026",
#'                        what = "inflation", period_type = "calendar_year")
#'
#'   # Any other table, here debt interest
#'   obr_compare_vintages("March 2026", "October 2026", what = "6.16")
#' })
#' options(op)
#' }
#'
#' @family forecasts
#' @export
obr_compare_vintages <- function(vintage_a, vintage_b,
                                 what = "fiscal",
                                 refresh = FALSE,
                                 period_type = NULL) {
  if (!is.character(what) || length(what) != 1L || is.na(what)) {
    cli::cli_abort("{.arg what} must be a single character string.")
  }
  check_vintage(vintage_a)
  check_vintage(vintage_b)
  table_id <- compare_table_id(what)

  a <- get_efo_table(table_id, vintage_a, refresh, period_type)
  b <- get_efo_table(table_id, vintage_b, refresh, period_type)
  if (is.null(a) || is.null(b)) {
    missing <- c(vintage_a, vintage_b)[c(is.null(a), is.null(b))]
    cli::cli_abort(
      "Table {table_id} cannot be compared: there is nothing to read in the {.val {missing}} edition{?s}.",
      call = NULL
    )
  }
  prov_a <- obr_provenance(a)
  prov_b <- obr_provenance(b)
  a <- as.data.frame(a)
  b <- as.data.frame(b)

  key <- function(d) {
    id <- d[c("period", "period_type", "metric_type", "unit")]
    id$series  <- match_label(d$series)
    id$heading <- match_label(d$heading)
    if (!is.null(d$sub_sector)) id$sub_sector <- match_label(d$sub_sector)
    do.call(paste, c(id, sep = "\r"))
  }
  key_a <- key(a)
  key_b <- key(b)
  if (anyDuplicated(key_a) || anyDuplicated(key_b)) {
    twice <- unique(c(a$series[duplicated(key_a)], b$series[duplicated(key_b)]))
    cli::cli_abort(c(
      "Table {table_id} has more than one row for the same period under {.val {twice}}, so the editions cannot be matched.",
      "i" = "Please file an issue at https://github.com/charlescoverdale/obr/issues."
    ), call = NULL)
  }

  at  <- match(key_b, key_a)
  out <- b[!is.na(at), setdiff(names(b), "value")]
  out$value_a  <- a$value[at[!is.na(at)]]
  out$value_b  <- b$value[!is.na(at)]
  out$revision <- out$value_b - out$value_a

  series_of <- function(d) {
    unique(paste(match_label(d$heading), match_label(d$series), d$unit, sep = "\r"))
  }
  only_a <- setdiff(series_of(a), series_of(b))
  only_b <- setdiff(series_of(b), series_of(a))
  if (nrow(out) == 0L) {
    cli::cli_abort(
      "Table {table_id} has no row in common between {vintage_a} and {vintage_b}.",
      call = NULL
    )
  }
  if (length(only_a) || length(only_b)) {
    names_of <- function(x) unique(vapply(strsplit(x, "\r", fixed = TRUE), `[[`, "", 2L))
    msg <- "Some series are not in both editions, so are left out:"
    if (length(only_a)) msg <- c(msg, "*" = "only in {vintage_a} ({length(only_a)}): {.val {names_of(only_a)}}")
    if (length(only_b)) msg <- c(msg, "*" = "only in {vintage_b} ({length(only_b)}): {.val {names_of(only_b)}}")
    cli::cli_inform(msg)
  }

  new_obr_tbl(
    data        = out,
    publication = prov_b$publication,
    vintage     = prov_b$vintage,
    source_url  = prov_b$source_url,
    retrieved   = prov_b$retrieved,
    file_md5    = prov_b$file_md5,
    notes       = sprintf(
      "value_a is %s (%s), value_b is %s; revision = value_b - value_a.",
      prov_a$vintage, prov_a$source_url, prov_b$vintage
    )
  )
}

# The first calendar year of the fiscal year a date falls in.
fiscal_start <- function(index) {
  # index is year * 12 + month, with January 1
  year  <- (index - 1L) %/% 12L
  month <- (index - 1L) %% 12L + 1L
  year - (month < 4L)
}

#' Compare OBR forecasts with outturn
#'
#' Matches every forecast of a fiscal series ([get_forecasts()]) with what
#' happened, from the OBR's Public Finances Databank ([get_public_finances()]),
#' and works out the error.
#'
#' @details
#' Only real forecasts of years that have since ended are returned. A
#' forecast for a year that was already over when it was published is left
#' out, because the database holds the outturn of the time there. So are
#' years the databank still marks as forecast.
#'
#' `horizon` counts fiscal years from the one the forecast was made in: 0 is
#' the year in progress, 1 the next. A March 2024 forecast of 2024-25 has
#' horizon 1 and an October 2024 one horizon 0.
#'
#' Outturn is on today's definitions and each forecast on those of its day.
#' For a series that has been redefined, part of the error is
#' reclassification.
#'
#' @param series The series: `"PSNB"` (the default), `"PSNB_pct"`, `"PSND"`,
#'   `"receipts"`, `"receipts_pct"`, `"expenditure"`, `"expenditure_pct"` or
#'   `"GDP"` (nominal). [list_forecast_series()] says what each is. The
#'   databank has no outturn for `"real_GDP"` and `"CPI"`.
#' @param refresh Logical. If `TRUE`, download again even if cached copies
#'   exist. Defaults to `FALSE`.
#'
#' @return An `obr_tbl`, earliest forecast first, with columns:
#' \describe{
#'   \item{forecast_date}{When the forecast was published}
#'   \item{period,period_type}{The fiscal year forecast}
#'   \item{series,unit}{The series, and `"gbp_bn"` or `"pct"` (of GDP)}
#'   \item{horizon}{Fiscal years between the forecast and the year}
#'   \item{value_forecast,value_actual}{Forecast and outturn}
#'   \item{error}{`value_forecast - value_actual`}
#' }
#' The provenance is that of the forecasts, with the databank in the `notes`.
#'
#' @examples
#' \donttest{
#' op <- options(obr.cache_dir = tempdir())
#' try({
#'   errors <- obr_actual_vs_forecast("PSNB")
#'
#'   # How the forecast for 2024-25 moved towards the outturn
#'   errors[errors$period == "2024-25", ]
#'
#'   # Average size of the year-ahead error since 2010
#'   ahead <- errors[errors$horizon == 1 & errors$period >= "2010-11", ]
#'   mean(abs(ahead$error))
#' })
#' options(op)
#' }
#'
#' @family forecasts
#' @export
obr_actual_vs_forecast <- function(series = c("PSNB", "PSNB_pct", "PSND",
                                              "receipts", "receipts_pct",
                                              "expenditure", "expenditure_pct",
                                              "GDP"),
                                   refresh = FALSE) {
  series <- match.arg(series)
  meta   <- FORECAST_SERIES[[series]]

  # The database's own mistake for 2025-26 is in a year that is left out here
  fc <- withCallingHandlers(
    get_forecasts(series, refresh = refresh),
    obr_repeated_outturn = function(w) invokeRestart("muffleWarning")
  )
  src    <- databank_source(refresh)
  actual <- read_databank(src$path, meta$outturn[[1L]])
  actual <- actual[actual$series == meta$outturn[[2L]] & !actual$is_forecast %in% TRUE, ]
  if (nrow(actual) == 0L) {
    cli::cli_abort("The {src$vintage} databank has no outturn for {.val {meta$outturn[[2L]]}}.",
                   call = NULL)
  }

  prov <- obr_provenance(fc)
  fc   <- as.data.frame(fc)
  made <- forecast_date_to_index(fc$forecast_date)
  horizon <- as.integer(substr(fc$period, 1L, 4L)) - fiscal_start(made)
  at   <- match(fc$period, actual$period)
  keep <- !is.na(at) & horizon >= 0L

  out <- data.frame(
    forecast_date  = fc$forecast_date,
    period         = fc$period,
    period_type    = fc$period_type,
    series         = fc$series,
    unit           = fc$unit,
    horizon        = as.integer(horizon),
    value_forecast = fc$value,
    value_actual   = actual$value[at],
    error          = fc$value - actual$value[at],
    stringsAsFactors = FALSE
  )[keep, ]
  out <- out[order(made[keep], out$period), ]

  new_obr_tbl(
    data        = out,
    publication = prov$publication,
    vintage     = prov$vintage,
    source_url  = prov$source_url,
    retrieved   = prov$retrieved,
    file_md5    = prov$file_md5,
    notes       = sprintf(
      "error = value_forecast - value_actual. Outturn from the %s databank (%s).",
      src$vintage, src$url
    )
  )
}
