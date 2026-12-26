# The Policy Measures Database: every tax measure since 1970 and every
# spending measure since June 2010, one row for each tax or spending head a
# measure affects, years across.

measures_source <- function(refresh = FALSE) {
  obr_newest(
    "policy_measures_database", "Policy Measures Database",
    # The address without a date leads to the current edition, so it goes first
    function(links) {
      found <- database_addresses("policy-measures-database", links)
      unique(c(paste0(OBR_DOWNLOAD, "policy-measures-database/"), found))
    },
    refresh = refresh
  )
}

MEASURE_SHEETS <- list(
  tax      = c("Tax Measures", "(?i)^tax measures"),
  spending = c("Spending Measures", "(?i)^spending measures")
)

read_measures <- function(path, type) {
  name  <- MEASURE_SHEETS[[type]]
  sheet <- resolve_sheet_name(path, name[[1L]], name[[2L]])
  cells <- read_sheet_cells(path, sheet)

  # The headings are "Event", "Measure description" and "Tax head" or
  # "Spending head", then the years
  header <- which(rowSums(array(grepl("^event$", cells, ignore.case = TRUE), dim(cells))) > 0L)
  names_ <- if (length(header)) tolower(cells[header[[1L]], ]) else character(0)
  event <- match("event", names_)
  desc  <- grep("description", names_)[1L]
  head_ <- grep(" head$", names_)[1L]
  years <- as_periods(names_)
  pcols <- which(years$period_type %in% "fiscal_year")
  if (anyNA(c(event, desc, head_)) || length(pcols) == 0L) {
    cli::cli_abort(c(
      "The sheet {.val {sheet}} of the Policy Measures Database could not be read.",
      "i" = "The OBR may have changed its layout. Please file an issue at https://github.com/charlescoverdale/obr/issues."
    ), call = NULL)
  }

  rows <- seq_len(nrow(cells)) > header[[1L]] &
    !is.na(cells[, event]) & !is.na(cells[, head_])
  body <- cells[rows, , drop = FALSE]
  out <- do.call(rbind, lapply(pcols, function(j) {
    data.frame(type = type, event = body[, event], measure = body[, desc],
               head = body[, head_], fiscal_year = years$period[j],
               value_mn = cell_number(body[, j]), stringsAsFactors = FALSE)
  }))
  out <- out[!is.na(out$value_mn), ]
  out$head <- one_spelling(out$head)
  rownames(out) <- NULL
  out
}

# "Income tax" and "income tax" are one head. Spellings that differ only in
# capitals take the commonest.
one_spelling <- function(x) {
  n   <- sort(table(x), decreasing = TRUE)
  key <- tolower(names(n))
  names(n)[match(tolower(x), key)]
}

# Fiscal events in date order. The names give the year; within one, a spring
# event comes first, then the Budget, a second Budget, and the autumn ones.
event_order <- function(event) {
  year <- cell_number(sub("^.*?((19|20)[0-9]{2}).*$", "\\1", event, perl = TRUE))
  part <- ifelse(grepl("^Spring", event), 1,
          ifelse(grepl("#", event), 3,
          ifelse(grepl("^Budget", event), 2, 4)))
  order(order(year, part, event))
}

