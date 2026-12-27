# Finding and downloading the OBR's files.
#
# Which edition is the newest is read from the OBR's own list of data files,
# once a session. Two rules hold throughout:
#   - "there is no such file" (404) and "the OBR did not answer" (a refusal,
#     an outage, no connection) are different things. Only the first is a
#     reason to try an older edition. After the second the user gets the
#     newest edition already downloaded, with a warning that names it, or an
#     error.
#   - a download replaces a cached file only once it is complete and is a
#     workbook.

OBR_DATA_PAGE <- "https://obr.uk/data/"
OBR_DOWNLOAD  <- "https://obr.uk/download/"

# What this session has looked up: the links on the data page, and the
# address of the newest edition of each publication.
obr_session <- new.env(parent = emptyenv())

# Base request shared by every OBR call: user agent, polite throttle and
# transfer timeouts. httr2 sets no timeout of its own, so a server that
# accepts the connection and then stalls would hang the session (and a CRAN
# check) indefinitely. The low-speed limit aborts a transfer that moves under
# 1 byte/s for 60s, so slow but live downloads of the large databanks still
# finish.
obr_request <- function(url) {
  httr2::request(url) |>
    httr2::req_user_agent("obr R package (https://github.com/charlescoverdale/obr)") |>
    # Five requests in ten seconds. `rate =` alone would let 30 go at once.
    httr2::req_throttle(capacity = 5, fill_time_s = 10) |>
    httr2::req_options(
      connecttimeout  = 20L,
      low_speed_limit = 1L,
      low_speed_time  = 60L
    )
}

# Make one request and say what happened. `status` is
#   "ok"      the response is in `resp`
#   "missing" the OBR has nothing at this address
#   "failed"  it cannot be told: refused, out of order or no connection.
#             `reason` is a sentence for the user.
obr_perform <- function(url) {
  resp <- tryCatch(
    obr_request(url) |>
      # The OBR's site sometimes answers 403 when requests come close
      # together, and clears after a pause. The cap on total waiting keeps a
      # machine it refuses outright from sitting through the full backoff.
      httr2::req_retry(
        max_tries    = 3,
        max_seconds  = 5,
        # httr2 sleeps for as long as the server asks, whatever `max_seconds`
        # says. Report a long wait instead.
        is_transient = function(resp) {
          wait <- httr2::resp_retry_after(resp)
          httr2::resp_status(resp) %in% c(403L, 429L, 503L) &&
            (is.na(wait) || wait <= 20)
        },
        backoff      = function(i) min(10, 2 ^ i)
      ) |>
      httr2::req_error(is_error = function(resp) FALSE) |>
      httr2::req_perform(),
    error = function(e) e
  )
  if (inherits(resp, "error")) {
    cause <- resp$parent %||% resp
    what  <- sub("( \\[[^]]*\\])?:? *$", "", first_line(conditionMessage(cause)))
    return(list(status = "failed",
                reason = paste0("The connection to obr.uk failed: ", what, ".")))
  }
  code <- httr2::resp_status(resp)
  if (code < 400L && !httr2::resp_has_body(resp)) {
    return(list(status = "failed", reason = "The OBR's website sent an empty reply."))
  }
  if (code < 400L) return(list(status = "ok", resp = resp))
  if (code %in% c(404L, 410L)) {
    return(list(status = "missing", reason = paste0("There is no file at ", url)))
  }
  reason <- if (code %in% c(403L, 429L)) {
    sprintf("The OBR's website refused the request (HTTP %d). It does this when requests come close together; try again in a few minutes.", code)
  } else {
    sprintf("The OBR's website answered with an error (HTTP %d).", code)
  }
  list(status = "failed", reason = reason)
}

first_line <- function(x) strsplit(x, "\n", fixed = TRUE)[[1L]][1L]

# ---------------------------------------------------------------------------
# The cache
# ---------------------------------------------------------------------------

