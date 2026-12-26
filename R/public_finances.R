# Public Finances Databank: annual fiscal aggregates since 1946-47 with the
# latest EFO forecast on the end.

databank_source <- function(refresh = FALSE) {
  obr_newest(
    "public_finances_databank", "Public Finances Databank",
    function(links) database_addresses("public-finances-databank", links),
    refresh = refresh
  )
}

# The sheets the package reads, as name and fallback pattern.
DATABANK_SHEETS <- list(
  cash     = c("Aggregates (\u00a3bn)",         "^Aggregates \\(.{1,2}bn\\)$"),
  gdp      = c("Aggregates (per cent of GDP)", "^Aggregates \\(per ?cent of GDP\\)$"),
  receipts = c("Receipts (\u00a3bn)",           "^Receipts \\(.{1,2}bn\\)$")
)

# Read one sheet: fiscal years down the side, series across the top.
read_databank <- function(path, which = c("cash", "gdp", "receipts")) {
  which <- match.arg(which)
  name  <- DATABANK_SHEETS[[which]]
  cells <- read_sheet_cells(path, resolve_sheet_name(path, name[[1L]], name[[2L]]))
  broken <- function() {
    cli::cli_abort(c(
      "The databank sheet {.val {name[[1L]]}} could not be read.",
      "i" = "The OBR may have changed its layout. Please file an issue at https://github.com/charlescoverdale/obr/issues."
    ), call = NULL)
  }

  n_years <- apply(cells, 2L, function(x) sum(as_periods(x)$period_type %in% "fiscal_year"))
  if (length(n_years) == 0L || max(n_years) < 10L) broken()
  ycol <- which.max(n_years)
  per  <- as_periods(cells[, ycol])
  rows <- which(per$period_type %in% "fiscal_year")
  vcols <- setdiff(seq_len(ncol(cells)), seq_len(ycol))

  # Above the first year are the unit, group headings, series names, ONS codes
  # and derivations. The names are the first of the fullest rows.
  above <- cells[seq_len(rows[[1L]] - 1L), , drop = FALSE]
  names_row <- which.max(rowSums(!is.na(above[, vcols, drop = FALSE])))
  if (length(names_row) == 0L) broken()
  series <- strip_footnotes(above[names_row, ])
  line <- above[seq_len(names_row), ]
  line <- line[!is.na(line)]
  line <- c(line[vapply(line, function(x) !is.null(stated_unit(strip_footnotes(x))),
                        logical(1L))], NA_character_)[[1L]]

  meta <- list(table_id = "databank", default_metric_type = "level",
               default_unit = "gbp_bn")
  first <- first_forecast_year(cells)
  if (is.na(first)) {
    cli::cli_warn("The databank does not say where its forecast starts, so {.field is_forecast} is {.val {NA}}.")
  }
  # The per cent of GDP sheet has a column that only flags the forecast
  used <- vcols[!is.na(series[vcols]) & series[vcols] != "Forecast"]
  out <- lapply(used, function(j) {
    value <- cell_number(cells[rows, j])
    keep  <- !is.na(value)
    u <- series_unit(meta, series[[j]], line = strip_footnotes(line))
    obr_long(per$period[rows][keep], "fiscal_year", series[[j]], value[keep],
             u[[2L]], u[[1L]])
  })
  out <- bind_long(out)
  if (is.null(out)) broken()
  # Fiscal years sort as text
  out$is_forecast <- out$period >= first
  warn_repeated_rows(out, paste("The databank sheet", name[[1L]]))
  out
}

# The first forecast year, from the sheet's note: "Forecast years from
# 2026-27 are consistent with the OBR Economic and fiscal outlook forecast".
first_forecast_year <- function(cells) {
  note <- grep("^Forecast years", cells, value = TRUE, ignore.case = TRUE)
  year <- regmatches(note, regexpr("[0-9]{4}-[0-9]{2}", note))
  if (length(year)) year[[1L]] else NA_character_
}

# One aggregate under a short name.
databank_series <- function(name, short, refresh) {
  src <- databank_source(refresh)
  out <- read_databank(src$path, "cash")
  out <- out[out$series == name, ]
  if (nrow(out) == 0L) {
    cli::cli_abort(c(
      "The {src$vintage} databank has no series {.val {name}}.",
      "i" = "The OBR may have renamed it; {.fn get_public_finances} returns every series."
    ), call = NULL)
  }
  out$series <- short
  obr_result(out, "PFD", src)
}

