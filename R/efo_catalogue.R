# Catalogue of every detailed-forecast table the package can fetch from the
# EFO Aggregates and EFO Economy workbooks. Each row says where the table
# lives, what shape it has, and what units / metric type to default to.
#
# Layouts:
#   quarterly_wide   - cols: blank, period (e.g. "2008Q1"), one column per
#                      series. Headers may span multiple rows.
#   quarterly_single - cols: blank, period, single value. Used for one-series
#                      tables like Nominal GDP (1.4), output gap (1.14).
#   annual_year_wide - cols: blank, blank, year columns ("2020", "2021"...).
#                      Series names in col 2, values in cols 3+.
#   fiscal_year_wide - cols: blank, blank, fiscal-year columns ("2024-25"...).
#                      Series names in col 2 (flat or with "of which:" sub-
#                      indentation in col 3+). The parser flattens hierarchy
#                      so each row carries the full path as the series name.
#   cross_reference  - sheet holds only a pointer to a table in the EFO
#                      report. Returns NULL (with a warning quoting the
#                      pointer) rather than data.

efo_catalogue_table <- function() {
  # Table numbers are those of March 2025 onwards. `title_pattern` finds the
  # table in an edition that numbers it differently. The default unit is for
  # series whose sheet states none; tables that mix units have no default.
  rows <- list(
    # ------------------------------------------------------------------
    # Economy workbook (sections 1.x)
    # ------------------------------------------------------------------
    list("1.1", "economy", "GDP", "GDP expenditure components (chain-linked volumes)", "quarterly_wide",
         "level", "gbp_bn", "GDP expenditure components .*volume"),
    list("1.2", "economy", "GDP", "GDP expenditure components (current prices)", "quarterly_wide",
         "level", "gbp_bn", "GDP expenditure components .*current"),
    list("1.3", "economy", "GDP", "GDP income components", "quarterly_wide",
         "level", "gbp_bn", "GDP income components"),
    list("1.4", "economy", "GDP", "Nominal GDP (non-seasonally adjusted)", "quarterly_single",
         "level", "gbp_bn", "^1\\.[0-9]+ Nominal GDP"),
    list("1.5", "economy", "GDP", "Per person", "quarterly_wide",
         NA_character_, NA_character_, "Per (capita|person)$"),
    list("1.6", "economy", "Labour", "Labour market", "quarterly_wide",
         NA_character_, NA_character_, "Labour market$"),
    list("1.7", "economy", "Inflation", "Inflation", "quarterly_wide",
         NA_character_, NA_character_, "^1\\.[0-9]+ Inflation$"),
    list("1.8", "economy", "Trade", "Balance of payments", "quarterly_wide",
         NA_character_, NA_character_, "Balance of payments"),
    list("1.9", "economy", "Markets", "Market-derived assumptions (rates, FX, oil, equities)", "quarterly_wide",
         NA_character_, NA_character_, "Market-derived assumptions"),
    list("1.10", "economy", "Sectors", "Financial balances by sector", "quarterly_wide",
         "pct", "pct", "Financial balances by sector"),
    list("1.11", "economy", "Households", "Household balance sheets and lending", "quarterly_wide",
         NA_character_, NA_character_, "Household balance sheet, PNFC"),
    list("1.11b", "economy", "Households", "Household balance sheet (unsecured debt)", "quarterly_wide",
         NA_character_, NA_character_, "unsecured household debt"),
    list("1.12", "economy", "Households", "Household disposable income", "quarterly_wide",
         NA_character_, NA_character_, "Household disposable income"),
    list("1.13", "economy", "Wages", "National Living Wage (and National Minimum Wage)", "annual_year_wide",
         "level", "gbp_per_hour", "National (Minimum|Living) Wage"),
    list("1.14", "economy", "Cycle", "OBR central estimate of the output gap", "quarterly_single",
         "pct", "pct", "central estimate of the output gap"),
    list("1.15", "economy", "Cycle", "Potential output forecast", "quarterly_wide",
         NA_character_, NA_character_, "Potential output forecast"),
    list("1.16", "economy", "Housing", "Housing market", "quarterly_wide",
         NA_character_, NA_character_, "Housing market"),
    list("1.17", "economy", "Households", "Household debt-servicing costs", "quarterly_wide",
         NA_character_, NA_character_, "Household debt.servicing costs"),
    list("1.18", "economy", "Housing", "Eligible rent growth assumptions", "fiscal_year_wide",
         "yoy_pct", "pct", "Eligible rent growth"),
    list("1.19", "economy", "Inflation", "CPI category inflation", "quarterly_wide",
         "yoy_pct", "pct", "CPI category inflation"),
    list("1.19b", "economy", "Inflation", "CPI category weights", "annual_period_wide",
         "level", "weight", "CPI category weights"),
    list("1.20", "economy", "Markets", "Electricity price forecast", "quarterly_single",
         NA_character_, NA_character_, "Electricity price forecast"),
    # ------------------------------------------------------------------
    # Aggregates workbook (sections 6.x)
    # ------------------------------------------------------------------
    list("6.1", "aggregates", "Expenditure", "Breakdown of expenditure forecast by sector and economic category", "fiscal_year_wide",
         "level", "gbp_bn", "Breakdown of expenditure forecast"),
    list("6.2", "aggregates", "Receipts", "Breakdown of receipts forecast by sector and economic category", "fiscal_year_wide",
         "level", "gbp_bn", "Breakdown of receipts forecast"),
    list("6.3", "aggregates", "Aggregates", "General government transactions by economic category", "fiscal_year_wide",
         "level", "gbp_bn", "General government transactions"),
    list("6.4", "aggregates", "Aggregates", "Public sector transactions by sub-sector and economic category", "subsector_matrix",
         "level", "gbp_bn", "Public sector transactions by sub-sector"),
    list("6.5", "aggregates", "Aggregates", "Components of net borrowing", "fiscal_year_wide",
         "level", "gbp_bn", "Components of net borrowing"),
    list("6.6", "aggregates", "APF", "Asset Purchase Facility", "fiscal_year_wide",
         "level", "gbp_bn", "Asset Pu(r)?chase Facility|APF|Cash transfers from HM Treasury"),
    list("6.7", "aggregates", "ONS", "Inconsistencies between OBR forecasts and ONS outturns", "fiscal_year_wide",
         "level", "gbp_bn", "Inconsistencies between OBR forecasts"),
    list("6.8", "aggregates", "Students", "Student entrants", "fiscal_year_wide",
         NA_character_, NA_character_, "Student entrant"),
    list("6.9", "aggregates", "Students", "Net flow of student loans and repayments", "fiscal_year_wide",
         "level", "gbp_bn", "net flow of student loans"),
    list("6.10", "aggregates", "Students", "Proxy for prevailing market rates (student loan interest cap)", "quarterly_indented",
         "pct", "pct", "prevailing market rates"),
    list("6.11", "aggregates", "Debt", "Public sector net debt changes", "cross_reference",
         NA_character_, NA_character_, "Public sector net debt: "),
    list("6.12", "aggregates", "Debt", "Total gross financing", "fiscal_year_wide",
         "level", "gbp_bn", "Total gross financing"),
    list("6.13", "aggregates", "Debt", "Composition of public sector net debt", "fiscal_year_wide",
         "pct", "pct", "Composition of public sector net debt"),
    list("6.14", "aggregates", "Debt", "Composition of public sector net worth", "fiscal_year_wide",
         "pct", "pct", "Composition of public sector net worth"),
    list("6.15", "aggregates", "Debt", "Reconciliation of PSNCR and CGNCR", "cross_reference",
         NA_character_, NA_character_, "Reconciliation of PSNCR"),
    list("6.16", "aggregates", "Debt", "Central government debt interest by financing component", "fiscal_year_wide",
         "level", "gbp_bn", "debt interest payments by financing"),
    list("6.17", "aggregates", "Debt", "Outstanding stocks, debt interest payments and effective rates", "fiscal_year_wide",
         "level", "gbp_bn", "outstanding stocks")
  )

  cols <- c("table_id", "file", "section", "title",
            "layout", "default_metric_type", "default_unit", "title_pattern")
  out <- as.data.frame(do.call(rbind, lapply(rows, function(r) {
    stats::setNames(as.data.frame(r, stringsAsFactors = FALSE), cols)
  })))
  rownames(out) <- NULL
  out
}

