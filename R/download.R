# Everything that touches the network or the saved files.
#
# If the OBR moves its files, this is the place to repair:
#   - The current edition of each workbook is found among the links on the
#     OBR's data page (OBR_DATA_PAGE). WORKBOOKS holds the part of the address
#     that does not change between editions.
#   - An EFO edition asked for by name is not looked up: efo_address() builds
#     its address. There is no list of editions to keep up to date.

OBR_DATA_PAGE <- "https://obr.uk/data/"
OBR_DOWNLOAD  <- "https://obr.uk/download/"
OBR_ISSUES    <- "https://github.com/charlescoverdale/obr/issues"

# The names are the first part of the names of the saved files. `first` is the
# oldest edition whose layout the package can read.
WORKBOOKS <- list(
  public_finances_databank = list(
    label = "Public Finances Databank", slug = "public-finances-databank"),
  historical_forecasts = list(
    label = "Historical Official Forecasts Database",
    slug  = "historical-official-forecasts-database"),
  policy_measures_database = list(
    label = "Policy Measures Database", slug = "policy-measures-database"),
  efo_aggregates = list(
    label = "EFO fiscal tables", slug = "detailed-forecast-tables-aggregates",
    first = "March 2024"),
  efo_economy = list(
    label = "EFO economy tables", slug = "detailed-forecast-tables-economy",
    first = "March 2020")
)

# What this session has read from the data page, and when.
obr_session <- new.env(parent = emptyenv())

# One workbook: the EFO edition asked for or, without one, the newest edition.
# A saved copy less than a week old is used as it is, unless it was damaged
# since, by a full disk or a program that syncs files. If the OBR does not
# answer, an older copy is used with a warning, or there is an error. An
# edition asked for by name is never replaced by another.
obr_workbook <- function(name, vintage = NULL, refresh = FALSE) {
  label <- WORKBOOKS[[name]]$label
  if (is.null(vintage)) {
    page <- obr_data_page(refresh)
    if (!is.null(page$problem)) return(older_copy(name, label, page$problem))
    url <- newest_address(name, page$links)
    if (is.na(url)) {
      return(older_copy(name, label, sprintf(
        "It is not among the links on %s. If it has moved, please report it at %s.",
        OBR_DATA_PAGE, OBR_ISSUES)))
    }
    # An address without a date leads to the current edition, which is saved
    # under the name of the file it leads to
    path <- if (is.na(edition_in(url))) c(saved_copies(name), "")[[1L]] else saved_path(name, url)
  } else {
    label <- paste(vintage, label)
    url   <- efo_address(name, vintage)
    path  <- saved_path(name, url)
  }

  if (!refresh && is_fresh(path) && is_workbook(path)) {
    cli::cli_inform(c("i" = "Using the {label} saved on {format(file.mtime(path), '%Y-%m-%d')}."))
    return(obr_source(path, url))
  }
  cli::cli_inform(c("i" = "Downloading the {label} from the OBR."))
  got <- obr_download(url)
  if (is.null(got$problem)) {
    path <- saved_path(name, if (is.na(edition_in(url))) got$final_url else url)
    if (!file.rename(got$file, path)) {
      file.copy(got$file, path, overwrite = TRUE)
      unlink(got$file)
    }
    return(obr_source(path, url))
  }
  if (is.null(vintage)) return(older_copy(name, label, got$problem))
  older_copy(name, label, got$problem, files = path[file.exists(path)])
}

