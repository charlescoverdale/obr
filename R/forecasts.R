# Historical Official Forecasts Database: every fiscal event's forecast of a
# series, one row per event and one column per year.

forecasts_source <- function(refresh = FALSE) {
  obr_newest(
    "historical_forecasts", "Historical Official Forecasts Database",
    function(links) database_addresses("historical-official-forecasts-database", links),
    refresh = refresh
  )
}

# The series the package offers: sheet, a pattern for sheets whose name has a
# pound sign, unit, and the databank sheet and series that hold its outturn.
FORECAST_SERIES <- list(
  PSNB = list(
    sheet = "\u00a3PSNB", pattern = "^.PSNB$", unit = c("level", "gbp_bn"),
    outturn = c("cash", "Public sector net borrowing"),
    description = "Public sector net borrowing (GBP billion)"
  ),
  PSNB_pct = list(
    sheet = "PSNB", unit = c("pct", "pct"),
    outturn = c("gdp", "Public sector net borrowing"),
    description = "Public sector net borrowing (% of GDP)"
  ),
  PSND = list(
    sheet = "PSND", unit = c("pct", "pct"),
    outturn = c("gdp", "Public sector net debt"),
    description = "Public sector net debt (% of GDP)"
  ),
  receipts = list(
    sheet = "\u00a3PSCR", pattern = "^.PSCR$", unit = c("level", "gbp_bn"),
    outturn = c("cash", "Public sector current receipts"),
    description = "Public sector current receipts (GBP billion)"
  ),
  receipts_pct = list(
    sheet = "PSCR", unit = c("pct", "pct"),
    outturn = c("gdp", "Public sector current receipts"),
    description = "Public sector current receipts (% of GDP)"
  ),
  expenditure = list(
    sheet = "\u00a3TME", pattern = "^.TME$", unit = c("level", "gbp_bn"),
    outturn = c("cash", "Total managed expenditure"),
    description = "Total managed expenditure (GBP billion)"
  ),
  expenditure_pct = list(
    sheet = "TME", unit = c("pct", "pct"),
    outturn = c("gdp", "Total managed expenditure"),
    description = "Total managed expenditure (% of GDP)"
  ),
  GDP = list(
    sheet = "NGDP", unit = c("level", "gbp_bn"),
    outturn = c("cash", "Nominal GDP (\u00a3 billion)"),
    description = "Nominal GDP (GBP billion)"
  ),
  real_GDP = list(
    sheet = "UKGDP", unit = c("yoy_pct", "pct"),
    description = "Real GDP growth (%), calendar years"
  ),
  CPI = list(
    sheet = "CPI", unit = c("yoy_pct", "pct"),
    description = "CPI inflation (%), calendar years"
  )
)

# In every edition so far the July 1997 Budget, the first after the 1997
# election, is labelled "July 1996", straight after "November 1996". Left
# alone, two forecasts would share a date.
hfd_fix_forecast_dates <- function(dates) {
  i <- which(dates == "July 1996")
  if (length(i) == 2L && i[2L] > 1L && dates[i[2L] - 1L] == "November 1996") {
    dates[i[2L]] <- "July 1997"
  }
  dates
}

# Read one sheet. Returns a data frame of forecasts and the outturn row the
# OBR puts underneath.
read_forecast_sheet <- function(cells) {
  periods <- lapply(seq_len(nrow(cells)), function(i) as_periods(cells[i, ]))
  year_row <- which(vapply(periods, function(p) sum(!is.na(p$period)), 1L) >= 5L)
  if (length(year_row) == 0L) return(NULL)
  year_row <- year_row[[1L]]
  per   <- periods[[year_row]]
  pcols <- which(!is.na(per$period))

  # "October 2018**" and "December-20121" elsewhere in the file: a footnote
  # must not hide a row
  label <- cells[, 1L]
  label <- sub("^([A-Za-z]+)[ -]+((19|20)[0-9]{2})([0-9*\u2020]*)$", "\\1 \\2", label)
  is_date <- !is.na(forecast_date_to_index(label)) & seq_along(label) > year_row
  outturn <- grep("^Outturn data", label)
  if (!any(is_date)) return(NULL)

  read_row <- function(i) {
    value <- cell_number(cells[i, pcols])
    data.frame(row = i, period = per$period[pcols],
               period_type = per$period_type[pcols], value = value,
               stringsAsFactors = FALSE)[!is.na(value), ]
  }
  dates <- hfd_fix_forecast_dates(label[is_date])
  forecast <- do.call(rbind, lapply(which(is_date), read_row))
  forecast$forecast_date <- dates[match(forecast$row, which(is_date))]
  list(forecast = forecast,
       outturn = if (length(outturn)) read_row(outturn[[1L]]) else NULL)
}

