# The Economic and Fiscal Outlook's detailed forecast tables. The list of
# tables is in efo_tables.R and the reading in efo_sheet.R.

#' Get a table from the OBR's detailed forecast
#'
#' Reads one of the detailed forecast tables that come with the *Economic and
#' Fiscal Outlook* (EFO), the OBR's forecast at each Budget and spring
#' forecast. [obr_efo_catalogue()] lists the tables.
#'
#' **Editions.** The newest EFO is the default, so the same code gives
#' different numbers after the next one. Name the edition with `vintage` to
#' make an analysis repeatable. The fiscal tables can be read from March 2024
#' and the economy tables from March 2020. `table_id` means the same table in
#' every edition, even where the OBR numbered it differently, but series keep
#' the names they had, which sometimes change. All the editions are at
#' <https://obr.uk/efo/>.
#'
#' The exception is Table 6.6, on the Bank of England's Asset Purchase
#' Facility, where the OBR changed the contents. Up to November 2025 it is the
#' lifetime cost, in March 2026 the run-off of the gilts held, and in October
#' 2026 the payments from HM Treasury to the Bank. Those payments are negative
#' numbers in the first and positive in the last.
#'
#' **One name, several series.** Many tables use a name more than once. Table
#' 1.7 has "CPI" as a growth rate and as an index, and Table 6.1 has
#' "Consumption" for central government, local government and the Bank of
#' England. `heading` holds the headings a row sits under, outermost first and
#' joined by `" > "`. Use it, or `unit`, together with `series`.
#'
#' **Quarters and years.** Most economy tables have rows for quarters,
#' calendar years and financial years. You get the quarters where there are
#' any, and every row otherwise; `period_type` gives the others. The annual
#' figures are the OBR's own.
#'
#' **Units.** These come from the sheet: the label if it states a unit,
#' otherwise the nearest heading, the line above the numbers or the title. For
#' the few series whose unit the OBR leaves to the reader, such as oil prices,
#' the package supplies it.
#'
#' **Corrections.** Where the OBR has plainly mistyped a year ("2028-29",
#' "2023-30", "2030-31"), it is put right with a message. The electricity price
#' is in pounds per megawatt-hour in every edition, although those before
#' October 2026 head it "Pence per MWh".
#'
#' **Growth on what.** The quarterly growth rates in Table 1.15 are on the
#' quarter before up to March 2024 and on a year earlier since October 2024. The
#' OBR heads both "Growth rates". `metric_type` tells them apart.
#'
#' **Index base years.** Some of the OBR's headings name the wrong year, and they
#' are passed on as they are. In Table 1.7 the two deflators headed "2016=100"
#' from November 2020 to November 2023 are 100 in 2018 or 2019, and private
#' rentals headed "2016 = 100" since November 2025 are 100 in 2015. In Table 1.6
#' the "2008Q1=100" series have 2008 = 100 in the calendar years and 2008-09 = 100
#' in the financial years. Look for the year where the index is 100. Growth worked
#' out within one `period_type` is not affected.
#'
#' **A growth rate that is not one.** Table 1.15 lists "Equilibrium unemployment
#' rate" under its growth rates. The numbers are the growth of the share of the
#' labour force that is in work, one minus that rate, so that the parts add up to
#' the growth of potential output. They are therefore negative when unemployment
#' goes up. The OBR does not say so in the table.
#'
#' @param table_id The table, as text: `"6.5"` or `"1.7"`. See
#'   [obr_efo_catalogue()].
#' @param vintage The EFO edition, such as `"October 2024"`. `NULL`, the
#'   default, is the newest. An edition that cannot be downloaded is an error,
#'   never replaced by another.
#' @param refresh If `TRUE`, download the file again even if there is a saved
#'   copy.
#' @param period_type The rows to return: `"quarter"`, `"calendar_year"`,
#'   `"fiscal_year"` or `"all"`. `NULL`, the default, is the quarters if the
#'   table has any and every row if not.
#'
#' @return An [obr_tbl] with one row for each series and period, and columns:
#' \describe{
#'   \item{period}{Such as `"2026Q4"`, `"2026"` or `"2026-27"`.}
#'   \item{period_type}{`"quarter"`, `"calendar_year"` or `"fiscal_year"`. Two
#'     tables have their own: `"academic_year"` for student entrants (6.8) up to
#'     March 2025, and `"october_september_year"` for Table 6.6 in March 2026.}
#'   \item{series}{The OBR's name for the row or column.}
#'   \item{metric_type}{`"level"`, `"index"`, `"yoy_pct"` (growth on a year
#'     earlier), `"qoq_pct"` (growth on the quarter before, in Table 1.15 up to
#'     March 2024), `"pct"` or `"pct_pts"` (percentage points).}
#'   \item{value}{The number.}
#'   \item{unit}{Such as `"gbp_bn"` (GBP billion), `"pct"`, `"index"` or
#'     `"count_k"` (thousands).}
#'   \item{heading}{The headings above the series, or `""`.}
#'   \item{sub_sector}{In Table 6.4 only.}
#' }
#' A table that the edition does not have, or has only as a reference to the
#' EFO report, is an error.
#'
#' @examples
#' \donttest{
#' op <- options(obr.cache_dir = tempdir())
#' try({
#'   # How borrowing adds up, in one edition
#'   get_efo_table("6.5", vintage = "October 2024")
#'
#'   # CPI inflation by financial year
#'   prices <- get_efo_table("1.7", period_type = "fiscal_year")
#'   prices[prices$series == "CPI" & prices$metric_type == "yoy_pct", ]
#' })
#' options(op)
#' }
#'
#' @family EFO
#' @export
get_efo_table <- function(table_id, vintage = NULL, refresh = FALSE, period_type = NULL) {
  tables <- efo_catalogue_table()
  if (!is.character(table_id) || length(table_id) != 1L || !table_id %in% tables$table_id) {
    cli::cli_abort(c(
      "{.arg table_id} must be the number of one table, as text, such as {.val 6.5}.",
      "i" = "{.fn obr_efo_catalogue} lists the tables."
    ))
  }
  meta <- tables[tables$table_id == table_id, ]
  name <- paste0("efo_", meta$file)
  check_vintage(vintage, name)
  check_flag(refresh, "refresh")
  if (!is.null(period_type)) {
    check_choice(period_type, c("quarter", "calendar_year", "fiscal_year", "all"), "period_type")
  }

  src     <- obr_workbook(name, vintage, refresh)
  edition <- src$vintage
  table   <- read_efo_table(src$path, meta, edition)
  if (table$sheet != table_id) {
    cli::cli_inform(c("i" = "{meta$title} (table {table_id}) is on sheet {table$sheet} in the {edition} edition."))
  }

  data <- table$data
  have <- unique(data$period_type)
  if (is.null(period_type)) period_type <- if ("quarter" %in% have) "quarter" else "all"
  if (period_type != "all") {
    if (!period_type %in% have) {
      cli::cli_abort("Table {table_id} has no {.val {period_type}} rows. {.arg period_type} can be {.or {.val {c(have, 'all')}}}.")
    }
    data <- data[data$period_type == period_type, ]
  }
  new_obr_tbl(data, "Economic and Fiscal Outlook", src, notes = paste("Table", table$title))
}

