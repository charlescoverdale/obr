#' The tables that obr returns
#'
#' The functions that read an OBR file return an `obr_tbl`: a data frame that
#' remembers which file it came from. Printing one shows the source and the
#' first ten rows. Everything else works as it does for any data frame.
#'
#' `attr(x, "source")` is a list with the `publication`, its edition
#' (`vintage`), the address (`source_url`), when the file was downloaded
#' (`retrieved`), a fingerprint of the file (`file_md5`) and any `notes`. Two
#' people with the same fingerprint used exactly the same file.
#'
#' The record stays with a subset of the rows or columns. `as.data.frame()`
#' and `rbind()` drop it, since stacked rows can come from different editions:
#' add a column with the edition before stacking.
#'
#' @param x An `obr_tbl`.
#' @param n Number of rows to print.
#' @param ... Passed on to the method for data frames; for `rbind()`, the
#'   tables to stack.
#' @param deparse.level Not used.
#'
#' @return `print()` returns `x`, invisibly. `[` returns an `obr_tbl`, or a
#'   vector if one column is taken. `as.data.frame()` and `rbind()` return a
#'   plain data frame.
#'
#' @examples
#' \donttest{
#' op <- options(obr.cache_dir = tempdir())
#' try({
#'   finances <- get_public_finances()
#'   finances
#'   attr(finances, "source")$vintage
#' })
#' options(op)
#' }
#'
#' @name obr_tbl
NULL

# `src` is the list from obr_workbook().
new_obr_tbl <- function(data, publication, src, notes = NULL) {
  rownames(data) <- NULL
  attr(data, "source") <- c(
    list(publication = publication, vintage = src$vintage, source_url = src$url,
         retrieved = src$retrieved, file_md5 = src$file_md5),
    if (!is.null(notes)) list(notes = notes)
  )
  class(data) <- c("obr_tbl", "data.frame")
  data
}

#' @rdname obr_tbl
#' @export
print.obr_tbl <- function(x, n = 10, ...) {
  from <- attr(x, "source")
  line <- function(label, value) {
    if (!is.null(value) && !is.na(value)) cat(sprintf("# %-11s %s\n", label, value))
  }
  cat(sprintf("# obr_tbl: %d rows x %d cols\n", nrow(x), ncol(x)))
  if (!is.null(from)) {
    line("Source:", paste(c(paste("OBR", from$publication), stats::na.omit(from$vintage)), collapse = ", "))
    line("Address:", from$source_url)
    line("Downloaded:", format(from$retrieved, "%Y-%m-%d"))
    line("Note:", from$notes)
  }
  cat("\n")
  print(utils::head(as.data.frame(x), n), ...)
  if (nrow(x) > n) cat(sprintf("# ... with %d more rows\n", nrow(x) - n))
  invisible(x)
}

#' @rdname obr_tbl
#' @export
`[.obr_tbl` <- function(x, ...) {
  out <- NextMethod()
  if (is.data.frame(out)) {
    attr(out, "source") <- attr(x, "source")
    class(out) <- class(x)
  }
  out
}

#' @rdname obr_tbl
#' @export
as.data.frame.obr_tbl <- function(x, ...) {
  attr(x, "source") <- NULL
  class(x) <- "data.frame"
  x
}

#' @rdname obr_tbl
#' @export
rbind.obr_tbl <- function(..., deparse.level = 1) {
  plain <- lapply(list(...), function(x) if (inherits(x, "obr_tbl")) as.data.frame(x) else x)
  do.call(rbind, plain)
}
