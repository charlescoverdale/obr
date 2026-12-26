# Small workbooks laid out like the OBR's, and a stand-in for its website, so
# most tests run without the network.

# Rows of cells, given as character vectors, padded to a rectangle.
sheet_of <- function(...) {
  rows <- list(...)
  width <- max(lengths(rows), 1L)
  do.call(rbind, lapply(rows, function(r) c(as.character(r), rep(NA, width - length(r)))))
}

# Write sheets (a named list of matrices from sheet_of()) to a workbook.
workbook <- function(sheets, path = tempfile(fileext = ".xlsx")) {
  skip_if_not_installed("writexl")
  frames <- lapply(sheets, function(m) as.data.frame(m, stringsAsFactors = FALSE))
  writexl::write_xlsx(frames, path, col_names = FALSE)
  path
}

file_bytes <- function(path) readBin(path, "raw", file.size(path))

# Stand in for obr.uk until the calling test ends. `site` is a named list:
# each name is an address after https://obr.uk/ and each value a path to a
# workbook, an HTTP status, or list(file, final) for a redirect. Anything
# else is a 404. The data page is at "data/"; `page` gives its links.
# Returns a function that lists the addresses asked for so far.
local_obr <- function(site = list(), page = character(0), env = parent.frame()) {
  dir <- tempfile("obr_cache_")
  dir.create(dir)
  op <- options(obr.cache_dir = dir, obr.cache_ttl = NULL, obr.efo_vintage = NULL)
  held <- as.list(obr_session)
  rm(list = ls(obr_session), envir = obr_session)
  asked <- character(0)
  xlsx <- "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
  answer <- function(req) {
    address <- sub("^https://obr.uk/", "", req$url)
    asked <<- c(asked, address)
    what <- site[[address]]
    if (is.null(what) && address == "data/") {
      html <- paste0('<a href="https://obr.uk/', c("data/", page), '">x</a>', collapse = "")
      return(httr2::response(200L, url = req$url, headers = "Content-Type: text/html",
                             body = charToRaw(html)))
    }
    if (is.null(what)) what <- 404L
    if (is.function(what)) return(what(req))
    if (is.numeric(what)) return(httr2::response(what, url = req$url))
    final <- if (is.list(what)) what[[2L]] else req$url
    httr2::response(200L, url = final, headers = paste0("Content-Type: ", xlsx),
                    body = file_bytes(what[[1L]]))
  }
  httr2::local_mocked_responses(answer, env = env)
  withr_defer <- function() {
    options(op)
    rm(list = ls(obr_session), envir = obr_session)
    list2env(held, envir = obr_session)
    unlink(dir, recursive = TRUE)
  }
  do.call(on.exit, list(as.call(list(withr_defer)), add = TRUE), envir = env)
  function() asked
}

# For the tests that read the OBR's own files. They need the network, and are
# skipped if the OBR does not answer. Set OBR_TEST_CACHE to a folder to keep
# the downloads between runs.
local_live <- function(env = parent.frame()) {
  skip_on_cran()
  dir <- Sys.getenv("OBR_TEST_CACHE", file.path(tempdir(), "obr_live"))
  if (!nzchar(Sys.getenv("OBR_TEST_CACHE"))) {
    skip_if_offline("obr.uk")
    # A page that has moved must fail the tests, so only a site that does not
    # answer skips them.
    if (obr_data_links()$status == "failed") skip("obr.uk did not answer")
  }
  op <- options(obr.cache_dir = dir, obr.efo_vintage = NULL)
  do.call(on.exit, list(bquote(options(.(op))), add = TRUE), envir = env)
}

# A result without the messages about the cache.
quiet <- function(expr) suppressMessages(expr)

# One value from a result: value_of(x, period = "2029-30", series = "Net borrowing")
value_of <- function(x, ..., column = "value") {
  x <- as.data.frame(x)
  for (f in names(list(...))) x <- x[x[[f]] %in% list(...)[[f]], ]
  x[[column]]
}

long_cols    <- c("period", "period_type", "series", "metric_type", "value", "unit")
heading_cols <- c(long_cols, "heading")