#' List the tables in the OBR's detailed forecast
#'
#' The tables that [get_efo_table()] can read: `r sum(efo_catalogue_table()$file == "aggregates")`
#' on the public finances and `r sum(efo_catalogue_table()$file == "economy")` on the economy.
#' The OBR's separate workbooks on receipts, spending, policy and debt interest
#' are not covered.
#'
#' `table_id` is the OBR's own number from March 2025 onwards. Tables 6.11 and
#' 6.15 have numbers in the March 2024 edition only: since then their sheets
#' just refer to the EFO report.
#'
#' @return A data frame with one row for each table, and columns:
#' \describe{
#'   \item{table_id}{The number to use, as text.}
#'   \item{file}{The workbook: `"aggregates"` (public finances) or
#'     `"economy"`.}
#'   \item{section}{Theme, such as `"Labour"` or `"Debt"`.}
#'   \item{title}{What the table holds.}
#'   \item{layout, default_metric_type, default_unit}{For the package's own
#'     use: how the sheet is laid out, and the unit of a series whose sheet
#'     states none.}
#' }
#'
#' @examples
#' tables <- obr_efo_catalogue()
#' tables[tables$section == "Debt", c("table_id", "title")]
#'
#' @family EFO
#' @export
obr_efo_catalogue <- function() {
  out <- efo_catalogue_table()
  out[names(out) != "title_pattern"]
}