#' List the EFO detailed forecast tables this package can read
#'
#' Returns a data frame of the detailed forecast tables in the OBR's
#' \emph{Economic and Fiscal Outlook} that [get_efo_table()] can read: 17
#' from the fiscal (Aggregates) workbook and 22 from the Economy workbook.
#' The receipts, expenditure, policy and debt interest workbooks are not
#' covered.
#'
#' @details
#' `table_id` is the OBR's own numbering from March 2025 onwards. Earlier
#' editions number some economy tables differently: household disposable
#' income is 1.12 here and 1.13 in October 2024. [get_efo_table()] finds a
#' table by its title, so `table_id` means the same table in every edition,
#' and says so when that edition gives it another number.
#'
#' Tables 6.11 and 6.15 have numbers only in the March 2024 edition. Since
#' then their sheets only refer to a table in the EFO report, and
#' [get_efo_table()] returns `NULL` with a warning.
#'
#' @return A data frame with columns:
#' \describe{
#'   \item{table_id}{The table's identifier, e.g. `"6.5"` or `"1.7"`.}
#'   \item{file}{The workbook it is in: `"aggregates"` or `"economy"`.}
#'   \item{section}{Theme, e.g. `"GDP"`, `"Labour"`, `"Debt"`.}
#'   \item{title}{What the table holds.}
#'   \item{layout}{How the sheet is laid out, for the package's own use.}
#'   \item{default_metric_type,default_unit}{What a series gets when the
#'     OBR's sheet does not state its unit. `NA` for tables that mix units.}
#'   \item{title_pattern}{Regular expression that finds the table's title.}
#' }
#'
#' @examples
#' head(obr_efo_catalogue())
#'
#' # All tables in the Debt section
#' tables <- obr_efo_catalogue()
#' tables[tables$section == "Debt", c("table_id", "title")]
#'
#' @family EFO
#' @export
obr_efo_catalogue <- function() {
  efo_catalogue_table()
}

# Internal: look up a single row of the catalogue by table id.
efo_catalogue_lookup <- function(table_id) {
  known <- efo_catalogue_table()
  hit <- known[known$table_id == table_id, , drop = FALSE]
  if (nrow(hit) == 0L) {
    cli::cli_abort(c(
      "Unknown EFO table id {.val {table_id}}.",
      "i" = "{.fn obr_efo_catalogue} lists the tables."
    ), call = NULL)
  }
  hit[1L, ]
}
