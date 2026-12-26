# The forecasts database as a table: forecasts down the side, years across.

# "March 2024" as a number that sorts by date, or NA. The OBR sometimes says
# Spring for March and Autumn for its November or October forecast.
forecast_date_to_index <- function(date_str) {
  parts <- strsplit(as.character(date_str), " ", fixed = TRUE)
  vapply(parts, function(p) {
    if (length(p) != 2L || !grepl("^(19|20)[0-9]{2}$", p[2L])) return(NA_integer_)
    m <- match(tolower(p[1L]), c(tolower(month.name), "spring", "autumn"))
    if (is.na(m)) return(NA_integer_)
    m <- c(1:12, 3L, 11L)[m]
    as.integer(p[2L]) * 12L + m
  }, integer(1L), USE.NAMES = FALSE)
}

#' Build a wide real-time panel of OBR forecasts
#'
#' Turns the output of [get_forecasts()] into a table with one row per
#' forecast (e.g. `"March 2024"`) and one column per year being forecast
#' (e.g. `"2024-25"`). This is how the OBR's own database is laid out: read
#' down a column to see how the forecast for one year changed.
#'
#' @param series Character. Series to return; see [list_forecast_series()].
#'   Defaults to `"PSNB"`.
#' @param refresh Logical. If `TRUE`, download again even if a cached copy
#'   exists. Defaults to `FALSE`.
#' @param order_chronologically Logical. If `TRUE` (the default), rows run
#'   from the earliest forecast to the latest. If `FALSE`, they are in the
#'   order of the OBR's sheet.
#'
#' @return An `obr_tbl` whose first column, `forecast_date`, is character and
#'   whose other columns are numeric, one per year. `NA` means that forecast
#'   did not cover that year.
#'
#' @examples
#' \donttest{
#' op <- options(obr.cache_dir = tempdir())
#' try({
#'   panel <- obr_forecast_panel("PSNB")
#'   # Every forecast of borrowing in 2024-25
#'   panel[, c("forecast_date", "2024-25")]
#' })
#' options(op)
#' }
#'
#' @family forecasts
#' @export
obr_forecast_panel <- function(series = "PSNB",
                               refresh = FALSE,
                               order_chronologically = TRUE) {
  fc    <- get_forecasts(series = series, refresh = refresh)
  prov  <- attr(fc, "obr_provenance")
  dates <- unique(fc$forecast_date)
  if (order_chronologically) dates <- dates[order(forecast_date_to_index(dates))]
  years <- sort(unique(fc$period))

  wide <- matrix(NA_real_, length(dates), length(years),
                 dimnames = list(NULL, years))
  wide[cbind(match(fc$forecast_date, dates), match(fc$period, years))] <- fc$value

  new_obr_tbl(
    data        = data.frame(forecast_date = dates, wide, check.names = FALSE,
                             stringsAsFactors = FALSE),
    publication = prov$publication,
    vintage     = prov$vintage,
    source_url  = prov$source_url,
    retrieved   = prov$retrieved,
    file_md5    = prov$file_md5,
    notes       = sprintf("Forecasts of %s, one row per forecast and one column per year.",
                          series)
  )
}