#' Get the headroom against the stability rule
#'
#' The surplus on the current budget in each year of a forecast, from Table
#' 6.5 of the *Economic and Fiscal Outlook* (EFO). The government's stability
#' rule asks for a surplus in the target year, so the number for that year is
#' the "headroom" that people talk about at a Budget. Positive means the rule
#' is met with room to spare; negative means it is missed.
#'
#' **The target year.** Under the Charter for Budget Responsibility of Autumn
#' 2025 it is 2029-30, until that is the third year of the forecast. From then
#' on it is the third year of each forecast. October 2026 is the first
#' forecast in which 2029-30 is the third year, counting from the year after
#' the forecast is made. Pass the year as `target_year` to have it marked. The
#' function does not choose one, because the rules change: check the Charter
#' that was in force at the time.
#'
#' **Two editions to be careful with.** In March 2024 the main rule was a
#' different one: debt had to fall as a share of GDP in the fifth year. The
#' headroom quoted then, GBP 8.9 billion, was against that rule, and is not in
#' this table. In March 2026 the OBR did not judge the rules, because it now
#' does so once a year, at the Budget. The surplus is still in its table.
#'
#' **The sign.** The OBR's table shows a surplus up to November 2025 and a
#' deficit from March 2026. The result here is a surplus in every edition.
#'
#' @param vintage The EFO edition, from `"March 2024"` on, such as `"March
#'   2026"`. `NULL`, the default, is the newest.
#' @param target_year Optional financial year, such as `"2029-30"`, to mark in
#'   the result. It must be one that the forecast covers.
#' @param refresh If `TRUE`, download the file again even if there is a saved
#'   copy.
#'
#' @return An [obr_tbl] with one row for each financial year, and columns
#'   `period`, `period_type`, `series` (`"Current budget surplus"`),
#'   `metric_type`, `value` (GBP billion), `unit` and, if `target_year` is
#'   given, `is_target_year`.
#'
#' @examples
#' \donttest{
#' op <- options(obr.cache_dir = tempdir())
#' try({
#'   margin <- obr_headroom(target_year = "2029-30")
#'   margin[margin$is_target_year, ]
#' })
#' options(op)
#' }
#'
#' @family EFO
#' @export
obr_headroom <- function(vintage = NULL, target_year = NULL, refresh = FALSE) {
  check_vintage(vintage, "efo_aggregates")
  check_fiscal_year(target_year, "target_year")
  check_flag(refresh, "refresh")

  out  <- get_efo_table("6.5", vintage = vintage, refresh = refresh)
  from <- attr(out, "source")
  out  <- out[out$series %in% c("Current budget deficit", "Surplus on current budget"), ]
  if (nrow(out) == 0L || anyDuplicated(out$period)) {
    stop_layout(sprintf("the current budget balance in Table 6.5 of the %s edition", from$vintage))
  }
  deficit    <- out$series == "Current budget deficit"
  out$value  <- ifelse(deficit, -out$value, out$value)
  out$series <- "Current budget surplus"
  out <- out[order(out$period), names(out) != "heading"]
  rownames(out) <- NULL

  if (!is.null(target_year)) {
    out$is_target_year <- out$period == as_periods(target_year)$period
    if (!any(out$is_target_year)) {
      cli::cli_abort("{.arg target_year} must be a year in the {from$vintage} forecast: {.or {.val {out$period}}}.")
    }
  }
  attr(out, "source")$notes <- "Current budget balance from Table 6.5; positive is a surplus."
  out
}