# The newest saved copy, with a warning that gives its edition and date, or an
# error if there is none.
older_copy <- function(name, label, problem, files = saved_copies(name)) {
  files <- files[vapply(files, is_workbook, NA)]
  if (length(files) == 0L) {
    cli::cli_abort(c(
      "Could not get the {label} from the OBR.",
      "x" = "{problem}",
      "i" = "Nothing is saved on this computer to use instead."
    ), call = NULL)
  }
  path    <- files[[1L]]
  edition <- edition_in(basename(path))
  if (is.na(edition)) edition <- "undated"
  cli::cli_warn(c(
    "Could not get the {label} from the OBR. Using the {edition} edition saved on {format(file.mtime(path), '%Y-%m-%d')}; there may be a newer one.",
    "x" = "{problem}"
  ))
  slug <- sub("^.*__(.*)[.]xlsx$", "\\1", basename(path))
  obr_source(path, if (grepl("^[a-z0-9-]+$", slug)) paste0(OBR_DOWNLOAD, slug, "/") else NA_character_)
}

# What the callers need to know about a file.
obr_source <- function(path, url) {
  edition <- edition_in(url)
  if (is.na(edition)) edition <- edition_in(basename(path))
  list(path = path, url = url, vintage = edition,
       retrieved = file.mtime(path), file_md5 = unname(tools::md5sum(path)))
}

# ---------------------------------------------------------------------------
# Addresses and editions
# ---------------------------------------------------------------------------

# The month and year in an address or file name, as "March 2026", or NA. The
# OBR sometimes writes Spring or Autumn for the month.
edition_in <- function(x) {
  pattern <- paste0("(", paste(c(month.name, "spring", "autumn"), collapse = "|"),
                    ")[-_](20[0-9]{2})")
  found <- regmatches(x, regexpr(pattern, x, ignore.case = TRUE))
  if (length(found) == 0L) return(NA_character_)
  month <- tolower(sub(pattern, "\\1", found, ignore.case = TRUE))
  substr(month, 1L, 1L) <- toupper(substr(month, 1L, 1L))
  paste(month, sub(pattern, "\\2", found, ignore.case = TRUE))
}

# "March 2024" as a number that sorts by date, or NA.
edition_number <- function(x) {
  month <- match(tolower(sub(" .*$", "", x)), c(tolower(month.name), "spring", "autumn"))
  year  <- sub("^[A-Za-z]+ ", "", x)
  year[!grepl("^(19|20)[0-9]{2}$", year)] <- NA
  as.integer(year) * 12L + c(1:12, 3L, 11L)[month]
}

newest_first <- function(x) {
  x[order(edition_number(vapply(basename(x), edition_in, "")), file.mtime(x),
          decreasing = TRUE, na.last = TRUE)]
}

# The address of the newest edition of a workbook, given the links on the data
# page. For the EFO the page links the edition, and its workbooks have
# addresses made from the edition's name.
newest_address <- function(name, links) {
  if (grepl("^efo_", name)) {
    found   <- grep("economic-and-fiscal-outlook", links, value = TRUE)
    edition <- newest_first(found)[1L]
    edition <- if (is.na(edition)) NA_character_ else edition_in(edition)
    return(if (is.na(edition)) NA_character_ else efo_address(name, edition))
  }
  pattern <- paste0("/download/", WORKBOOKS[[name]]$slug, "(-[a-z]+-20[0-9]{2})?(-efo)?/$")
  newest_first(grep(pattern, links, value = TRUE))[1L]
}

# The address of one EFO workbook.
efo_address <- function(name, vintage) {
  slug <- WORKBOOKS[[name]]$slug
  if (name == "efo_economy" && edition_number(vintage) < edition_number("March 2024")) {
    slug <- "supplementary-economy-tables"
  }
  paste0(OBR_DOWNLOAD, tolower(sub(" ", "-", vintage)),
         "-economic-and-fiscal-outlook-", slug, "/")
}

# The links on the OBR's data page, read once a day in a session. Returns a
# list with `links`, or `problem` if the page could not be read.
obr_data_page <- function(refresh = FALSE) {
  held <- obr_session$page
  if (!refresh && !is.null(held) && difftime(Sys.time(), held$time, units = "hours") < 24) {
    return(held)
  }
  got <- obr_get(OBR_DATA_PAGE)
  if (!is.null(got$problem)) return(got)
  html  <- httr2::resp_body_string(got$resp)
  links <- regmatches(html, gregexpr("https?://obr\\.uk/[^\"'<> ]+", html))[[1L]]
  links <- unique(sub("/*$", "/", sub("[?#].*$", "", links)))
  obr_session$page <- list(links = links, time = Sys.time())
  obr_session$page
}

