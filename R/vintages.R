# Vintage layer for the obr package.
#
# `obr_efo_vintages()` lists every EFO since June 2010. `obr_as_of(date)`
# finds the one that was current on a date. `obr_pin()` and `obr_unpin()` set
# the edition that functions with a `vintage` argument use when it is not
# given.

# The EFO workbooks the package reads. `column` is the column of
# efo_vintage_table() that says which editions have it.
EFO_FILES <- list(
  aggregates = list(
    stem   = "efo_aggregates",
    suffix = "detailed-forecast-tables-aggregates",
    column = "fiscal_tables",
    label  = "EFO fiscal tables"
  ),
  economy = list(
    stem   = "efo_economy",
    suffix = "detailed-forecast-tables-economy",
    column = "economy_tables",
    label  = "EFO economy tables"
  ),
  monthly_profiles = list(
    stem   = "efo_monthly_profiles",
    suffix = "monthly-profiles",
    column = "monthly_profiles",
    label  = "EFO monthly profiles"
  )
)

# The EFO calendar: publication dates from obr.uk, and which workbooks each
# edition has in a form this package reads. The economy tables go back to
# March 2020 (called "supplementary economy tables" until November 2023), the
# monthly profiles to November 2020 and the fiscal tables to March 2024;
# before that the OBR published them in other workbooks and layouts.
efo_vintage_table <- function() {
  date <- as.Date(c(
    "June 2010"     = "2010-06-22", "November 2010" = "2010-11-29",
    "March 2011"    = "2011-03-23", "November 2011" = "2011-11-29",
    "March 2012"    = "2012-03-21", "December 2012" = "2012-12-05",
    "March 2013"    = "2013-03-20", "December 2013" = "2013-12-05",
    "March 2014"    = "2014-03-19", "December 2014" = "2014-12-03",
    "March 2015"    = "2015-03-18", "July 2015"     = "2015-07-08",
    "November 2015" = "2015-11-25",
    "March 2016"    = "2016-03-16", "November 2016" = "2016-11-23",
    "March 2017"    = "2017-03-08", "November 2017" = "2017-11-22",
    "March 2018"    = "2018-03-13", "October 2018"  = "2018-10-29",
    "March 2019"    = "2019-03-13",
    "March 2020"    = "2020-03-11", "November 2020" = "2020-11-25",
    "March 2021"    = "2021-03-03", "October 2021"  = "2021-10-27",
    "March 2022"    = "2022-03-23", "November 2022" = "2022-11-17",
    "March 2023"    = "2023-03-15", "November 2023" = "2023-11-22",
    "March 2024"    = "2024-03-06", "October 2024"  = "2024-10-30",
    "March 2025"    = "2025-03-26", "November 2025" = "2025-11-26",
    "March 2026"    = "2026-03-03", "October 2026"  = "2026-10-28"
  ))
  vintage <- names(date)
  data.frame(
    publication      = "EFO",
    vintage          = vintage,
    date             = unname(date),
    slug             = efo_slug(vintage),
    fiscal_tables    = unname(date) >= as.Date("2024-03-06"),
    economy_tables   = unname(date) >= as.Date("2020-03-11"),
    monthly_profiles = unname(date) >= as.Date("2020-11-25"),
    stringsAsFactors = FALSE
  )
}

efo_slug <- function(vintage) {
  paste0(tolower(gsub(" ", "-", vintage, fixed = TRUE)),
         "-economic-and-fiscal-outlook")
}

# The address of one EFO workbook ("aggregates", "economy" or
# "monthly_profiles").
efo_address <- function(vintage, kind) {
  suffix <- EFO_FILES[[kind]]$suffix
  if (kind == "economy" &&
      forecast_date_to_index(vintage) < forecast_date_to_index("March 2024")) {
    suffix <- "supplementary-economy-tables"
  }
  paste0(OBR_DOWNLOAD, efo_slug(vintage), "-", suffix, "/")
}

# One EFO workbook: the edition asked for or pinned, otherwise the newest.
efo_source <- function(kind, vintage = NULL, refresh = FALSE) {
  file <- EFO_FILES[[kind]]
  vintage <- resolve_efo_vintage(vintage)
  if (is.null(vintage)) {
    return(obr_newest(file$stem, file$label,
                      function(links) efo_addresses(kind, links), refresh))
  }
  known <- efo_vintage_table()
  have  <- known$vintage[known[[file$column]]]
  if (vintage %in% known$vintage && !vintage %in% have) {
    cli::cli_abort(c(
      "The {vintage} EFO has no {sub('^EFO ', '', file$label)} that this package can read.",
      "i" = "They start with {.val {have[[1L]]}}; see {.fn obr_efo_vintages}."
    ), call = NULL)
  }
  url <- efo_address(vintage, kind)
  obr_fetch(url, edition_cache_name(file$stem, url), refresh = refresh,
            label = paste(vintage, file$label))
}

