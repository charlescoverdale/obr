# The tests read small extracts of the OBR's own workbooks, in the folder
# files/ (made by data-raw/test_files.R), and use a stand-in for obr.uk, so
# only test-live.R needs the internet.

at <- list(
  bank     = "download/public-finances-databank-november-2026/",
  forecast = "download/historical-official-forecasts-database-october-2026/",
  measures = "download/policy-measures-database/",
  efo      = "download/october-2026-economic-and-fiscal-outlook-detailed-forecast-tables-zip-file/",
  fiscal   = function(e) paste0("download/", e, "-economic-and-fiscal-outlook-detailed-forecast-tables-aggregates/"),
  economy  = function(e) paste0("download/", e, "-economic-and-fiscal-outlook-detailed-forecast-tables-economy/")
)

# A reply from the stand-in: a file, or any other body.
reply <- function(body = character(0), type = "text/html", status = 200L, url = "https://obr.uk/") {
  if (is.character(body)) body <- charToRaw(paste(body, collapse = ""))
  httr2::response(status, url = url, headers = paste("Content-Type:", type), body = body)
}
workbook <- function(name, url = "https://obr.uk/") {
  path <- test_path("files", name)
  reply(readBin(path, "raw", file.size(path)), "application/octet-stream", url = url)
}

# The whole of the OBR's site, as named replies: the name is the address after
# https://obr.uk/. Anything else is a 404.
whole_site <- function() {
  site <- list(
    workbook("databank.xlsx"), workbook("forecasts.xlsx"),
    workbook("measures.xlsx", "https://obr.uk/docs/dlm_uploads/Policy_measures_database_October_2026.xlsx"),
    workbook("fiscal_october_2026.xlsx"), workbook("fiscal_november_2025.xlsx"),
    workbook("economy_october_2026.xlsx"), workbook("economy_october_2024.xlsx")
  )
  names(site) <- c(at$bank, at$forecast, at$measures, at$fiscal("october-2026"), at$fiscal("november-2025"),
                   at$economy("october-2026"), at$economy("october-2024"))
  site
}

# Run code with the stand-in for obr.uk, in an empty folder for saved files.
# `links` are the addresses on the data page. Messages are dropped; warnings
# and errors are not. `asked$for_` lists the addresses that were asked for.
asked <- new.env()
with_obr <- function(code, site = whole_site(), links = c(at$bank, at$forecast, at$measures, at$efo)) {
  dir <- tempfile("obr_")
  dir.create(dir)
  op <- options(obr.cache_dir = dir, obr.cache_ttl = NULL)
  rm(list = ls(obr_session), envir = obr_session)
  asked$for_ <- character(0)
  on.exit({
    options(op)
    rm(list = ls(obr_session), envir = obr_session)
    unlink(dir, recursive = TRUE)
  })
  page <- paste0('<a href="https://obr.uk/', links, '?x=1">x</a>', collapse = "\n")
  answer <- function(req) {
    address <- sub("^https://obr.uk/", "", req$url)
    asked$for_ <- c(asked$for_, address)
    got <- site[[address]]
    if (is.function(got)) return(got())
    if (is.null(got)) got <- if (address == "data/") reply(page) else reply("Not found", status = 404L)
    got
  }
  httr2::with_mocked_responses(answer, suppressMessages(code))
}

# One value: pick(x, period = "2029-30", series = "Net borrowing")
pick <- function(x, ..., column = "value") {
  want <- list(...)
  for (f in names(want)) x <- x[x[[f]] %in% want[[f]], ]
  x[[column]]
}