# ---------------------------------------------------------------------------
# Requests
# ---------------------------------------------------------------------------

# Make one request. Returns a list with the response in `resp`, or with
# `problem`, a sentence that says what went wrong.
#
# At most five requests go out in ten seconds. A refusal (the OBR's site
# answers 403 when requests come close together), an error at the OBR's end and
# a lost connection are tried again after one second and after three. httr2
# would wait as long as the server asks, so a wait of over 20 seconds is
# reported instead.
obr_get <- function(url) {
  resp <- tryCatch(
    httr2::request(url) |>
      httr2::req_user_agent("obr R package (https://github.com/charlescoverdale/obr)") |>
      httr2::req_throttle(capacity = 5, fill_time_s = 10) |>
      httr2::req_options(connecttimeout = 20, timeout = 300) |>
      httr2::req_retry(
        max_tries        = 3,
        max_seconds      = 20,
        retry_on_failure = TRUE,
        is_transient     = function(resp) {
          wait <- httr2::resp_retry_after(resp)
          (httr2::resp_status(resp) %in% c(403L, 429L) || httr2::resp_status(resp) >= 500L) &&
            (is.na(wait) || wait <= 20)
        },
        backoff          = function(i) c(1, 3)[min(i, 2L)]
      ) |>
      httr2::req_error(is_error = function(resp) FALSE) |>
      httr2::req_perform(),
    error = function(e) e
  )
  if (inherits(resp, "error")) {
    cause <- if (is.null(resp$parent)) resp else resp$parent
    cause <- sub("( \\[[^]]*\\])?:? *$", "", strsplit(conditionMessage(cause), "\n")[[1L]][1L])
    return(list(problem = paste0("The connection to obr.uk failed: ", cause, ".")))
  }
  status <- httr2::resp_status(resp)
  problem <- if (status %in% c(404L, 410L)) {
    paste0("There is no file at ", url)
  } else if (status %in% c(403L, 429L)) {
    sprintf("The OBR's website refused the request (HTTP %d). It does this when requests come close together; try again in a few minutes.", status)
  } else if (status >= 400L) {
    sprintf("The OBR's website answered with an error (HTTP %d).", status)
  } else if (!httr2::resp_has_body(resp)) {
    "The OBR's website sent an empty reply."
  }
  if (is.null(problem)) list(resp = resp) else list(problem = problem)
}

# The names of the files in a zip archive. Its index is at the end, so one that
# was cut short cannot be listed, and the result is NULL.
zip_contents <- function(path) {
  tryCatch(utils::unzip(path, list = TRUE)$Name,
           error = function(e) NULL, warning = function(w) NULL)
}

is_workbook <- function(path) "xl/workbook.xml" %in% zip_contents(path)

# Download a workbook to a temporary file in the folder of saved files. The OBR
# also has zip archives of several files, which are not workbooks.
obr_download <- function(url) {
  got <- obr_get(url)
  if (!is.null(got$problem)) return(got)
  body <- httr2::resp_body_raw(got$resp)
  if (length(body) < 4L || !identical(body[1:2], charToRaw("PK"))) {
    page <- grepl("html", httr2::resp_header(got$resp, "Content-Type", ""), fixed = TRUE)
    return(list(problem = sprintf("The OBR's website sent %s instead of a workbook from %s",
                                  if (page) "a web page" else "something else", url)))
  }
  file <- tempfile("obr_", tmpdir = obr_cache_dir(), fileext = ".part")
  writeBin(body, file)
  inside <- zip_contents(file)
  if (!"xl/workbook.xml" %in% inside) {
    unlink(file)
    return(list(problem = if (length(inside) == 0L) {
      "The download was cut short."
    } else {
      paste0("The OBR's website sent another kind of zip file instead of a workbook from ", url)
    }))
  }
  list(file = file, final_url = httr2::resp_url(got$resp))
}