# TRUE if a label looks like an EFO vintage ("November 2026") even when it
# is not (yet) in the hardcoded calendar. Lets users pin a brand-new EFO on
# publication day, before a package release adds it to the table.
is_wellformed_vintage <- function(vintage) {
  is.character(vintage) && length(vintage) == 1L && !is.na(vintage) &&
    grepl(paste0("^(January|February|March|April|May|June|July|August|",
                 "September|October|November|December) [0-9]{4}$"), vintage)
}

# Check a vintage label from the user. A label outside the calendar is let
# through with a warning if it is well formed.
check_vintage <- function(vintage) {
  if (!is.character(vintage) || length(vintage) != 1L || is.na(vintage)) {
    cli::cli_abort("{.arg vintage} must be a single label such as {.val October 2024}.",
                   call = NULL)
  }
  if (vintage %in% efo_vintage_table()$vintage) return(invisible(vintage))
  if (!is_wellformed_vintage(vintage)) {
    cli::cli_abort(c(
      "Unknown EFO vintage {.val {vintage}}.",
      "i" = "Use a label such as {.val October 2024}; {.fn obr_efo_vintages} lists them."
    ), call = NULL)
  }
  last <- utils::tail(efo_vintage_table()$vintage, 1L)
  if (forecast_date_to_index(vintage) < forecast_date_to_index(last)) {
    cli::cli_abort(c(
      "There was no EFO in {vintage}.",
      "i" = "{.fn obr_efo_vintages} lists them."
    ), call = NULL)
  }
  cli::cli_warn(c(
    "{.val {vintage}} is later than the newest EFO this version of the package knows ({last}).",
    "i" = "The address will be built the way the OBR has named its files so far."
  ))
  invisible(vintage)
}

# Resolve which vintage is currently in force for EFO calls. Precedence:
#   1. explicit `vintage` argument to the user-facing function
#   2. pin set via obr_pin()
#   3. NULL (= latest, via dynamic resolver)
resolve_efo_vintage <- function(vintage = NULL) {
  if (!is.null(vintage)) return(check_vintage(vintage))
  pinned <- getOption("obr.efo_vintage", default = NULL)
  if (length(pinned) == 0L || identical(pinned, "") || anyNA(pinned)) return(NULL)
  if (!is_wellformed_vintage(pinned)) {
    cli::cli_abort("Option {.code obr.efo_vintage} must be a label such as {.val October 2024}. Set it with {.fn obr_pin}.",
                   call = NULL)
  }
  pinned
}

#' List OBR Economic and Fiscal Outlooks
#'
#' Every Economic and Fiscal Outlook (EFO) from the first, in June 2010, to
#' the newest this version of the package knows, with its publication date and
#' which of its workbooks the package can read.
#'
#' Pass a `vintage` to [obr_pin()], [get_efo_fiscal()], [get_efo_economy()],
#' [get_efo_table()], [get_monthly_profiles()], [obr_headroom()] or
#' [obr_compare_vintages()]. Headline figures from every edition are in
#' [get_forecasts()], whatever the last three columns say.
#'
#' @return A data frame with one row per edition, oldest first, and columns:
#' \describe{
#'   \item{publication}{Always `"EFO"`.}
#'   \item{vintage}{Label of the edition, e.g. `"March 2026"`.}
#'   \item{date}{Publication date (Date).}
#'   \item{slug}{The edition's name in the OBR's download addresses.}
#'   \item{fiscal_tables}{`TRUE` if the package can read the fiscal tables
#'     (numbers starting 6), from March 2024.}
#'   \item{economy_tables}{`TRUE` if it can read the economy tables (numbers
#'     starting 1), from March 2020.}
#'   \item{monthly_profiles}{`TRUE` if it can read the monthly profiles, from
#'     November 2020.}
#' }
#'
#' @examples
#' tail(obr_efo_vintages(), 5)
#'
#' # Editions with the detailed fiscal tables
#' with(obr_efo_vintages(), vintage[fiscal_tables])
#'
#' @family vintage
#' @export
obr_efo_vintages <- function() {
  efo_vintage_table()
}