# The October 2026 edition gives 13 series, borrowing and debt among them,
# the 2024-25 outturn again for 2025-26. No two years of outturn agree to
# every digit, so a repeat is a mistake in the file.
warn_repeated_outturn <- function(outturn, series, edition) {
  n <- NROW(outturn)
  if (n < 2L || outturn$value[[n]] != outturn$value[[n - 1L]]) return(invisible())
  year <- outturn$period[(n - 1L):n]
  value <- round(outturn$value[[n]], 1L)
  cli::cli_warn(c(
    "The {edition} forecasts database gives {series} for {year[[2L]]} the same value as {year[[1L]]} ({value}).",
    "i" = "That is a mistake in the OBR's file. It affects the {year[[2L]]} value of the newest forecast, which is outturn. {.fn get_public_finances} has the outturn."
  ), class = "obr_repeated_outturn")
}

#' List available forecast series
#'
#' Returns a data frame of the series names [get_forecasts()] accepts, the
#' sheet of the OBR's Historical Official Forecasts Database each comes from,
#' and what it is. The database has about a hundred more sheets, mostly
#' individual taxes, spending lines and economic variables since 2010.
#'
#' @return A data frame with columns `series`, `sheet`, and `description`.
#'
#' @examples
#' list_forecast_series()
#'
#' @family forecasts
#' @export
list_forecast_series <- function() {
  data.frame(
    series = names(FORECAST_SERIES),
    sheet  = vapply(FORECAST_SERIES, `[[`, "", "sheet", USE.NAMES = FALSE),
    description = vapply(FORECAST_SERIES, `[[`, "", "description", USE.NAMES = FALSE),
    stringsAsFactors = FALSE
  )
}

#' Get every official forecast of a series
#'
#' Downloads (and caches) the OBR's Historical Official Forecasts Database
#' and returns the forecast of one series made at each fiscal event, in tidy
#' long format: one row per event and year. The longest series start in 1970.
#' Forecasts before June 2010 were made by HM Treasury.
#'
#' @details
#' Each forecast is on the definitions of its day, so a change between two
#' events can be a reclassification rather than a new judgement.
#'
#' The first year or two of a forecast are often already over when it is
#' published, and hold the outturn or estimate of the time.
#' [obr_actual_vs_forecast()] leaves these out.
#'
#' The OBR also lists a restated March 2019 forecast and a supplementary
#' March 2020 one as memo items under some series. They are not returned.
#' The database labels the July 1997 Budget "July 1996"; this is corrected.
#'
#' @param series Character. The series to return, by default `"PSNB"`
#'   (public sector net borrowing in GBP billion). [list_forecast_series()]
#'   lists them.
#' @param refresh Logical. If `TRUE`, download again even if a cached copy
#'   exists. Defaults to `FALSE`.
#'
#' @return An `obr_tbl` with columns:
#' \describe{
#'   \item{forecast_date}{When the forecast was published, e.g. `"March 2024"`}
#'   \item{period}{The year being forecast: a fiscal year such as `"2024-25"`,
#'     or a calendar year for `"real_GDP"` and `"CPI"`}
#'   \item{period_type}{`"fiscal_year"` or `"calendar_year"`}
#'   \item{series}{Series name as supplied}
#'   \item{metric_type}{`"level"` for amounts, `"pct"` for shares of GDP and
#'     `"yoy_pct"` for real GDP growth and CPI inflation}
#'   \item{value}{The forecast (numeric)}
#'   \item{unit}{`"gbp_bn"` or `"pct"`}
#' }
#'
#' @examples
#' \donttest{
#' op <- options(obr.cache_dir = tempdir())
#' try({
#'   psnb <- get_forecasts("PSNB")
#'
#'   # Every forecast of borrowing in 2024-25
#'   psnb[psnb$period == "2024-25", ]
#' })
#' options(op)
#' }
#'
#' @family forecasts
#' @export
get_forecasts <- function(series = "PSNB", refresh = FALSE) {
  series <- match.arg(series, choices = names(FORECAST_SERIES))
  meta   <- FORECAST_SERIES[[series]]

  src   <- forecasts_source(refresh)
  sheet <- resolve_sheet_name(src$path, meta$sheet, meta$pattern)
  read  <- read_forecast_sheet(read_sheet_cells(src$path, sheet))
  if (is.null(read)) {
    cli::cli_abort(c(
      "The sheet {.val {sheet}} of the forecasts database could not be read.",
      "i" = "The OBR may have changed its layout. Please file an issue at https://github.com/charlescoverdale/obr/issues."
    ), call = NULL)
  }
  warn_repeated_outturn(read$outturn, series, src$vintage %||% "current")

  fc  <- read$forecast
  out <- data.frame(
    forecast_date = fc$forecast_date,
    period        = fc$period,
    period_type   = fc$period_type,
    series        = series,
    metric_type   = meta$unit[[1L]],
    value         = fc$value,
    unit          = meta$unit[[2L]],
    stringsAsFactors = FALSE
  )
  if (anyDuplicated(out[c("forecast_date", "period")])) {
    cli::cli_warn("The sheet {.val {sheet}} has two forecasts with the same date.")
  }
  obr_result(out, "HFD", src)
}