# Cache directory (platform-aware, base R).
obr_cache_dir <- function() {
  d <- getOption("obr.cache_dir", default = tools::R_user_dir("obr", "cache"))
  if (!dir.exists(d)) dir.create(d, recursive = TRUE)
  d
}

# Cache lifetime in hours, from the obr.cache_ttl option. The OBR sometimes
# corrects an edition in place (the March 2026 fiscal tables were corrected in
# June 2026), and some files are replaced at a fixed address, so a cached copy
# older than this is fetched again. The default is 7 days.
obr_cache_ttl <- function() {
  ttl <- getOption("obr.cache_ttl", default = 24 * 7)
  if (!is.numeric(ttl) || length(ttl) != 1L || is.na(ttl) || ttl < 0) {
    cli::cli_abort("Option {.code obr.cache_ttl} must be a single non-negative number of hours.")
  }
  ttl
}

is_fresh <- function(path) {
  if (!file.exists(path)) return(FALSE)
  age <- difftime(Sys.time(), file.info(path)$mtime, units = "hours")
  as.numeric(age) < obr_cache_ttl()
}

check_refresh <- function(refresh) {
  if (!is.logical(refresh) || length(refresh) != 1L || is.na(refresh)) {
    cli::cli_abort("{.arg refresh} must be a single {.cls logical} value.",
                   call = NULL)
  }
}

# Cache file name for one edition of a publication: the publication plus the
# last part of an address. Before 0.6.3 every edition shared one name, so the
# first file ever downloaded was served under each later edition's address.
edition_cache_name <- function(stem, url) {
  slug <- sub("\\.xlsx?$", "", basename(sub("[/?#]+$", "", sub("\\?.*$", "", url))))
  paste0(stem, "__", gsub("[^A-Za-z0-9-]+", "_", slug), ".xlsx")
}

# The cached editions of a publication, newest first.
cached_editions <- function(stem) {
  files <- list.files(obr_cache_dir(), full.names = TRUE,
                      pattern = paste0("^", stem, "_.*\\.xlsx$"))
  if (length(files) == 0L) return(files)
  edition <- forecast_date_to_index(vapply(basename(files), obr_url_vintage, ""))
  files[order(edition, file.info(files)$mtime, decreasing = TRUE, na.last = TRUE)]
}

# ---------------------------------------------------------------------------
# Downloading
# ---------------------------------------------------------------------------

# Download a workbook to a temporary file in the cache folder. Returns the
# list from obr_perform(), with `file` and `final_url` when it worked. The
# OBR serves a web page in place of some missing files, so a page counts as
# missing. A workbook is a zip archive, whose index is at the end, so a file
# cut short cannot be listed.
obr_download <- function(url) {
  got <- obr_perform(url)
  if (got$status != "ok") return(got)
  body <- httr2::resp_body_raw(got$resp)
  if (length(body) < 4L || !identical(body[1:2], charToRaw("PK"))) {
    type <- httr2::resp_content_type(got$resp) %||% ""
    if (grepl("html", type, fixed = TRUE)) {
      return(list(status = "missing", reason = paste0("There is no file at ", url)))
    }
    return(list(status = "failed",
                reason = "The OBR's website sent something other than a workbook."))
  }
  file <- tempfile("obr_", tmpdir = obr_cache_dir(), fileext = ".part")
  writeBin(body, file)
  whole <- tryCatch(nrow(utils::unzip(file, list = TRUE)) > 0L,
                    error = function(e) FALSE, warning = function(w) FALSE)
  if (!whole) {
    unlink(file)
    return(list(status = "failed", reason = "The download was cut short."))
  }
  list(status = "ok", file = file, final_url = httr2::resp_url(got$resp))
}

# Put a finished download in its place in the cache.
obr_keep <- function(file, filename) {
  path <- file.path(obr_cache_dir(), filename)
  if (!file.rename(file, path)) {
    file.copy(file, path, overwrite = TRUE)
    unlink(file)
  }
  cli::cli_inform(c("v" = "Saved to cache."))
  path
}