#' Find the OBR publication that was current on a given date
#'
#' Returns the most recent EFO that had been published on or before `date`.
#' Useful for reproducing analyses as they would have looked at a given point
#' in time, before subsequent forecast revisions.
#'
#' The dates are part of the package, so it cannot know an EFO published after
#' its own release. If `date` is more than 90 days after the newest one it
#' knows, a warning says so.
#'
#' @param date A single Date, or text in the form `"2024-11-15"`.
#' @param publication Currently only `"EFO"` is supported.
#'
#' @return A length-one character vector containing the vintage label,
#'   e.g. `"October 2024"`.
#'
#' @examples
#' obr_as_of("2024-11-15")
#' obr_as_of(Sys.Date())
#'
#' @family vintage
#' @export
obr_as_of <- function(date, publication = "EFO") {
  publication <- match.arg(publication, choices = "EFO")
  date_d <- tryCatch(as.Date(date), error = function(e) as.Date(NA))
  # as.Date() reads "15/11/2024" as a day in the year 15
  if (length(date_d) != 1L || is.na(date_d) || date_d < as.Date("1900-01-01")) {
    cli::cli_abort("{.arg date} must be a single date, such as {.val 2024-11-15}.")
  }
  v <- efo_vintage_table()
  last <- v[nrow(v), ]
  if (date_d > last$date + 90) {
    cli::cli_warn("The newest EFO this version of the package knows is {last$vintage}. A later one may have been published by {format(date_d)}.")
  }
  past <- v[v$date <= date_d, , drop = FALSE]
  if (nrow(past) == 0L) {
    cli::cli_abort(c(
      "No EFO had been published on or before {format(date_d)}.",
      "i" = "The first was published on {format(v$date[[1L]])}."
    ))
  }
  past$vintage[which.max(past$date)]
}

#' Pin a session-wide OBR EFO vintage
#'
#' Sets the edition that [get_efo_fiscal()], [get_efo_economy()],
#' [get_efo_table()], [get_monthly_profiles()] and [obr_headroom()] use when
#' called without a `vintage`. The databank and the databases have one current
#' edition each and are not affected. The pin is stored
#' as the option `obr.efo_vintage` and lasts for the R session unless
#' overwritten or removed via [obr_unpin()].
#'
#' @param vintage Vintage label such as `"October 2024"`. See
#'   [obr_efo_vintages()] for the full list. A well-formed label that is not
#'   yet in the package's EFO calendar (e.g. a brand-new EFO published after
#'   this package version was released) is accepted with a warning: download
#'   URLs are then constructed from the OBR's slug convention, so a new EFO
#'   can be pinned on publication day. If `NULL`, this function clears
#'   the pin (equivalent to calling [obr_unpin()]).
#'
#' @return Invisibly returns the pinned vintage string, or `NULL` after
#'   clearing.
#'
#' @examples
#' \donttest{
#' op <- options(obr.cache_dir = tempdir())
#' try({
#'   obr_pin("October 2024")
#'   obr_pinned()
#'   obr_unpin()
#' })
#' options(op)
#' }
#'
#' @family vintage
#' @export
obr_pin <- function(vintage = NULL) {
  if (is.null(vintage)) {
    return(invisible(obr_unpin()))
  }
  check_vintage(vintage)
  options(obr.efo_vintage = vintage)
  cli::cli_inform(c("v" = "Pinned EFO to {.val {vintage}}."))
  invisible(vintage)
}

#' Clear the pinned OBR EFO vintage
#'
#' Removes any pin set by [obr_pin()], so that functions use the newest EFO
#' again.
#'
#' @return Invisibly returns the previously pinned vintage (or `NULL` if no
#'   pin was set).
#'
#' @examples
#' \donttest{
#' op <- options(obr.cache_dir = tempdir())
#' try({
#'   obr_pin("March 2025")
#'   obr_unpin()
#' })
#' options(op)
#' }
#'
#' @family vintage
#' @export
obr_unpin <- function() {
  prev <- getOption("obr.efo_vintage", default = NULL)
  options(obr.efo_vintage = NULL)
  if (!is.null(prev)) {
    cli::cli_inform(c("v" = "Unpinned EFO (was {.val {prev}})."))
  }
  invisible(prev)
}

#' Show the currently pinned OBR EFO vintage
#'
#' Returns the vintage string currently active via [obr_pin()], or `NULL`
#' if no pin is set.
#'
#' @return Either a length-one character vector or `NULL`.
#'
#' @examples
#' obr_pinned()
#'
#' @family vintage
#' @export
obr_pinned <- function() {
  pinned <- getOption("obr.efo_vintage", default = NULL)
  if (is.null(pinned) || (length(pinned) == 1L && (is.na(pinned) || !nzchar(pinned)))) {
    return(NULL)
  }
  pinned
}
