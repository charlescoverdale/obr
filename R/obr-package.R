#' @keywords internal
"_PACKAGE"

# cli's cli_abort(), cli_warn() and cli_inform() call rlang, which cli only
# suggests, so the package imports it. checks.R
# and efo_sheet.R also use it.
#' @importFrom rlang %||% caller_env
NULL
