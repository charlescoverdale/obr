# The detailed forecast tables of the Economic and Fiscal Outlook that the
# package can read. To add a table, add a row and check the result against the
# OBR's sheet in every edition.
#
# Table numbers are those of March 2025 onwards. `title_pattern` finds the
# table in an edition that numbers it differently. The default unit is for
# series whose sheet states none; tables that mix units have no default.
#
# Layouts:
#   quarterly_wide, annual_period_wide     periods down the side, a series in
#                                          each column
#   quarterly_single, quarterly_indented   the same with one series
#   fiscal_year_wide, annual_year_wide     years across the top, a series in
#                                          each row
#   subsector_matrix                       one year, sub-sectors across the top
#   cross_reference                        years across the top in March 2024;
#                                          since then only a reference to a
#                                          table in the EFO report
efo_catalogue_table <- function() {
  out <- rbind(
    # Economy workbook (sections 1.x)
    c("1.1", "economy", "GDP", "GDP expenditure components (chain-linked volumes)", "quarterly_wide", "level", "gbp_bn", "GDP expenditure components .*volume"),
    c("1.2", "economy", "GDP", "GDP expenditure components (current prices)", "quarterly_wide", "level", "gbp_bn", "GDP expenditure components .*current"),
    c("1.3", "economy", "GDP", "GDP income components", "quarterly_wide", "level", "gbp_bn", "GDP income components"),
    c("1.4", "economy", "GDP", "Nominal GDP (non-seasonally adjusted)", "quarterly_single", "level", "gbp_bn", "^1\\.[0-9]+ Nominal GDP"),
    c("1.5", "economy", "GDP", "Per person", "quarterly_wide", NA, NA, "Per (capita|person)$"),
    c("1.6", "economy", "Labour", "Labour market", "quarterly_wide", NA, NA, "Labour market$"),
    c("1.7", "economy", "Inflation", "Inflation", "quarterly_wide", NA, NA, "^1\\.[0-9]+ Inflation$"),
    c("1.8", "economy", "Trade", "Balance of payments", "quarterly_wide", NA, NA, "Balance of payments"),
    c("1.9", "economy", "Markets", "Market-derived assumptions (rates, FX, oil, equities)", "quarterly_wide", NA, NA, "Market-derived assumptions"),
    c("1.10", "economy", "Sectors", "Financial balances by sector", "quarterly_wide", "pct", "pct", "Financial balances by sector"),
    c("1.11", "economy", "Households", "Household balance sheets and lending", "quarterly_wide", NA, NA, "Household balance sheet, PNFC"),
    c("1.11b", "economy", "Households", "Household balance sheet (unsecured debt)", "quarterly_wide", NA, NA, "unsecured household debt"),
    c("1.12", "economy", "Households", "Household disposable income", "quarterly_wide", NA, NA, "Household disposable income"),
    c("1.13", "economy", "Wages", "National Living Wage (and National Minimum Wage)", "annual_year_wide", "level", "gbp_per_hour", "National (Minimum|Living) Wage"),
    c("1.14", "economy", "Cycle", "OBR central estimate of the output gap", "quarterly_single", "pct", "pct", "central estimate of the output gap"),
    c("1.15", "economy", "Cycle", "Potential output forecast", "quarterly_wide", NA, NA, "Potential output forecast"),
    c("1.16", "economy", "Housing", "Housing market", "quarterly_wide", NA, NA, "Housing market"),
    c("1.17", "economy", "Households", "Household debt-servicing costs", "quarterly_wide", NA, NA, "Household debt.servicing costs"),
    c("1.18", "economy", "Housing", "Eligible rent growth assumptions", "fiscal_year_wide", "yoy_pct", "pct", "Eligible rent growth"),
    c("1.19", "economy", "Inflation", "CPI category inflation", "quarterly_wide", "yoy_pct", "pct", "CPI category inflation"),
    c("1.19b", "economy", "Inflation", "CPI category weights", "annual_period_wide", "level", "weight", "CPI category weights"),
    c("1.20", "economy", "Markets", "Electricity price forecast", "quarterly_single", NA, NA, "Electricity price forecast"),
    # Aggregates workbook (sections 6.x)
    c("6.1", "aggregates", "Expenditure", "Breakdown of expenditure forecast by sector and economic category", "fiscal_year_wide", "level", "gbp_bn", "Breakdown of expenditure forecast"),
    c("6.2", "aggregates", "Receipts", "Breakdown of receipts forecast by sector and economic category", "fiscal_year_wide", "level", "gbp_bn", "Breakdown of receipts forecast"),
    c("6.3", "aggregates", "Aggregates", "General government transactions by economic category", "fiscal_year_wide", "level", "gbp_bn", "General government transactions"),
    c("6.4", "aggregates", "Aggregates", "Public sector transactions by sub-sector and economic category", "subsector_matrix", "level", "gbp_bn", "Public sector transactions by sub-sector"),
    c("6.5", "aggregates", "Aggregates", "Components of net borrowing", "fiscal_year_wide", "level", "gbp_bn", "Components of net borrowing"),
    c("6.6", "aggregates", "APF", "Asset Purchase Facility", "fiscal_year_wide", "level", "gbp_bn", "Asset Pu(r)?chase Facility|APF|Cash transfers from HM Treasury"),
    c("6.7", "aggregates", "ONS", "Inconsistencies between OBR forecasts and ONS outturns", "fiscal_year_wide", "level", "gbp_bn", "Inconsistencies between OBR forecasts"),
    c("6.8", "aggregates", "Students", "Student entrants", "fiscal_year_wide", NA, NA, "Student entrant"),
    c("6.9", "aggregates", "Students", "Net flow of student loans and repayments", "fiscal_year_wide", "level", "gbp_bn", "net flow of student loans"),
    c("6.10", "aggregates", "Students", "Proxy for prevailing market rates (student loan interest cap)", "quarterly_indented", "pct", "pct", "prevailing market rates"),
    c("6.11", "aggregates", "Debt", "Public sector net debt changes", "cross_reference", NA, NA, "Public sector net debt: "),
    c("6.12", "aggregates", "Debt", "Total gross financing", "fiscal_year_wide", "level", "gbp_bn", "Total gross financing"),
    c("6.13", "aggregates", "Debt", "Composition of public sector net debt", "fiscal_year_wide", "pct", "pct", "Composition of public sector net debt"),
    c("6.14", "aggregates", "Debt", "Composition of public sector net worth", "fiscal_year_wide", "pct", "pct", "Composition of public sector net worth"),
    c("6.15", "aggregates", "Debt", "Reconciliation of PSNCR and CGNCR", "cross_reference", NA, NA, "Reconciliation of PSNCR"),
    c("6.16", "aggregates", "Debt", "Central government debt interest by financing component", "fiscal_year_wide", "level", "gbp_bn", "debt interest payments by financing"),
    c("6.17", "aggregates", "Debt", "Outstanding stocks, debt interest payments and effective rates", "fiscal_year_wide", "level", "gbp_bn", "outstanding stocks")
  )
  out <- as.data.frame(out, stringsAsFactors = FALSE)
  names(out) <- c("table_id", "file", "section", "title", "layout",
                  "default_metric_type", "default_unit", "title_pattern")
  out
}
