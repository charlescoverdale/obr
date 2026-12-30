# The Public Finances Databank: fiscal years down the side, series across the
# top, outturn first and the latest forecast after it.

read_databank <- function(path, sheet) {
  cells <- read_sheet_cells(path, find_sheet(path, sheet))
  what  <- sprintf("the sheet \"%s\" of the Public Finances Databank", sheet)

  n_years <- apply(cells, 2L, function(x) sum(as_periods(x)$period_type %in% "fiscal_year"))
  if (length(n_years) == 0L || max(n_years) < 10L) stop_layout(what)
  ycol  <- which.max(n_years)
  years <- as_periods(cells[, ycol])$period
  rows  <- which(as_periods(cells[, ycol])$period_type %in% "fiscal_year")
  vcols <- setdiff(seq_len(ncol(cells)), seq_len(ycol))

  # Above the first year are the unit, group headings, series names, ONS codes
  # and derivations. The names are the first of the fullest rows.
  above <- cells[seq_len(rows[[1L]] - 1L), , drop = FALSE]
  names_row <- which.max(rowSums(!is.na(above[, vcols, drop = FALSE])))
  if (length(names_row) == 0L) stop_layout(what)
  series <- strip_footnotes(above[names_row, ])
  line   <- first_unit_line(above[seq_len(names_row), ])

  # The first forecast year is in a note: "Forecast years from 2026-27 are
  # consistent with the OBR Economic and fiscal outlook forecast"
  note  <- grep("^Forecast years", cells, value = TRUE, ignore.case = TRUE)
  first <- regmatches(note, regexpr("[0-9]{4}-[0-9]{2}", note))[1L]
  if (is.na(first)) {
    cli::cli_warn("The databank does not say where its forecast starts, so {.field is_forecast} is {.val {NA}}.")
  }

  meta <- list(table_id = "databank", default_metric_type = "level", default_unit = "gbp_bn")
  out <- bind_long(lapply(vcols[!is.na(series[vcols])], function(j) {
    value <- cell_number(cells[rows, j])
    keep  <- !is.na(value)
    unit  <- series_unit(meta, series[[j]], line = line)
    obr_long(years[rows][keep], "fiscal_year", series[[j]], value[keep], unit)
  }))
  if (is.null(out)) stop_layout(what)
  out$is_forecast <- out$period >= first  # fiscal years sort as text
  warn_repeated_rows(out, what)
  out
}

databank <- function(sheet, refresh, call = rlang::caller_env()) {
  check_flag(refresh, "refresh", call)
  src <- obr_workbook("public_finances_databank", refresh = refresh)
  new_obr_tbl(read_databank(src$path, sheet), "Public Finances Databank", src)
}

# One aggregate under a short name.
databank_series <- function(name, short, refresh, call = rlang::caller_env()) {
  out <- databank("Aggregates (\u00a3bn)", refresh, call)
  out <- out[out$series == name, ]
  if (nrow(out) == 0L) {
    cli::cli_abort(c(
      "The databank has no series called {.val {name}}.",
      "i" = "The OBR may have renamed it. {.fn get_public_finances} returns every series."
    ), call = call)
  }
  out$series <- short
  rownames(out) <- NULL
  out
}

