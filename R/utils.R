# Tolerant sheet-name resolver. Pass a primary expected name and an optional
# regex fallback; returns the first match found in the file. Errors clearly
# (with the available sheet list) if neither matches.
resolve_sheet_name <- function(path, primary, fallback_pattern = NULL) {
  available <- readxl::excel_sheets(path)
  if (primary %in% available) return(primary)
  if (!is.null(fallback_pattern)) {
    m <- grep(fallback_pattern, available, value = TRUE)
    if (length(m) >= 1L) return(m[1L])
  }
  cli::cli_abort(c(
    "Could not find the sheet {.val {primary}} in {.file {basename(path)}}.",
    "i" = "It has {.val {available}}.",
    "i" = "The OBR may have renamed it. Please file an issue at https://github.com/charlescoverdale/obr/issues."
  ), call = NULL)
}

# Every value the period_type, metric_type and unit columns can take. The tests
# check each table against these.
OBR_PERIOD_TYPES <- c("fiscal_year", "quarter", "calendar_year", "month",
                      "academic_year", "october_september_year")
OBR_METRIC_TYPES <- c("level", "yoy_pct", "index", "pct", "pct_pts")
OBR_UNITS        <- c("gbp_bn", "gbp_mn", "gbp_k", "pct", "pct_pts", "index",
                      "count_mn", "count_k", "count", "hours", "hours_mn",
                      "weight", "gbp_per_hour", "gbp_per_weekly_hour",
                      "gbp_per_therm", "gbp_per_mwh", "usd_per_barrel",
                      "usd_per_gbp", "eur_per_gbp")

# Rows in the long schema that all the tables share, so that they can be
# stacked with rbind().
#
# Columns: period, period_type, series, metric_type, value, unit, and for
# tables with headings (the EFO tables and the monthly profiles) heading.
# `heading` is outermost first; "" means the row has none.
obr_long <- function(period, period_type, series, value, unit, metric_type,
                     heading = NULL) {
  if (length(period_type) == 1L) period_type <- rep(period_type, length(period))
  if (length(unit) == 1L)        unit        <- rep(unit,        length(period))
  out <- data.frame(
    period      = as.character(period),
    period_type = as.character(period_type),
    series      = as.character(series),
    metric_type = as.character(metric_type),
    value       = as.numeric(value),
    unit        = as.character(unit),
    stringsAsFactors = FALSE
  )
  if (!is.null(heading)) out$heading <- rep(paste(heading, collapse = " > "), nrow(out))
  out
}

# Stop unless `x` is NULL or one fiscal year, such as "2029-30".
check_fiscal_year <- function(x, arg) {
  if (is.null(x)) return(invisible(x))
  if (!is.character(x) || length(x) != 1L ||
      !as_periods(x)$period_type %in% "fiscal_year") {
    cli::cli_abort("{.arg {arg}} must be a fiscal year such as {.val 2029-30}.",
                   call = NULL)
  }
  invisible(x)
}

# The files in the cache folder that this package wrote. The default folder
# is the package's own. A folder set with options(obr.cache_dir = ) may also
# hold the user's work, so there only files with the names this package
# gives them count.
.obr_cache_files <- function(dir) {
  files <- list.files(dir, full.names = TRUE)
  own <- tools::R_user_dir("obr", "cache")
  if (normalizePath(dir, mustWork = FALSE) == normalizePath(own, mustWork = FALSE)) {
    return(files)
  }
  pattern <- paste0(
    "^((efo_(aggregates|economy|monthly_profiles)|",
    "forecast_revisions|historical_forecasts|",
    "policy_measures_database|public_finances_databank|",
    "welfare_trends_october_2024)(__[A-Za-z0-9_-]+|",
    "_[a-z]+_[0-9]{4})?\\.xlsx|obr_[0-9a-f]+\\.part)$"
  )
  files[grepl(pattern, basename(files)) & !dir.exists(files)]
}

# How many other files and folders are in the cache folder.
.obr_cache_others <- function(dir) {
  length(setdiff(list.files(dir), basename(.obr_cache_files(dir))))
}

#' Clear cached OBR files
#'
#' Deletes all files downloaded and cached by the obr package. The next
#' function call will re-download fresh data from the OBR website.
#'
#' Files are cached in `tools::R_user_dir("obr", "cache")`, or the
#' directory set with `options(obr.cache_dir = )`. Each edition of a
#' publication is cached separately, and a cached file is used for 7 days
#' before it is downloaded again, because the OBR sometimes corrects an
#' edition after publishing it; set `options(obr.cache_ttl = )` to a number
#' of hours to change this. If the OBR's website cannot be reached, the
#' newest copy you have is used, with a warning that names its edition.
#'
#' In a folder set with `options(obr.cache_dir = )`, only files that obr
#' downloaded are deleted. Anything else there is left alone.
#'
#' @return Invisibly returns `NULL`.
#'
#' @examples
#' \donttest{
#' op <- options(obr.cache_dir = file.path(tempdir(), "obr"))
#' clear_cache()
#' options(op)
#' }
#'
#' @family data access
#' @export
clear_cache <- function() {
  d <- obr_cache_dir()
  files <- .obr_cache_files(d)
  others <- .obr_cache_others(d)
  n <- length(files)
  if (n > 0) file.remove(files)
  rm(list = ls(obr_session), envir = obr_session)
  cli::cli_inform("Removed {n} cached file{?s}.")
  if (others > 0L) {
    cli::cli_inform("Left {others} other file{?s} or folder{?s} there alone.")
  }
  invisible(NULL)
}