# What the callers need to know about a file.
obr_source <- function(path, url) {
  vintage <- obr_url_vintage(url) %||% obr_url_vintage(basename(path))
  list(
    path      = path,
    url       = url,
    vintage   = vintage,
    retrieved = file.info(path)$mtime,
    file_md5  = unname(tools::md5sum(path))
  )
}

# The file at one known address. A fresh cached copy is used without asking
# the OBR; an expired one is used, with a warning, if the OBR does not answer.
obr_fetch <- function(url, filename, refresh = FALSE, label = filename) {
  check_refresh(refresh)
  path <- file.path(obr_cache_dir(), filename)
  if (!refresh && is_fresh(path)) {
    cli::cli_inform(c("i" = "Loading from cache. Use {.code refresh = TRUE} to re-download."))
    return(obr_source(path, url))
  }
  cli::cli_inform(c("i" = "Downloading {label} from the OBR..."))
  got <- obr_download(url)
  if (got$status == "ok") return(obr_source(obr_keep(got$file, filename), url))
  if (file.exists(path)) {
    cli::cli_warn(c(
      "Could not download {label} again; using the copy from {format(file.info(path)$mtime, '%Y-%m-%d')}.",
      "x" = got$reason
    ))
    return(obr_source(path, url))
  }
  cli::cli_abort(c("Could not download {label}.", "x" = got$reason), call = NULL)
}

# ---------------------------------------------------------------------------
# Finding the newest edition
# ---------------------------------------------------------------------------

# The addresses linked from the OBR's data page, read once a session and
# again after a day. Returns the list from obr_perform() with `links`.
obr_data_links <- function(refresh = FALSE) {
  held <- obr_session$data_links
  if (!refresh && !is.null(held) && remembered(held$time)) return(held)
  got <- obr_perform(OBR_DATA_PAGE)
  if (got$status != "ok") return(got)
  html  <- httr2::resp_body_string(got$resp)
  links <- regmatches(html, gregexpr("https?://obr\\.uk/[^\"'<> ]+", html))[[1L]]
  links <- unique(sub("/*$", "/", sub("[?#].*$", "", links)))
  obr_session$data_links <- list(status = "ok", links = links, time = Sys.time())
  obr_session$data_links
}

remembered <- function(time) {
  as.numeric(difftime(Sys.time(), time, units = "hours")) < 24
}

# Month and year in an address, as a number that sorts, or NA.
edition_index <- function(x) {
  forecast_date_to_index(vapply(x, obr_url_vintage, "", USE.NAMES = FALSE))
}

# "march-2027" for the last `n` months, newest first.
recent_months <- function(n, today = Sys.Date()) {
  at <- as.integer(format(today, "%Y")) * 12L + as.integer(format(today, "%m")) -
    seq_len(n)
  sprintf("%s-%d", tolower(month.name)[at %% 12L + 1L], at %/% 12L)
}

# Addresses to try for one of the databases, best first. The data page links
# the current edition. The rest are for the day the OBR rearranges the page:
# the dated names it has used, for the last year, then the undated one.
database_addresses <- function(slug, links) {
  pattern <- paste0("/download/", slug, "(-[a-z]+-[0-9]{4})?(-efo)?/$")
  linked  <- grep(pattern, links, value = TRUE)
  linked  <- linked[order(edition_index(linked), decreasing = TRUE, na.last = TRUE)]
  dated   <- paste0(slug, "-", recent_months(12L))
  if (slug == "public-finances-databank") {
    dated <- c(rbind(dated, paste0(dated, "-efo")))
  }
  unique(c(linked, paste0(OBR_DOWNLOAD, c(dated, slug), "/")))
}