#' Get all Public Finances Databank aggregates
#'
#' Downloads (and caches) the OBR's Public Finances Databank and returns
#' every fiscal aggregate on its GBP billion sheet in tidy long format:
#' receipts, spending, deficit and debt measures, nominal GDP, the output
#' gap and the GDP deflator. The longest series start in 1946-47.
#'
#' The databank joins outturn from the Office for National Statistics to the
#' forecast in the latest \emph{Economic and Fiscal Outlook}. `is_forecast`
#' marks the forecast years, using the OBR's note on the sheet. Leave them
#' out for a history: `x[!x$is_forecast, ]`.
#'
#' @param refresh Logical. If `TRUE`, download again even if a cached copy
#'   exists. Defaults to `FALSE`.
#'
#' @return An `obr_tbl` (a `data.frame` with provenance, see
#'   [obr_provenance()]) with columns:
#' \describe{
#'   \item{period}{Fiscal year (character, e.g. `"2024-25"`)}
#'   \item{period_type}{`"fiscal_year"`}
#'   \item{series}{Series name as published}
#'   \item{metric_type}{`"level"`, except `"pct"` for the output gap and
#'     `"index"` for the GDP deflator}
#'   \item{value}{The value (numeric)}
#'   \item{unit}{`"gbp_bn"`, except `"pct"` for the output gap (per cent of
#'     GDP) and `"index"` for the GDP deflator}
#'   \item{is_forecast}{`TRUE` for the years the OBR forecasts, `FALSE` for
#'     outturn}
#' }
#'
#' @examples
#' \donttest{
#' op <- options(obr.cache_dir = tempdir())
#' try({
#'   pf <- get_public_finances()
#'   unique(pf$series)
#'   obr_provenance(pf)
#' })
#' options(op)
#' }
#'
#' @family public finances
#' @export
get_public_finances <- function(refresh = FALSE) {
  src <- databank_source(refresh)
  obr_result(read_databank(src$path, "cash"), "PFD", src)
}

#' Get Public Sector Net Borrowing (PSNB)
#'
#' Downloads (and caches) the OBR's Public Finances Databank and returns
#' annual public sector net borrowing in GBP billion, outturn and forecast.
#' A positive value is a deficit and a negative value a surplus.
#'
#' @inheritParams get_public_finances
#'
#' @return An `obr_tbl` with the columns described in
#'   [get_public_finances()]. `series` is `"PSNB"` and `unit` is `"gbp_bn"`.
#'   Rows with `is_forecast` `TRUE` are OBR forecasts.
#'
#' @examples
#' \donttest{
#' op <- options(obr.cache_dir = tempdir())
#' try({
#'   psnb <- get_psnb()
#'   # Outturn only
#'   tail(psnb[!psnb$is_forecast, ])
#' })
#' options(op)
#' }
#'
#' @family public finances
#' @export
get_psnb <- function(refresh = FALSE) {
  databank_series("Public sector net borrowing", "PSNB", refresh)
}

#' Get Public Sector Net Debt (PSND)
#'
#' Downloads (and caches) the OBR's Public Finances Databank and returns
#' annual public sector net debt at the end of March in GBP billion, outturn
#' and forecast.
#'
#' @inheritParams get_public_finances
#'
#' @return An `obr_tbl` with the columns described in
#'   [get_public_finances()]. `series` is `"PSND"` and `unit` is `"gbp_bn"`.
#'   Rows with `is_forecast` `TRUE` are OBR forecasts.
#'
#' @examples
#' \donttest{
#' op <- options(obr.cache_dir = tempdir())
#' try({
#'   psnd <- get_psnd()
#'   # Outturn only
#'   tail(psnd[!psnd$is_forecast, ])
#' })
#' options(op)
#' }
#'
#' @family public finances
#' @export
get_psnd <- function(refresh = FALSE) {
  databank_series("Public sector net debt", "PSND", refresh)
}

#' Get Total Managed Expenditure
#'
#' Downloads (and caches) the OBR's Public Finances Databank and returns
#' annual total managed expenditure (TME), the broadest measure of UK
#' government spending, in GBP billion, outturn and forecast.
#'
#' @inheritParams get_public_finances
#'
#' @return An `obr_tbl` with the columns described in
#'   [get_public_finances()]. `series` is `"TME"` and `unit` is `"gbp_bn"`.
#'   Rows with `is_forecast` `TRUE` are OBR forecasts.
#'
#' @examples
#' \donttest{
#' op <- options(obr.cache_dir = tempdir())
#' try({
#'   tme <- get_expenditure()
#'   # Outturn only
#'   tail(tme[!tme$is_forecast, ])
#' })
#' options(op)
#' }
#'
#' @family public finances
#' @export
get_expenditure <- function(refresh = FALSE) {
  databank_series("Total managed expenditure", "TME", refresh)
}

#' Get public sector receipts by tax type
#'
#' Downloads (and caches) the OBR's Public Finances Databank and returns
#' public sector current receipts by tax in GBP billion, from 1999-00 to the
#' end of the forecast. The last two series, "Public sector current receipts"
#' and "National accounts taxes", are totals.
#'
#' @inheritParams get_public_finances
#'
#' @return An `obr_tbl` with the columns described in
#'   [get_public_finances()]. `unit` is `"gbp_bn"`. Rows with `is_forecast`
#'   `TRUE` are OBR forecasts.
#'
#' @examples
#' \donttest{
#' op <- options(obr.cache_dir = tempdir())
#' try({
#'   receipts <- get_receipts()
#'   receipts[grepl("income tax", receipts$series, ignore.case = TRUE), ]
#' })
#' options(op)
#' }
#'
#' @family public finances
#' @export
get_receipts <- function(refresh = FALSE) {
  src <- databank_source(refresh)
  obr_result(read_databank(src$path, "receipts"), "PFD", src)
}