#' Get every aggregate in the Public Finances Databank
#'
#' Receipts, spending, borrowing and debt in their various measures, nominal
#' GDP, the output gap and the GDP deflator, by financial year. The longest
#' series start in 1946-47.
#'
#' The databank joins outturn from the Office for National Statistics to the
#' forecast in the latest *Economic and Fiscal Outlook*. `is_forecast` marks
#' the forecast years, going by the OBR's note on the sheet. For history only,
#' use `x[!x$is_forecast, ]`.
#'
#' Outturn is revised, and the databank catches up only when the OBR next issues
#' it. The ONS has newer figures every month: `ons_get("DZLS")` in the ons package
#' gives borrowing.
#'
#' @param refresh If `TRUE`, download the file again even if there is a saved
#'   copy.
#'
#' @return An [obr_tbl] with one row for each series and year, and columns:
#' \describe{
#'   \item{period}{Financial year, such as `"2024-25"`.}
#'   \item{period_type}{`"fiscal_year"`.}
#'   \item{series}{The OBR's name for the series.}
#'   \item{metric_type}{`"level"`, or `"pct"` for the output gap and `"index"`
#'     for the GDP deflator.}
#'   \item{value}{The number.}
#'   \item{unit}{`"gbp_bn"` (GBP billion), or `"pct"` for the output gap and
#'     `"index"` for the GDP deflator.}
#'   \item{is_forecast}{`TRUE` for the years the OBR forecasts. `NA`, with a
#'     warning, if the sheet no longer says where the forecast starts.}
#' }
#'
#' @examples
#' \donttest{
#' op <- options(obr.cache_dir = tempdir())
#' try({
#'   finances <- get_public_finances()
#'   unique(finances$series)
#' })
#' options(op)
#' }
#'
#' @family public finances
#' @export
get_public_finances <- function(refresh = FALSE) {
  databank("Aggregates (\u00a3bn)", refresh)
}

#' Get public sector net borrowing, net debt or total spending
#'
#' Three headline series from the Public Finances Databank, by financial year
#' to the end of the latest forecast, in GBP billion. Borrowing and spending
#' start in 1946-47, and debt in 1974-75.
#' * `get_psnb()`: public sector net borrowing, known as the deficit. A
#'   negative number is a surplus.
#' * `get_psnd()`: public sector net debt at the end of March.
#' * `get_expenditure()`: total managed expenditure, the broadest measure of
#'   government spending.
#'
#' @inheritParams get_public_finances
#'
#' @return An [obr_tbl] with the columns described in
#'   [get_public_finances()]. `series` is `"PSNB"`, `"PSND"` or `"TME"`, in GBP
#'   billion. In [get_forecasts()], `"PSND"` is a share of GDP.
#'
#' @examples
#' \donttest{
#' op <- options(obr.cache_dir = tempdir())
#' try({
#'   borrowing <- get_psnb()
#'   # The latest years that are not a forecast
#'   tail(borrowing[!borrowing$is_forecast, ])
#' })
#' options(op)
#' }
#'
#' @family public finances
#' @export
get_psnb <- function(refresh = FALSE) {
  databank_series("Public sector net borrowing", "PSNB", refresh)
}

#' @rdname get_psnb
#' @export
get_psnd <- function(refresh = FALSE) {
  databank_series("Public sector net debt", "PSND", refresh)
}

#' @rdname get_psnb
#' @export
get_expenditure <- function(refresh = FALSE) {
  databank_series("Total managed expenditure", "TME", refresh)
}

#' Get public sector receipts by tax
#'
#' What each tax and other source of income brings in, by financial year from
#' 1999-00 to the end of the latest forecast, in GBP billion. The last two
#' series, "Public sector current receipts" and "National accounts taxes", are
#' totals, so do not add up the whole column.
#'
#' Receipts are counted in the year the tax is due (accrued), as in the national
#' accounts, not when it is paid. HMRC's monthly figures count cash, so the two
#' differ: VAT most of all in 2020-21, when businesses could pay later.
#'
#' @inheritParams get_public_finances
#'
#' @return An [obr_tbl] with the columns described in
#'   [get_public_finances()]. `unit` is `"gbp_bn"`.
#'
#' @examples
#' \donttest{
#' op <- options(obr.cache_dir = tempdir())
#' try({
#'   receipts <- get_receipts()
#'   receipts[receipts$series == "VAT (net of VAT refunds)", ]
#' })
#' options(op)
#' }
#'
#' @family public finances
#' @export
get_receipts <- function(refresh = FALSE) {
  databank("Receipts (\u00a3bn)", refresh)
}
