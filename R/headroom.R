# The margin against the stability rule, from EFO Table 6.5.

#' Compute the stability-rule margin from the EFO forecast
#'
#' Returns the current budget surplus in every year of an EFO forecast, from
#' Table 6.5 (Components of net borrowing). The Charter for Budget
#' Responsibility's stability rule is that the current budget must be in
#' surplus in the target year, so the value in that year is the margin, or
#' "headroom", against the rule: positive means the rule is met with room to
#' spare, negative that it is missed.
#'
#' @details
#' The OBR publishes a surplus up to November 2025 and a deficit from March
#' 2026. The result here is a surplus in every edition.
#'
#' The target year is 2029-30, until that is the third year of the forecast;
#' after that it is the third year of each forecast (see
#' [obr_fiscal_rules()]). The function does not choose the year for you,
#' since earlier editions were judged against other rules. Pass `target_year`
#' to mark one.
#'
#' @param vintage Optional EFO edition from March 2024 on, e.g. `"March
#'   2026"`. If `NULL`, the edition set with [obr_pin()] or, without one, the
#'   newest.
#' @param target_year Optional fiscal year (e.g. `"2029-30"`). If supplied,
#'   the column `is_target_year` marks it.
#' @param refresh Logical. If `TRUE`, download again even if a cached copy
#'   exists. Defaults to `FALSE`.
#'
#' @return An `obr_tbl` with one row per fiscal year and columns `period`,
#'   `period_type`, `series` (`"Current budget surplus"`), `metric_type`,
#'   `value` (GBP billion, positive for a surplus), `unit` and, if
#'   `target_year` is supplied, `is_target_year`.
#'
#' @examples
#' \donttest{
#' op <- options(obr.cache_dir = tempdir())
#' try({
#'   margin <- obr_headroom(target_year = "2029-30")
#'   margin[margin$is_target_year, ]
#' })
#' options(op)
#' }
#'
#' @family fiscal rules
#' @export
obr_headroom <- function(vintage = NULL, target_year = NULL, refresh = FALSE) {
  check_fiscal_year(target_year, "target_year")

  efo  <- get_efo_table("6.5", vintage = vintage, refresh = refresh)
  prov <- obr_provenance(efo)

  df <- as.data.frame(efo)
  cb <- df[df$series == "Current budget deficit", ]
  if (nrow(cb)) {
    cb$value <- -cb$value
  } else {
    cb <- df[df$series == "Surplus on current budget", ]
  }
  if (nrow(cb) == 0L) {
    cli::cli_abort(c(
      "Table 6.5 of the {prov$vintage} edition has no current budget balance that this package knows.",
      "i" = "The OBR may have renamed it. Please file an issue at https://github.com/charlescoverdale/obr/issues."
    ), call = NULL)
  }

  out <- data.frame(
    period      = cb$period,
    period_type = cb$period_type,
    series      = "Current budget surplus",
    metric_type = "level",
    value       = cb$value,
    unit        = "gbp_bn",
    stringsAsFactors = FALSE
  )
  out <- out[order(out$period), ]
  rownames(out) <- NULL

  notes <- "Current budget balance from EFO Table 6.5; positive is a surplus."
  if (!is.null(target_year)) {
    out$is_target_year <- out$period == target_year
    if (!any(out$is_target_year)) {
      cli::cli_warn(c(
        "The {prov$vintage} forecast does not cover {target_year}.",
        "i" = "Its years are {.val {out$period}}."
      ))
    }
    notes <- paste0(notes, sprintf(" Target year marked: %s.", target_year))
  }

  new_obr_tbl(
    data        = out,
    publication = prov$publication,
    vintage     = prov$vintage,
    source_url  = prov$source_url,
    retrieved   = prov$retrieved,
    file_md5    = prov$file_md5,
    notes       = notes
  )
}
