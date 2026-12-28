# Checks of what the user passes in. Each stops with a message that names the
# argument and says what it can be.

check_choice <- function(x, choices, arg, call = rlang::caller_env()) {
  one <- is.character(x) && length(x) == 1L
  if (!one || !x %in% choices) {
    cli::cli_abort(c("{.arg {arg}} must be one of {.or {.val {choices}}}.",
                     "x" = if (one) "It is {.val {x}}." else "It is {.obj_type_friendly {x}}."),
                   call = call)
  }
}

check_flag <- function(x, arg, call = rlang::caller_env()) {
  if (!is.logical(x) || length(x) != 1L || is.na(x)) {
    cli::cli_abort("{.arg {arg}} must be {.code TRUE} or {.code FALSE}.", call = call)
  }
}

# NULL or one fiscal year, such as "2029-30".
check_fiscal_year <- function(x, arg, call = rlang::caller_env()) {
  if (is.null(x)) return(invisible())
  if (!is.character(x) || length(x) != 1L || !as_periods(x)$period_type %in% "fiscal_year") {
    cli::cli_abort("{.arg {arg}} must be one fiscal year, such as {.val 2029-30}.", call = call)
  }
}

# NULL or the name of an EFO edition that has the workbook. Whether there was
# an EFO in that month is for the OBR's website to say.
check_vintage <- function(x, name, call = rlang::caller_env()) {
  if (is.null(x)) return(invisible())
  month <- paste0("^(", paste(month.name, collapse = "|"), ") 20[0-9]{2}$")
  if (!is.character(x) || length(x) != 1L || !grepl(month, x)) {
    cli::cli_abort("{.arg vintage} must be the month and year of one EFO, such as {.val October 2024}.",
                   call = call)
  }
  first <- WORKBOOKS[[name]]$first
  if (edition_number(x) < edition_number(first)) {
    cli::cli_abort(c(
      "{.arg vintage} must be {.val {first}} or later for the {WORKBOOKS[[name]]$label}.",
      "i" = "The OBR laid out earlier editions differently. {.fn get_forecasts} has the main series from every EFO."
    ), call = call)
  }
}

# Stop when a sheet does not look as expected.
stop_layout <- function(what) {
  cli::cli_abort(c(
    "Could not read {what}.",
    "i" = "The OBR may have changed its layout. Please report it at {.url {OBR_ISSUES}}."
  ), call = NULL)
}
