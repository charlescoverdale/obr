# The Historical Official Forecasts Database: one sheet for each series, one
# row for each forecast and one column for each year.

# The series the package offers: sheet, metric_type, unit and description.
FORECAST_SERIES <- list(
  PSNB            = c("\u00a3PSNB", "level", "gbp_bn", "Public sector net borrowing (GBP billion)"),
  PSNB_pct        = c("PSNB", "pct", "pct", "Public sector net borrowing (% of GDP)"),
  PSND            = c("PSND", "pct", "pct", "Public sector net debt (% of GDP)"),
  receipts        = c("\u00a3PSCR", "level", "gbp_bn", "Public sector current receipts (GBP billion)"),
  receipts_pct    = c("PSCR", "pct", "pct", "Public sector current receipts (% of GDP)"),
  expenditure     = c("\u00a3TME", "level", "gbp_bn", "Total managed expenditure (GBP billion)"),
  expenditure_pct = c("TME", "pct", "pct", "Total managed expenditure (% of GDP)"),
  GDP             = c("NGDP", "level", "gbp_bn", "Nominal GDP (GBP billion)"),
  real_GDP        = c("UKGDP", "yoy_pct", "pct", "Real GDP growth (%), calendar years"),
  CPI             = c("CPI", "yoy_pct", "pct", "CPI inflation (%), calendar years")
)

# Read one sheet. Returns the forecasts, and the outturn row the OBR puts
# underneath, or NULL if the layout is not as expected.
read_forecast_sheet <- function(cells) {
  periods  <- lapply(seq_len(nrow(cells)), function(i) as_periods(cells[i, ]))
  year_row <- which(vapply(periods, function(p) sum(!is.na(p$period)), 1L) >= 5L)
  if (length(year_row) == 0L) return(NULL)
  year_row <- year_row[[1L]]
  per   <- periods[[year_row]]
  pcols <- which(!is.na(per$period))

  # "October 2018**" and "December-20121": a footnote must not hide a row
  label <- sub("^([A-Za-z]+)[ -]+((19|20)[0-9]{2})([0-9*\u2020]*)$", "\\1 \\2", cells[, 1L])
  rows  <- which(!is.na(edition_number(label)) & seq_along(label) > year_row)
  if (length(rows) == 0L) return(NULL)

  # In every edition so far the July 1997 Budget is labelled "July 1996",
  # straight after "November 1996". Left alone, two forecasts share a date.
  dates <- label[rows]
  twice <- which(dates == "July 1996")
  if (length(twice) == 2L && dates[twice[2L] - 1L] == "November 1996") dates[twice[2L]] <- "July 1997"

  read_row <- function(i, date) {
    value <- cell_number(cells[i, pcols])
    keep  <- !is.na(value)
    data.frame(forecast_date = rep(date, sum(keep)), period = per$period[pcols][keep],
               period_type = per$period_type[pcols][keep], value = value[keep],
               stringsAsFactors = FALSE)
  }
  outturn <- grep("^Outturn data", label)
  list(forecast = do.call(rbind, Map(read_row, rows, dates)),
       outturn  = if (length(outturn)) read_row(outturn[[1L]], "Outturn"))
}

# The October 2026 edition gives 13 series, borrowing and debt among them, the
# 2024-25 outturn again for 2025-26. No two years agree to every digit, so a
# repeat is a mistake in the file.
warn_repeated_outturn <- function(outturn, series, edition) {
  n <- NROW(outturn)
  if (n < 2L || outturn$value[[n]] != outturn$value[[n - 1L]]) return(invisible())
  year <- outturn$period[(n - 1L):n]
  cli::cli_warn(c(
    "The {edition} forecasts database gives {series} for {year[[2L]]} the same value as {year[[1L]]} ({round(outturn$value[[n]], 1)}).",
    "i" = "That is a mistake in the OBR's file. It affects the {year[[2L]]} value of the newest forecast, which is outturn. {.fn get_public_finances} has the outturn."
  ), call = NULL)
}

#' List the series that have a history of forecasts
#'
#' The series that [get_forecasts()] and [obr_forecast_panel()] can return.
#' The OBR's file has about a hundred more sheets, mostly single taxes,
#' spending lines and economic variables since 2010.
#'
#' @return A data frame with columns `series` (the name to use), `sheet` (the
#'   sheet in the OBR's file) and `description`.
#'
#' @examples
#' list_forecast_series()
#'
#' @family forecasts
#' @export
list_forecast_series <- function() {
  field <- function(i) vapply(FORECAST_SERIES, `[[`, "", i, USE.NAMES = FALSE)
  data.frame(series = names(FORECAST_SERIES), sheet = field(1L), description = field(4L),
             stringsAsFactors = FALSE)
}

