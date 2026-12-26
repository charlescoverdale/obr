# The two headline EFO functions, both thin wrappers over get_efo_table().

#' List available EFO economy measures
#'
#' Returns a data frame of the measures [get_efo_economy()] takes. Every
#' other economy table is available from [get_efo_table()].
#'
#' @return A data frame with columns `measure`, `sheet` (the table's
#'   identifier in [obr_efo_catalogue()]) and `description`.
#'
#' @examples
#' list_efo_economy_measures()
#'
#' @family EFO
#' @export
list_efo_economy_measures <- function() {
  data.frame(
    measure = c("labour", "inflation", "output_gap"),
    sheet   = c("1.6", "1.7", "1.14"),
    description = c(
      "Labour market: employment, unemployment, participation, hours, earnings, productivity",
      "Inflation: CPI, CPIH, RPI, rents, mortgage interest and deflators, as annual growth rates and as indices",
      "OBR central estimate of the output gap (% of potential output)"
    ),
    stringsAsFactors = FALSE
  )
}

#' Get EFO fiscal projections (net borrowing components)
#'
#' Downloads (and caches) the fiscal workbook of the OBR's \emph{Economic
#' and Fiscal Outlook} and returns the components of net borrowing (Table
#' 6.5) in tidy long format: current receipts, current expenditure,
#' depreciation, the current budget balance, investment and net borrowing.
#'
#' @details
#' Up to November 2025 the OBR published the current budget balance as
#' "Surplus on current budget" (a surplus is positive). From March 2026 it
#' is "Current budget deficit" (a deficit is positive). Labels and signs are
#' returned as published; [obr_headroom()] gives the surplus in every
#' edition.
#'
#' @inheritParams get_efo_table
#'
#' @return An `obr_tbl` in GBP billion, one row per fiscal year and series,
#'   with the columns described in [get_efo_table()]. `heading` is
#'   `"Current budget"`, `"Capital budget"` or `""`; depreciation appears
#'   under both.
#'
#' @examples
#' \donttest{
#' op <- options(obr.cache_dir = tempdir())
#' try({
#'   efo <- get_efo_fiscal()
#'   efo[efo$series == "Net borrowing", ]
#'   obr_provenance(efo)$vintage
#'
#'   # An earlier edition
#'   get_efo_fiscal(vintage = "October 2024")
#' })
#' options(op)
#' }
#'
#' @family EFO
#' @export
get_efo_fiscal <- function(refresh = FALSE, vintage = NULL) {
  get_efo_table("6.5", vintage = vintage, refresh = refresh)
}

#' Get EFO economy projections
#'
#' Downloads (and caches) the economy workbook of the OBR's \emph{Economic
#' and Fiscal Outlook} and returns one of its headline tables in tidy long
#' format: inflation (Table 1.7), the labour market (Table 1.6) or the
#' output gap (Table 1.14). Inflation and the labour market run from 2008 to
#' the end of the forecast. The output gap runs from 1972 to the newest
#' quarter with data; for the forecast of it, by fiscal year, see
#' [get_public_finances()].
#'
#' @details
#' The inflation table holds each price measure twice, as a rate of growth
#' on a year earlier and as an index. Choose with `metric_type`
#' (`"yoy_pct"` or `"index"`), or with `heading`.
#'
#' @param measure Character. `"inflation"` (the default), `"labour"` or
#'   `"output_gap"`. See [list_efo_economy_measures()].
#' @param period_type `"quarter"` (the default), `"calendar_year"`,
#'   `"fiscal_year"` or `"all"`.
#' @inheritParams get_efo_table
#'
#' @return An `obr_tbl` with the columns described in [get_efo_table()].
#'
#' @examples
#' \donttest{
#' op <- options(obr.cache_dir = tempdir())
#' try({
#'   inf <- get_efo_economy("inflation")
#'   inf[inf$series == "CPI" & inf$metric_type == "yoy_pct", ]
#'
#'   # Annual unemployment
#'   get_efo_economy("labour", period_type = "calendar_year")
#'
#'   # An earlier edition
#'   get_efo_economy("inflation", vintage = "October 2024")
#' })
#' options(op)
#' }
#'
#' @family EFO
#' @export
get_efo_economy <- function(measure = c("inflation", "labour", "output_gap"),
                            refresh = FALSE,
                            vintage = NULL,
                            period_type = "quarter") {
  measure <- match.arg(measure)
  table_id <- switch(measure,
                     "inflation"  = "1.7",
                     "labour"     = "1.6",
                     "output_gap" = "1.14")
  get_efo_table(table_id, vintage = vintage, refresh = refresh,
                period_type = period_type)
}
