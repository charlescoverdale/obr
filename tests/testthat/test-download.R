# Finding and downloading files, against a stand-in for obr.uk.

book <- function() workbook(list(Data = sheet_of(c("a", "1"))))
databank <- function(refresh = FALSE) databank_source(refresh)
bank <- function(edition) paste0("download/public-finances-databank-", edition, "/")

test_that("the newest edition on the data page is used", {
  b <- book()
  site <- stats::setNames(list(b, b), bank(c("march-2026-efo", "november-2026")))
  asked <- local_obr(site, page = names(site))
  src <- quiet(databank())
  expect_equal(src$vintage, "November 2026")
  expect_equal(src$url, "https://obr.uk/download/public-finances-databank-november-2026/")
  expect_equal(basename(src$path),
               "public_finances_databank__public-finances-databank-november-2026.xlsx")
  expect_equal(src$file_md5, unname(tools::md5sum(b)))
  expect_equal(asked(), c("data/", bank("november-2026")))
  # The second time nothing is asked for
  again <- quiet(databank())
  expect_equal(again$path, src$path)
  expect_length(asked(), 2L)
})

test_that("a refusal is not taken for a missing file", {
  b <- book()
  site <- stats::setNames(list(503L, b), bank(c("november-2026", "march-2026-efo")))
  local_obr(site, page = names(site))
  # Nothing downloaded before: stop, do not hand over March
  expect_error(quiet(databank()), "HTTP 503")
  expect_length(list.files(obr_cache_dir()), 0L)
})

test_that("an older copy is used after a refusal, with a warning that names it", {
  b <- book()
  site <- stats::setNames(list(403L), bank("november-2026"))
  local_obr(site, page = names(site))
  held <- file.path(obr_cache_dir(),
                    "public_finances_databank__public-finances-databank-march-2026-efo.xlsx")
  file.copy(b, held)
  expect_warning(src <- quiet(databank()), "March 2026 edition")
  expect_equal(src$vintage, "March 2026")
  expect_equal(src$url, "https://obr.uk/download/public-finances-databank-march-2026-efo/")
})

test_that("an edition that is missing moves on to the one before", {
  b <- book()
  site <- stats::setNames(list(404L, b), bank(c("november-2026", "march-2026-efo")))
  local_obr(site, page = names(site))
  expect_equal(quiet(databank())$vintage, "March 2026")
})

test_that("a rearranged data page does not hide the file", {
  b <- book()
  last_month <- recent_months(1L)
  local_obr(stats::setNames(list(b), bank(last_month)), page = "something-else/")
  expect_equal(tolower(gsub(" ", "-", quiet(databank())$vintage)), last_month)
})

test_that("a file at an undated address is named after its edition", {
  b <- book()
  final <- "https://obr.uk/docs/dlm_uploads/Policy_measures_database_October_2026.xlsx"
  local_obr(list("download/policy-measures-database/" = list(b, final)))
  src <- quiet(measures_source())
  expect_equal(src$vintage, "October 2026")
  expect_equal(basename(src$path),
               "policy_measures_database__Policy_measures_database_October_2026.xlsx")
})

test_that("refresh = TRUE downloads again and an expired copy is replaced", {
  b <- book()
  site <- stats::setNames(list(b), bank("november-2026"))
  asked <- local_obr(site, page = names(site))
  path <- quiet(databank())$path
  quiet(databank(refresh = TRUE))
  expect_equal(sum(asked() == names(site)), 2L)
  Sys.setFileTime(path, Sys.time() - 8 * 86400)
  quiet(databank())
  expect_equal(sum(asked() == names(site)), 3L)
  expect_true(is_fresh(path))
  expect_error(databank(refresh = "yes"), "refresh")
})

test_that("bad downloads are reported and never replace a good file", {
  b <- book()
  whole <- file_bytes(b)
  reply <- function(body, type = "application/octet-stream") {
    function(req) httr2::response(200L, url = req$url, body = body,
                                  headers = paste0("Content-Type: ", type))
  }
  local_obr(list(
    "ok"    = b,
    "short" = reply(whole[seq_len(length(whole) %/% 2L)]),
    "text"  = reply(charToRaw("hello")),
    "page"  = reply(charToRaw("<html>"), "text/html; charset=UTF-8"),
    "empty" = reply(raw(0)),
    "down"  = function(req) stop("Could not resolve host")
  ))
  get <- function(x, refresh = TRUE) {
    quiet(obr_fetch(paste0("https://obr.uk/", x), "f.xlsx", refresh, "the file"))
  }
  expect_error(get("short"), "cut short")
  expect_error(get("text"), "other than a workbook")
  expect_error(get("page"), "no file")
  expect_error(get("empty"), "empty reply")
  expect_error(get("down"), "Could not resolve host")
  good <- get("ok")
  for (x in c("short", "text", "page", "empty", "down")) {
    expect_warning(src <- get(x), "using the copy from")
    expect_equal(src$file_md5, good$file_md5)
  }
  expect_equal(list.files(obr_cache_dir()), "f.xlsx")
})

test_that("every edition has its own cache file", {
  name <- function(e) edition_cache_name("public_finances_databank",
                                         paste0("https://obr.uk/", bank(e)))
  expect_equal(name("october-2026-efo"),
               "public_finances_databank__public-finances-databank-october-2026-efo.xlsx")
  expect_false(name("october-2026-efo") == name("march-2026-efo"))
})

test_that("obr_cache_ttl() defaults to 7 days and rejects bad values", {
  op <- options(obr.cache_ttl = NULL)
  on.exit(options(op))
  expect_equal(obr_cache_ttl(), 168)
  for (bad in list(-1, "a week", NA_real_, c(1, 2))) {
    options(obr.cache_ttl = bad)
    expect_error(obr_cache_ttl(), "non-negative")
  }
})

test_that("requests carry connect and stall timeouts", {
  req <- obr_request("https://obr.uk/download/example/")
  expect_equal(req$options$connecttimeout, 20L)
  expect_equal(req$options$low_speed_limit, 1L)
  expect_equal(req$options$low_speed_time, 60L)
  expect_match(req$options$useragent, "obr R package", fixed = TRUE)
})

test_that("recent_months() counts back over a year end", {
  expect_equal(recent_months(3L, as.Date("2027-02-10")),
               c("february-2027", "january-2027", "december-2026"))
})

test_that("clear_cache() removes this package's files and forgets addresses", {
  b <- book()
  site <- stats::setNames(list(b), bank("november-2026"))
  asked <- local_obr(site, page = names(site))
  quiet(databank())
  writeLines("mine", file.path(obr_cache_dir(), "notes.txt"))
  expect_message(expect_message(clear_cache(), "Removed 1"), "Left 1")
  expect_equal(list.files(obr_cache_dir()), "notes.txt")
  quiet(databank())
  expect_equal(asked(), rep(c("data/", names(site)), 2L))
})

test_that("a wait of an hour is reported, not slept through", {
  sent <- NULL
  httr2::local_mocked_responses(function(req) {
    sent <<- req
    httr2::response(200L, body = charToRaw("{}"))
  })
  obr_perform("https://obr.uk/x")
  worth <- sent$policies$retry_is_transient
  busy <- function(...) httr2::response(503L, headers = list(...))
  expect_true(worth(busy()))
  expect_true(worth(busy(`Retry-After` = "5")))
  expect_false(worth(busy(`Retry-After` = "3600")))
})