#' Get every official forecast of a series
#'
#' The forecast of one series made at each Budget or similar event, from the
#' OBR's Historical Official Forecasts Database. The longest series start in
#' 1970. Forecasts before June 2010 were made by HM Treasury.
#'
#' `get_forecasts()` has one row for each forecast and year.
#' `obr_forecast_panel()` has one row for each forecast and one column for each
#' year, as in the OBR's file: read down a column to see how the forecast for
#' one year changed.
#'
#' Two things to know before comparing forecasts:
#' * Each is on the definitions of its day, so a change can come from how
#'   something is counted and not from a new view. Before November 1994,
#'   borrowing is the public sector borrowing requirement, and receipts and
#'   spending are the cash totals of general government. Before 1998, real GDP
#'   is at factor cost.
#' * The first year or two of a forecast are often over by the time it is
#'   published, and hold the outturn or estimate of the time.
#'
#' The OBR also lists a restated March 2019 forecast and a supplementary March
#' 2020 one under some series; they are left out. The July 1997 Budget is
#' labelled "July 1996" in the file; this is corrected.
#'
#' @param series The series, by default `"PSNB"` (public sector net borrowing
#'   in GBP billion). [list_forecast_series()] lists them.
#' @param refresh If `TRUE`, download the file again even if there is a saved
#'   copy.
#' @param order_chronologically If `TRUE`, the rows run from the earliest
#'   forecast to the latest. If `FALSE`, they are in the order of the OBR's
#'   sheet.
#'
#' @return `get_forecasts()` returns an [obr_tbl] with columns:
#' \describe{
#'   \item{forecast_date}{When the forecast was published, such as `"March 2024"`.}
#'   \item{period}{The year being forecast: a financial year such as
#'     `"2024-25"`, or a calendar year for `"real_GDP"` and `"CPI"`.}
#'   \item{period_type}{`"fiscal_year"` or `"calendar_year"`.}
#'   \item{series}{The series asked for.}
#'   \item{metric_type}{`"level"` for amounts, `"pct"` for shares of GDP, and
#'     `"yoy_pct"` for real GDP growth and CPI inflation.}
#'   \item{value}{The forecast.}
#'   \item{unit}{`"gbp_bn"` (GBP billion) or `"pct"`.}
#' }
#' `obr_forecast_panel()` returns an [obr_tbl] with `forecast_date` and a
#' numeric column for each year. `NA` means that the forecast did not cover the
#' year.
#'
#' There is a warning if the file repeats one year's outturn for the next, as
#' the October 2026 edition does.
#'
#' @examples
#' \donttest{
#' op <- options(obr.cache_dir = tempdir())
#' try({
#'   # Every forecast of borrowing in 2024-25
#'   borrowing <- get_forecasts("PSNB")
#'   borrowing[borrowing$period == "2024-25", ]
#'
#'   panel <- obr_forecast_panel("PSNB")
#'   tail(panel[c("forecast_date", "2024-25", "2025-26", "2026-27")])
#' })
#' options(op)
#' }
#'
#' @family forecasts
#' @export
get_forecasts <- function(series = "PSNB", refresh = FALSE) {
  check_choice(series, names(FORECAST_SERIES), "series")
  check_flag(refresh, "refresh")
  meta  <- FORECAST_SERIES[[series]]
  src   <- obr_workbook("historical_forecasts", refresh = refresh)
  read  <- read_forecast_sheet(read_sheet_cells(src$path, find_sheet(src$path, meta[[1L]])))
  if (is.null(read)) stop_layout(sprintf("the sheet \"%s\" of the forecasts database", meta[[1L]]))
  warn_repeated_outturn(read$outturn, series, src$vintage)

  out <- data.frame(
    read$forecast[c("forecast_date", "period", "period_type")],
    series      = series,
    metric_type = meta[[2L]],
    value       = read$forecast$value,
    unit        = meta[[3L]],
    stringsAsFactors = FALSE
  )
  if (anyDuplicated(out[c("forecast_date", "period")])) {
    stop_layout(sprintf("the sheet \"%s\" of the forecasts database: two forecasts have the same date", meta[[1L]]))
  }
  new_obr_tbl(out, "Historical Official Forecasts Database", src)
}

#' @rdname get_forecasts
#' @export
obr_forecast_panel <- function(series = "PSNB", refresh = FALSE, order_chronologically = TRUE) {
  check_choice(series, names(FORECAST_SERIES), "series")
  check_flag(refresh, "refresh")
  check_flag(order_chronologically, "order_chronologically")
  long  <- get_forecasts(series, refresh)
  dates <- unique(long$forecast_date)
  if (order_chronologically) dates <- dates[order(edition_number(dates))]
  years <- sort(unique(long$period))
  wide  <- matrix(NA_real_, length(dates), length(years), dimnames = list(NULL, years))
  wide[cbind(match(long$forecast_date, dates), match(long$period, years))] <- long$value

  out <- data.frame(forecast_date = dates, wide, check.names = FALSE, stringsAsFactors = FALSE)
  attr(out, "source") <- c(attr(long, "source"),
                                   list(notes = paste("Forecasts of", series)))
  class(out) <- class(long)
  out
}