# Addresses to try for an EFO workbook, newest edition first: every edition
# the data page mentions and every one the package knows to have the file. If
# the page mentions none, the months since the last known edition as well.
efo_addresses <- function(kind, links) {
  known <- efo_vintage_table()
  known <- known$vintage[known[[EFO_FILES[[kind]]$column]]]
  on_page <- grep("economic-and-fiscal-outlook", links, value = TRUE)
  found <- unique(vapply(on_page, obr_url_vintage, "", USE.NAMES = FALSE))
  found <- found[!is.na(found)]
  if (length(found) == 0L) {
    now  <- as.integer(format(Sys.Date(), "%Y")) * 12L + as.integer(format(Sys.Date(), "%m"))
    gap  <- now - max(forecast_date_to_index(known))
    found <- vapply(recent_months(min(max(gap, 0L), 12L)), obr_url_vintage, "",
                    USE.NAMES = FALSE)
  }
  editions <- unique(c(found, known))
  editions <- editions[order(forecast_date_to_index(editions), decreasing = TRUE)]
  first <- min(forecast_date_to_index(known))
  editions <- editions[forecast_date_to_index(editions) >= first]
  vapply(editions, efo_address, "", kind = kind, USE.NAMES = FALSE)
}

# The newest edition of a publication. `addresses` turns the links on the
# data page into addresses to try, best first.
obr_newest <- function(stem, label, addresses, refresh = FALSE) {
  check_refresh(refresh)
  use <- function(path, url) {
    assign(stem, list(name = basename(path), url = url, time = Sys.time()),
           envir = obr_session)
    obr_source(path, url)
  }
  from_cache <- function(path, url) {
    cli::cli_inform(c("i" = "Loading from cache. Use {.code refresh = TRUE} to re-download."))
    use(path, url)
  }

  held <- obr_session[[stem]]
  if (!refresh && !is.null(held) && remembered(held$time)) {
    path <- file.path(obr_cache_dir(), held$name)
    if (is_fresh(path)) {
      cli::cli_inform(c("i" = "Loading from cache. Use {.code refresh = TRUE} to re-download."))
      return(obr_source(path, held$url))
    }
  }

  page <- obr_data_links(refresh)
  if (page$status == "failed") return(newest_cached(stem, label, page$reason))

  announced <- FALSE
  for (url in addresses(page$links %||% character(0))) {
    dated <- !is.na(edition_index(url))
    # A file at an undated address is cached under the name the OBR gives it,
    # which has the edition in it.
    path <- if (dated) {
      file.path(obr_cache_dir(), edition_cache_name(stem, url))
    } else {
      c(cached_editions(stem), "")[[1L]]
    }
    if (!refresh && is_fresh(path)) return(from_cache(path, url))
    if (!announced) {
      cli::cli_inform(c("i" = "Downloading the {label} from the OBR..."))
      announced <- TRUE
    }
    got <- obr_download(url)
    if (got$status == "missing") next
    if (got$status == "failed") return(newest_cached(stem, label, got$reason))
    name <- edition_cache_name(stem, if (dated) url else got$final_url)
    return(use(obr_keep(got$file, name), url))
  }
  newest_cached(stem, label, paste(
    "No current file was found on the OBR's website.",
    "If it has moved, please file an issue at https://github.com/charlescoverdale/obr/issues."
  ))
}

# The fallback when the OBR cannot be reached: the newest edition already
# downloaded. The user is told which, since a newer one may be out.
newest_cached <- function(stem, label, reason) {
  files <- cached_editions(stem)
  if (length(files) == 0L) {
    cli::cli_abort(c("Could not get the {label} from the OBR.", "x" = reason),
                   call = NULL)
  }
  path <- files[[1L]]
  edition <- obr_url_vintage(basename(path)) %||% "undated"
  cli::cli_warn(c(
    "Using the {edition} edition of the {label}, downloaded on {format(file.info(path)$mtime, '%Y-%m-%d')}. There may be a newer one.",
    "x" = reason
  ))
  obr_source(path, cached_address(path))
}

# The address a cached file came from, where its name still has it.
cached_address <- function(path) {
  slug <- sub("^.*__", "", tools::file_path_sans_ext(basename(path)))
  if (!grepl("__", basename(path), fixed = TRUE) || !grepl("^[a-z0-9-]+$", slug)) {
    return(NA_character_)
  }
  paste0(OBR_DOWNLOAD, slug, "/")
}