#' Get OBR policy measures by fiscal event
#'
#' Downloads (and caches) the OBR's Policy Measures Database: the cost or
#' saving of every tax measure since Budget 1970 and every spending measure
#' since the June 2010 Budget, in GBP million for each year.
#'
#' A measure that affects several taxes or kinds of spending has a row for
#' each, and a few have more than one row for the same head, so sum over a
#' measure's rows to get its total. Only direct effects are counted;
#' [get_forecast_revisions()] includes the indirect effects too.
#'
#' The Treasury costed a measure for the two to five years after it was
#' announced. The OBR carries each costing on to the end of its latest
#' forecast in line with nominal GDP. For an old measure, most values are
#' therefore extrapolations, and the OBR warns that they are uncertain.
#'
#' @param type Character vector. Which measures to return: `"tax"`,
#'   `"spending"`, or both (the default).
#' @param search Optional character. A regular expression to look for in
#'   `measure` and `head`, ignoring case. For example, `search = "alcohol"`
#'   keeps any measure whose description or head mentions alcohol.
#' @param since Optional fiscal year, e.g. `"2020-21"`. Drops the costs in
#'   earlier years. It does not drop earlier measures: use `event` for that.
#' @param refresh Logical. If `TRUE`, re-download even if a cached copy
#'   exists. Defaults to `FALSE`.
#'
#' @return An `obr_tbl` with columns:
#' \describe{
#'   \item{type}{`"tax"` or `"spending"` (character).}
#'   \item{event}{The fiscal event, as the OBR names it, e.g.
#'     `"Autumn Budget 2024"`. A second Budget in a year is
#'     `"Budget 2015 #2"` (character).}
#'   \item{measure}{Description of the measure (character).}
#'   \item{head}{The tax or kind of spending affected (character).}
#'   \item{fiscal_year}{Fiscal year, e.g. `"2024-25"` (character).}
#'   \item{value_mn}{Effect on the public finances in GBP million (numeric).
#'     For tax and spending alike, positive is a gain to the Exchequer and
#'     reduces borrowing: a tax rise or a spending cut. Negative is a tax cut
#'     or higher spending.}
#' }
#'
#' @examples
#' \donttest{
#' op <- options(obr.cache_dir = tempdir())
#' try({
#'   measures <- get_policy_measures(since = "2024-25")
#'   head(measures[measures$event == "Autumn Budget 2024" &
#'                   measures$fiscal_year == "2025-26", ])
#'
#'   # Alcohol duty measures and their effect since 2010-11
#'   get_policy_measures(type = "tax", search = "alcohol", since = "2010-11")
#' })
#' options(op)
#' }
#'
#' @family policy measures
#' @export
get_policy_measures <- function(type = c("tax", "spending"),
                                search = NULL,
                                since  = NULL,
                                refresh = FALSE) {
  type <- match.arg(type, several.ok = TRUE)
  if (!is.null(search)) {
    if (!is.character(search) || length(search) != 1L || is.na(search)) {
      cli::cli_abort("{.arg search} must be a single character string.")
    }
    valid <- tryCatch({ grepl(search, ""); TRUE },
                      error = function(e) FALSE, warning = function(w) FALSE)
    if (!valid) {
      cli::cli_abort(c(
        "{.arg search} is not a valid regular expression: {.val {search}}.",
        "i" = "Put {.code \\\\} before a bracket or other special character."
      ))
    }
  }
  check_fiscal_year(since, "since")

  src  <- measures_source(refresh)
  data <- do.call(rbind, lapply(unique(type), function(t) read_measures(src$path, t)))
  if (!is.null(search)) {
    data <- data[grepl(search, data$measure, ignore.case = TRUE) |
                   grepl(search, data$head, ignore.case = TRUE), ]
  }
  if (!is.null(since)) {
    data <- data[data$fiscal_year >= as_periods(since)$period, ]
  }
  obr_result(data, "PMD", src,
             notes = "GBP million. Positive reduces borrowing, for tax and spending alike.")
}

#' Summarise policy measures by fiscal event
#'
#' Adds up the measures from [get_policy_measures()] by fiscal event and
#' year. As there, a positive value is a gain to the Exchequer and reduces
#' borrowing, for tax and spending alike.
#'
#' @param x An `obr_tbl` returned by [get_policy_measures()].
#'
#' @return An `obr_tbl` in date order, with columns:
#' \describe{
#'   \item{type}{`"tax"` or `"spending"`.}
#'   \item{event}{Fiscal event.}
#'   \item{fiscal_year}{Fiscal year.}
#'   \item{value_mn}{Total effect of the measures in `x`, in GBP million.}
#' }
#' Provenance is preserved.
#'
#' @examples
#' \donttest{
#' op <- options(obr.cache_dir = tempdir())
#' try({
#'   pm <- get_policy_measures(type = "tax", since = "2024-25")
#'   tail(policy_measures_summary(pm))
#' })
#' options(op)
#' }
#'
#' @family policy measures
#' @export
policy_measures_summary <- function(x) {
  if (!inherits(x, "obr_tbl")) {
    cli::cli_abort("{.arg x} must be an {.cls obr_tbl} from {.fn get_policy_measures}.")
  }
  prov <- attr(x, "obr_provenance")
  df <- as.data.frame(x)
  missing <- setdiff(c("type", "event", "fiscal_year", "value_mn"), names(df))
  if (length(missing) > 0L) {
    cli::cli_abort(c(
      "{.arg x} is missing required column{?s} {.val {missing}}.",
      "i" = "Pass the result of {.fn get_policy_measures} directly."
    ))
  }
  if (nrow(df) == 0L) {
    out <- df[c("type", "event", "fiscal_year", "value_mn")]
  } else {
    out <- stats::aggregate(value_mn ~ type + event + fiscal_year, data = df, FUN = sum)
    out <- out[order(event_order(out$event), out$event,
                     out$type != "tax", out$fiscal_year), ]
  }
  new_obr_tbl(
    data        = out,
    publication = "PMD",
    vintage     = prov$vintage,
    source_url  = prov$source_url,
    retrieved   = prov$retrieved,
    file_md5    = prov$file_md5,
    notes       = "Summed by event and year, GBP million. Positive reduces borrowing."
  )
}
