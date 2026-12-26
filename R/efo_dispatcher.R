# get_efo_table(): one table of the EFO detailed forecast tables, from any
# edition that has it. The reading is in efo_sheet.R, the downloading in
# download.R and the list of tables in efo_catalogue.R.

#' Get an EFO detailed forecast table
#'
#' Downloads (and caches) the workbook that holds a table of the OBR's
#' \emph{Economic and Fiscal Outlook} (EFO) detailed forecast tables and
#' returns the table in tidy long format. [obr_efo_catalogue()] lists the
#' tables.
#'
#' @details
#' **Which series a row belongs to.** Many tables repeat the same row or
#' column name under several headings: Table 6.1 has "Consumption" for
#' central government, local government and the Bank of England, and Table
#' 1.7 has "CPI" twice, as a growth rate and as an index. `heading` holds
#' the headings a row sits under, outermost first and joined by `" > "`, or
#' `""` if it has none. Use `heading` and `series` together, or `series`
#' with `unit`, to pick one series.
#'
#' **Units.** `unit` and `metric_type` come from the sheet: the label if it
#' states a unit, otherwise the nearest heading, the unit line or the title.
#' For the few series whose unit the OBR leaves to the reader (hours worked,
#' oil prices) the package supplies it.
#'
#' **Quarters and years.** Most economy tables have quarterly, calendar-year
#' and fiscal-year rows. The default is the quarterly rows where there are
#' any, and every row otherwise. Use `period_type` for the others. The
#' annual rows are the OBR's own, not sums or averages made here.
#'
#' **Editions.** The economy tables can be read from March 2020 and the
#' fiscal tables from March 2024 ([obr_efo_vintages()] shows which edition
#' has which). `table_id` means the same table in every edition, even where
#' the OBR numbered it differently. Labels are kept as published, so a
#' series can change its name between editions.
#'
#' **Corrections.** Where the OBR has plainly mistyped a year, as in the
#' rent growth table of October 2026 ("2028-29", "2023-30", "2030-31"), it is
#' put right with a message. The electricity price is in pounds per
#' megawatt-hour in every edition, although editions before October 2026
#' head it "Pence per MWh".
#'
#' @param table_id Character. The table, e.g. `"6.5"` or `"1.7"`. See
#'   [obr_efo_catalogue()].
#' @param vintage Optional EFO edition, e.g. `"October 2024"`. If `NULL`,
#'   the edition set with [obr_pin()] or, without one, the newest.
#' @param refresh Logical. If `TRUE`, download again even if a cached copy
#'   exists. Defaults to `FALSE`.
#' @param period_type Which rows to return: `"quarter"`, `"calendar_year"`,
#'   `"fiscal_year"` or `"all"`. The default, `NULL`, returns the quarterly
#'   rows if the table has any and every row if not.
#'
#' @return An `obr_tbl` with columns `period`, `period_type`, `series`,
#'   `metric_type`, `value`, `unit` and `heading`. Table 6.4 also has
#'   `sub_sector`. `period_type` is `"academic_year"` or
#'   `"october_september_year"` in the few tables on those years. The sheet's
#'   own title is in the `notes` of [obr_provenance()].
#'
#'   `NULL`, with a warning, if the edition does not have the table or its
#'   sheet holds only a reference to the EFO report.
#'
#' @examples
#' \donttest{
#' op <- options(obr.cache_dir = tempdir())
#' try({
#'   # Components of net borrowing
#'   get_efo_table("6.5")
#'
#'   # CPI inflation by category, by calendar year
#'   get_efo_table("1.19", period_type = "calendar_year")
#'
#'   # Table 6.1 has the same rows for each part of the public sector
#'   spending <- get_efo_table("6.1")
#'   spending[spending$series == "Consumption", ]
#'
#'   # An earlier edition
#'   get_efo_table("6.5", vintage = "October 2024")
#' })
#' options(op)
#' }
#'
#' @family EFO
#' @export
get_efo_table <- function(table_id, vintage = NULL, refresh = FALSE,
                          period_type = NULL) {
  if (!is.character(table_id) || length(table_id) != 1L || is.na(table_id)) {
    cli::cli_abort("{.arg table_id} must be a single character string.")
  }
  wanted <- c("quarter", "calendar_year", "fiscal_year", "all")
  if (!is.null(period_type)) period_type <- match.arg(period_type, wanted)

  meta <- efo_catalogue_lookup(table_id)
  src  <- efo_source(meta$file, vintage = vintage, refresh = refresh)
  edition <- src$vintage %||% "This"

  table <- read_efo_table(src$path, meta)
  if (is.null(table)) {
    cli::cli_warn(c(
      "The {edition} edition does not have table {table_id} ({meta$title}).",
      "i" = "Its tables are listed on the {.val Contents} sheet of {.file {src$path}}."
    ))
    return(NULL)
  }
  if (!is.na(table$pointer)) {
    cli::cli_warn(c(
      "Table {table_id} ({meta$title}) has no numbers in the {edition} edition.",
      "i" = "The sheet says: {.emph {table$pointer}}."
    ))
    return(NULL)
  }
  if (is.null(table$data)) {
    cli::cli_abort(c(
      "Table {table_id} of the {edition} edition could not be read.",
      "i" = "The OBR may have changed its layout. Please file an issue at https://github.com/charlescoverdale/obr/issues."
    ))
  }

  number <- sub(" .*$", "", table$title)
  if (table$sheet != table_id) {
    cli::cli_inform(c(
      "i" = "{meta$title} (table {table_id}) is table {number} in the {edition} edition."
    ))
  }

  data <- pick_periods(table$data, period_type, table_id)
  obr_result(data, "EFO", src, notes = paste("OBR table", table$title))
}

# Keep the rows of one period type; quarterly by default if there are any.
pick_periods <- function(data, period_type, table_id) {
  have <- unique(data$period_type)
  if (is.null(period_type)) period_type <- if ("quarter" %in% have) "quarter" else "all"
  if (period_type == "all") return(data)
  if (!period_type %in% have) {
    cli::cli_abort(c(
      "Table {table_id} has no {.val {period_type}} rows.",
      "i" = "It has {.val {have}}."
    ), call = NULL)
  }
  data <- data[data$period_type == period_type, ]
  rownames(data) <- NULL
  data
}
