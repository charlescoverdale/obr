# The Policy Measures Database: one row for each tax or spending head that a
# measure affects, years across.

read_measures <- function(path, type) {
  sheet <- c(tax = "Tax Measures", spending = "Spending Measures")[[type]]
  cells <- read_sheet_cells(path, find_sheet(path, sheet))
  what  <- sprintf("the sheet \"%s\" of the Policy Measures Database", sheet)

  # The headings are "Event", "Measure description" and "Tax head" or
  # "Spending head", then the years
  header <- which(rowSums(array(grepl("^event$", cells, ignore.case = TRUE), dim(cells))) > 0L)
  if (length(header) == 0L) stop_layout(what)
  headings <- tolower(cells[header[[1L]], ])
  event <- match("event", headings)
  desc  <- grep("description", headings)[1L]
  head_ <- grep(" head$", headings)[1L]
  years <- as_periods(headings)
  pcols <- which(years$period_type %in% "fiscal_year")
  if (anyNA(c(event, desc, head_)) || length(pcols) == 0L) stop_layout(what)

  body <- cells[seq_len(nrow(cells)) > header[[1L]] &
                  !is.na(cells[, event]) & !is.na(cells[, head_]), , drop = FALSE]
  if (nrow(body) == 0L) stop_layout(what)
  out <- do.call(rbind, lapply(pcols, function(j) {
    data.frame(type = type, event = body[, event], measure = body[, desc],
               head = body[, head_], fiscal_year = years$period[j],
               value_mn = cell_number(body[, j]), stringsAsFactors = FALSE)
  }))
  out <- out[!is.na(out$value_mn), ]
  # "Income tax" and "income tax" are one head: use the commoner spelling
  n <- names(sort(table(out$head), decreasing = TRUE))
  out$head <- n[match(tolower(out$head), tolower(n))]
  out
}

#' Get the tax and spending measures of every Budget
#'
#' The cost or saving of every tax measure since the 1970 Budget and every
#' spending measure since the June 2010 Budget, in GBP million for each year,
#' from the OBR's Policy Measures Database.
#'
#' **The sign.** A positive number reduces borrowing and a negative number adds
#' to it, for tax and spending alike. A tax rise is positive and more spending
#' is negative, so the net effect of a Budget is the plain sum.
#'
#' **Several rows for one measure.** A measure that affects several taxes or
#' kinds of spending has a row for each, and a few have more than one row for
#' the same head. Sum over the rows to get the total for a measure.
#'
#' **What the numbers are.** They are the estimates made at the time, not what
#' a measure turned out to raise, and they count direct effects only. The
#' Treasury costed each measure for the two to five years after it was
#' announced. The OBR carries each costing on in line with nominal GDP, so for
#' an old measure most values are extrapolations, which the OBR calls uncertain.
#'
#' **What is left out.** Before 2010, governments tended to publish only the
#' measures that cost or raised more than GBP 50 million in a year. The OBR does
#' not think that this changes the totals much.
#'
#' @param type `"tax"`, `"spending"` or both, which is the default.
#' @param search Optional text to look for in `measure` and `head`, ignoring
#'   case, such as `"alcohol"`. It is read as a regular expression.
#' @param since Optional financial year, such as `"2020-21"`. Leaves out the
#'   effects in earlier years. It does not leave out earlier measures: a 1974
#'   measure still has a value for 2026-27. Filter on `event` for that.
#' @param refresh If `TRUE`, download the file again even if there is a saved
#'   copy.
#'
#' @return An [obr_tbl] with one row for each measure, head and year, and no
#'   rows if nothing matches. The columns are:
#' \describe{
#'   \item{type}{`"tax"` or `"spending"`.}
#'   \item{event}{The OBR's name for the Budget or other event, such as
#'     `"Autumn Budget 2024"`. A second Budget in a year is `"Budget 2015 #2"`.}
#'   \item{measure}{Description of the measure.}
#'   \item{head}{The tax or kind of spending affected.}
#'   \item{fiscal_year}{Financial year, such as `"2024-25"`.}
#'   \item{value_mn}{Effect on the public finances in GBP million. Positive
#'     reduces borrowing.}
#' }
#' The OBR lists some measures on several lines that have the same words in every
#' column. They are separate amounts, so add them up, and do not join tables on
#' these columns.
#'
#' @examples
#' \donttest{
#' op <- options(obr.cache_dir = tempdir())
#' try({
#'   measures <- get_policy_measures(since = "2029-30")
#'   budget <- measures[measures$event == "Autumn Budget 2024" &
#'                        measures$fiscal_year == "2029-30", ]
#'   # Effect on the public finances that year, GBP million: positive reduces borrowing
#'   aggregate(value_mn ~ type, budget, sum)
#' })
#' options(op)
#' }
#'
#' @export
get_policy_measures <- function(type = c("tax", "spending"), search = NULL, since = NULL,
                                refresh = FALSE) {
  if (!is.character(type) || length(type) == 0L || !all(type %in% c("tax", "spending"))) {
    cli::cli_abort("{.arg type} must be {.val tax}, {.val spending} or both.")
  }
  if (!is.null(search)) {
    valid <- is.character(search) && length(search) == 1L && !is.na(search) && nzchar(search) &&
      tryCatch(is.logical(grepl(search, "")), error = function(e) FALSE, warning = function(w) FALSE)
    if (!valid) {
      cli::cli_abort(c(
        "{.arg search} must be one piece of text that is a valid regular expression.",
        "i" = "Put {.code \\\\} before a bracket or other special character."
      ))
    }
  }
  check_fiscal_year(since, "since")
  check_flag(refresh, "refresh")

  src <- obr_workbook("policy_measures_database", refresh = refresh)
  out <- do.call(rbind, lapply(unique(type), function(t) read_measures(src$path, t)))
  if (!is.null(search)) {
    out <- out[grepl(search, out$measure, ignore.case = TRUE) |
                 grepl(search, out$head, ignore.case = TRUE), ]
  }
  if (!is.null(since)) out <- out[out$fiscal_year >= as_periods(since)$period, ]
  new_obr_tbl(out, "Policy Measures Database", src,
              notes = "GBP million. Positive reduces borrowing, for tax and spending alike.")
}