# ---------------------------------------------------------------------------
# Saved files
# ---------------------------------------------------------------------------

obr_cache_dir <- function() {
  dir <- getOption("obr.cache_dir", default = tools::R_user_dir("obr", "cache"))
  if (!is.character(dir) || length(dir) != 1L || is.na(dir) || !nzchar(dir)) {
    cli::cli_abort("The option {.code obr.cache_dir} must be the path of one folder.", call = NULL)
  }
  if (!dir.exists(dir)) dir.create(dir, recursive = TRUE)
  dir
}

# Each edition is saved under its own name: the workbook, then the last part
# of its address.
saved_path <- function(name, url) {
  slug <- sub("[.]xlsx?$", "", basename(sub("[?#].*$", "", url)))
  file.path(obr_cache_dir(), paste0(name, "__", gsub("[^A-Za-z0-9-]+", "_", slug), ".xlsx"))
}

# The saved editions of a workbook, newest first.
saved_copies <- function(name) {
  newest_first(list.files(obr_cache_dir(), paste0("^", name, "__.*[.]xlsx$"), full.names = TRUE))
}

# A copy is used for a week, because the OBR sometimes corrects an edition
# after publishing it.
is_fresh <- function(path) {
  hours <- getOption("obr.cache_ttl", default = 24 * 7)
  if (!is.numeric(hours) || length(hours) != 1L || is.na(hours) || hours < 0) {
    cli::cli_abort("The option {.code obr.cache_ttl} must be one number of hours, zero or more.", call = NULL)
  }
  file.exists(path) && difftime(Sys.time(), file.mtime(path), units = "hours") < hours
}

#' Delete the files that obr has saved
#'
#' The package saves each workbook it downloads and uses the saved copy for
#' seven days. This deletes the copies, so the next call downloads again. To
#' replace one file only, use `refresh = TRUE` in the function that reads it.
#'
#' Two options change how files are saved:
#' * `options(obr.cache_dir = "data/obr")` saves them in that folder. The
#'   default is `tools::R_user_dir("obr", "cache")`. In a folder of your own,
#'   only files that obr downloaded are deleted.
#' * `options(obr.cache_ttl = 24)` uses a copy for that number of hours. `Inf`
#'   never downloads the same edition twice.
#'
#' Neither option stops a new edition from being used once the OBR publishes it.
#' To keep to one, name it with `vintage` in [get_efo_table()] or
#' [obr_headroom()]. The other functions have no such argument.
#'
#' If the OBR's website cannot be reached, the newest saved copy is used
#' however old it is, with a warning that gives its edition and date.
#'
#' @return `NULL`, invisibly.
#'
#' @examples
#' op <- options(obr.cache_dir = file.path(tempdir(), "obr"))
#' clear_cache()
#' options(op)
#'
#' @export
clear_cache <- function() {
  dir   <- obr_cache_dir()
  files <- list.files(dir, full.names = TRUE)
  files <- files[!dir.exists(files)]
  if (normalizePath(dir) != normalizePath(tools::R_user_dir("obr", "cache"), mustWork = FALSE)) {
    # Names given by this version and by earlier ones
    books <- c(names(WORKBOOKS), "efo_monthly_profiles", "forecast_revisions",
               "welfare_trends_october_2024")
    ours  <- paste0("^((", paste(books, collapse = "|"),
                    ")(__[A-Za-z0-9_-]+|_[a-z]+_[0-9]{4})?[.]xlsx|obr_[0-9a-f]+[.]part)$")
    files <- files[grepl(ours, basename(files))]
  }
  unlink(files)
  rm(list = ls(obr_session), envir = obr_session)
  cli::cli_inform("Deleted {length(files)} saved file{?s}.")
  invisible(NULL)
}
