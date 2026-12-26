# The UK fiscal rules, from chapter 3 of the Charter for Budget
# Responsibility, Autumn 2025. The amounts of headroom are not here because
# they change with every forecast; see obr_headroom().

fiscal_rules_table <- function() {
  data.frame(
    rule = c("stability", "investment", "welfare_cap"),
    metric = c(
      "Current budget balance",
      "Public sector net financial liabilities (PSNFL), % of GDP, change on the year before",
      "Welfare spending within the scope of the cap, GBP billion"
    ),
    target_description = c(
      "Current budget in surplus in the target year",
      "PSNFL falling as a share of GDP by the target year",
      "Spending within the cap and margin set by the Treasury"
    ),
    target_year_rule = c(
      "2029-30, until that is the third year of the forecast; then the third year of each forecast",
      "2029-30, until that is the third year of the forecast; then the third year of each forecast",
      "Set by the Treasury in each Parliament; 2029-30 in this one"
    ),
    direction_of_pass = c(
      "A larger current budget surplus is more headroom",
      "A larger fall in PSNFL as a share of GDP is more headroom",
      "Spending further below the cap plus margin is more headroom"
    ),
    source_charter = "Charter for Budget Responsibility, Autumn 2025",
    source_act     = "Budget Responsibility and National Audit Act 2011",
    stringsAsFactors = FALSE
  )
}

#' Get the current UK fiscal rules
#'
#' Returns the three numerical fiscal rules in the Charter for Budget
#' Responsibility, Autumn 2025, published in February 2026. They are written
#' into the package, so check for a newer Charter if the package is old. For
#' the margin against the stability rule see [obr_headroom()].
#'
#' \itemize{
#'   \item \strong{Stability rule}: the current budget must be in surplus in
#'     2029-30, until 2029-30 is the third year of the forecast. From then on
#'     it must be in balance or surplus from the third year of each forecast.
#'   \item \strong{Investment rule}: debt, measured by public sector net
#'     financial liabilities (PSNFL), must be falling as a share of the
#'     economy by the same year.
#'   \item \strong{Welfare cap}: welfare spending must be within a cap and
#'     margin set by the Treasury. The OBR assesses it formally at the first
#'     Budget of each Parliament.
#' }
#' The Charter is made under the Budget Responsibility and National Audit Act
#' 2011. The Budget Responsibility Act 2024 added the \strong{fiscal lock} to
#' it: the OBR must report on any fiscally significant measure, meaning one
#' that costs or raises at least 1% of GDP in a year, announced without a
#' forecast.
#'
#' @return A data frame with one row per rule and columns:
#' \describe{
#'   \item{rule}{`"stability"`, `"investment"` or `"welfare_cap"`}
#'   \item{metric}{What is measured}
#'   \item{target_description}{What the rule asks for}
#'   \item{target_year_rule}{How the target year is set}
#'   \item{direction_of_pass}{Which direction is more headroom}
#'   \item{source_charter}{The Charter that sets the rule}
#'   \item{source_act}{The Act the Charter is made under}
#' }
#'
#' @source HM Treasury, \emph{Charter for Budget Responsibility: Autumn
#'   2025}, paragraphs 3.6 to 3.8 and 3.33 to 3.51.
#'
#' @examples
#' obr_fiscal_rules()[, c("rule", "target_description", "target_year_rule")]
#'
#' @family fiscal rules
#' @export
obr_fiscal_rules <- function() {
  fiscal_rules_table()
}
