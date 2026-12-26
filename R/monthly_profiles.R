# EFO monthly profiles: each EFO's forecast for the current year, by month.
# The ONS's monthly public sector finances are judged against them.

MONTHS <- c("Apr", "May", "Jun", "Jul", "Aug", "Sep",
            "Oct", "Nov", "Dec", "Jan", "Feb", "Mar")

# Rows that end a list or a block (see fiscal_rows()), set by reading the
# sheets of every edition from November 2020 to October 2026.
MONTHLY_RULES <- list(
  profiles = list(
    top   = paste0("^(hmrc cash receipts|central government current receipts|",
                   "central government expenditure|current budget deficit|",
                   "public sector net |financial transactions|valuation effects)"),
    # Follow the parts of income tax, of interest and dividends, and of
    # subsidies or (November 2020) other current expenditure
    inner = paste0("^(national insurance contributions|",
                   "other taxes and receipts|net current grants abroad)"),
    # March 2021 leaves out the "Financial transactions" row above this one
    back  = "^bank of england schemes",
    ignore_blanks = TRUE
  ),
  cgncr = list(inner = "^debt interest", ignore_blanks = TRUE)
)

# "2026-04" to "2027-03" for April to March of the fiscal year that starts
# in `start`.
month_periods <- function(months, start) {
  number <- (match(months, MONTHS) + 2L) %% 12L + 1L
  sprintf("%d-%02d", start + (number < 4L), number)
}

# Read one sheet: series down the side, the full-year forecast in one column
# and April to March in the next twelve.
read_monthly_profile <- function(cells, rules) {
  is_month <- matrix(cells %in% MONTHS, nrow(cells))
  month_row <- which(rowSums(is_month) == 12L)
  if (length(month_row) == 0L) return(NULL)
  month_row <- month_row[[1L]]
  mcols <- which(is_month[month_row, ])
  above <- cells[seq_len(month_row), , drop = FALSE]

  year <- regmatches(above, regexpr("\\b20[0-9]{2}-[0-9]{2}\\b", above))
  if (length(unique(year)) != 1L) return(NULL)
  year <- year[[1L]]

  # The full-year column is headed "Oct 26 EFO Forecast"
  is_total <- apply(above, 2L, function(x) any(grepl("EFO forecast$", x, ignore.case = TRUE)))
  tcol <- setdiff(which(is_total), mcols)
  tcol <- tcol[tcol < mcols[[1L]]]
  if (length(tcol) != 1L || month_row >= nrow(cells)) return(NULL)

  pcols   <- c(tcol, mcols)
  periods <- c(year, month_periods(cells[month_row, mcols],
                                   as.integer(substr(year, 1L, 4L))))
  types   <- rep(c("fiscal_year", "month"), c(1L, 12L))

  rows <- fiscal_rows(cells, (month_row + 1L):nrow(cells), pcols, tcol, rules)
  # Two early editions have unused rows labelled 0
  rows <- rows[vapply(rows, function(b) b$series != "0", logical(1L))]
  out <- lapply(rows, function(b) {
    # The full year goes last
    order <- c(2:13, 1L)
    order <- order[!is.na(b$value[order])]
    u <- monthly_unit(b$series)
    obr_long(periods[order], types[order], b$series, b$value[order],
             u[[2L]], u[[1L]], heading = b$heading)
  })
  bind_long(out)
}

# Everything is in GBP billion except four memo items.
monthly_unit <- function(series) {
  if (grepl("per cent of GDP", series)) return(c("pct", "pct"))
  if (grepl("^RPI", series)) return(c("yoy_pct", "pct"))
  if (grepl("^Monthly real GDP", series)) return(c("index", "index"))
  c("level", "gbp_bn")
}

#' Get the OBR monthly profiles for the public finances
#'
#' Downloads (and caches) the monthly profiles the OBR publishes a few weeks
#' after each \emph{Economic and Fiscal Outlook} (EFO). They spread the
#' EFO's forecast for the current fiscal year over its twelve months, for
#' receipts, spending, borrowing, debt and the central government net cash
#' requirement (CGNCR), so that each month's public sector finances from the
#' ONS can be compared with the forecast.
#'
#' The OBR calls the profiles broad-brush and illustrative; see the Notes
#' sheet of its workbook. Labels are kept as published, spelling included.
#'
#' @param sheet `"profiles"` (the default) for receipts, spending, borrowing
#'   and debt, or `"cgncr"` for the breakdown of the CGNCR, which starts with
#'   the October 2024 edition.
#' @param vintage Optional EFO edition, e.g. `"March 2026"`, from November
#'   2020. If `NULL`, the edition set with [obr_pin()] or, without one, the
#'   newest.
#' @param refresh Logical. If `TRUE`, download again even if a cached copy
#'   exists. Defaults to `FALSE`.
#'
#' @return An `obr_tbl` with columns `period`, `period_type`, `series`,
#'   `metric_type`, `value`, `unit` and `heading`. Each series has twelve
#'   rows with `period_type` `"month"` (`period` is `"YYYY-MM"`) and one with
#'   `"fiscal_year"` for the full year, apart from a few the OBR gives only by
#'   month or only for the year.
#'
#'   Values are in GBP billion except four memo items: net borrowing and net
#'   debt as a per cent of GDP, RPI inflation, and in March 2022 an index of
#'   real GDP. `unit` tells them apart.
#'
#'   Some rows appear twice, such as "VAT", which is under both "HMRC cash
#'   receipts" and "Central government current receipts" (accrued). `heading`
#'   holds the rows a series is part of, outermost first and joined by
#'   `" > "`, or `""`.
#'
#' @examples
#' \donttest{
#' op <- options(obr.cache_dir = tempdir())
#' try({
#'   mp <- get_monthly_profiles()
#'
#'   # Net borrowing by month
#'   mp[mp$series == "Public sector net borrowing" & mp$period_type == "month", ]
#'
#'   # VAT, as cash and as accrued
#'   mp[mp$series == "VAT" & mp$period_type == "fiscal_year", ]
#'
#'   # What makes up the central government net cash requirement
#'   get_monthly_profiles("cgncr")
#' })
#' options(op)
#' }
#'
#' @family EFO
#' @export
get_monthly_profiles <- function(sheet = c("profiles", "cgncr"),
                                 vintage = NULL,
                                 refresh = FALSE) {
  sheet <- match.arg(sheet)
  src <- efo_source("monthly_profiles", vintage = vintage, refresh = refresh)
  edition <- src$vintage %||% "This"

  name <- c(profiles = "Monthly Profiles", cgncr = "CGNCR Breakdown")[[sheet]]
  if (sheet == "cgncr" && !any(grepl("CGNCR", readxl::excel_sheets(src$path)))) {
    cli::cli_abort(c(
      "The {edition} monthly profiles have no breakdown of the CGNCR.",
      "i" = "It starts with {.val October 2024}."
    ), call = NULL)
  }
  name <- resolve_sheet_name(src$path, name, c(profiles = "[Pp]rofiles", cgncr = "CGNCR")[[sheet]])

  data <- read_monthly_profile(read_sheet_cells(src$path, name), MONTHLY_RULES[[sheet]])
  if (is.null(data)) {
    cli::cli_abort(c(
      "The sheet {.val {name}} of the {edition} monthly profiles could not be read.",
      "i" = "The OBR may have changed its layout. Please file an issue at https://github.com/charlescoverdale/obr/issues."
    ), call = NULL)
  }
  warn_repeated_rows(data, paste("The sheet", name))
  obr_result(data, "EFO-MP", src,
             notes = "The OBR calls its monthly profiles broad-brush and illustrative.")
}
