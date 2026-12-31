# Finding, downloading and saving files, and what happens when that fails.

saved <- function() list.files(obr_cache_dir())

test_that("the newest edition on the data page is used, saved and used again", {
  older <- "download/public-finances-databank-march-2026-efo/"
  with_obr(links = c(older, at$bank), {
    x <- get_public_finances()
    from <- attr(x, "source")
    expect_equal(from$vintage, "November 2026")
    expect_equal(from$source_url, paste0("https://obr.uk/", at$bank))
    expect_equal(from$file_md5, unname(tools::md5sum(test_path("files", "databank.xlsx"))))
    expect_equal(saved(), "public_finances_databank__public-finances-databank-november-2026.xlsx")
    expect_equal(asked$for_, c("data/", at$bank))
    expect_equal(get_public_finances(), x)
    expect_length(asked$for_, 2L)
    # refresh = TRUE, or a copy more than a week old, is downloaded again
    get_public_finances(refresh = TRUE)
    expect_equal(sum(asked$for_ == at$bank), 2L)
    Sys.setFileTime(list.files(obr_cache_dir(), full.names = TRUE), Sys.time() - 8 * 86400)
    get_public_finances()
    expect_equal(sum(asked$for_ == at$bank), 3L)
  })
})

test_that("a link without a date is saved under the edition it leads to", {
  with_obr({
    expect_equal(attr(get_policy_measures(), "source")$vintage, "October 2026")
    expect_equal(saved(), "policy_measures_database__Policy_measures_database_October_2026.xlsx")
    get_policy_measures()
    expect_equal(sum(asked$for_ == at$measures), 1L)
  })
})

bad_replies <- list(
  "HTTP 503"                = reply("Down", status = 503L),
  "refused the request"     = reply("No", status = 403L),
  "no file at"              = reply("Gone", status = 404L),
  "a web page instead"      = reply("<html>We have moved</html>"),
  "something else instead"  = reply("hello there", "text/plain"),
  "empty reply"             = reply(raw(0), "application/octet-stream"),
  "cut short"               = {
    whole <- workbook("databank.xlsx")$body
    reply(whole[seq_len(length(whole) %/% 2L)], "application/octet-stream")
  },
  "another kind of zip"     = {
    # A zip archive that holds one empty file, as bytes, because zip() needs a
    # program that a computer may not have
    reply(as.raw(c(0x50, 0x4b, 3, 4, 10, rep(0, 21), 1, 0, 0, 0, 0x61,
                   0x50, 0x4b, 1, 2, 10, 0, 10, rep(0, 21), 1, rep(0, 17), 0x61,
                   0x50, 0x4b, 5, 6, 0, 0, 0, 0, 1, 0, 1, 0, 47, 0, 0, 0, 31, 0, 0, 0, 0, 0)),
          "application/zip")
  },
  "Could not resolve host"  = function() stop("Could not resolve host: obr.uk")
)

test_that("a failed download is one clear error, and leaves nothing behind", {
  for (why in names(bad_replies)) {
    site <- stats::setNames(bad_replies[why], at$bank)
    with_obr(site = site, {
      err <- tryCatch(get_public_finances(), error = conditionMessage)
      expect_match(err, "Could not get the Public Finances Databank")
      expect_match(gsub("\\s+", " ", err), why)
      expect_length(saved(), 0L)
    })
  }
})

test_that("a saved copy is used when a download fails, with its edition and date", {
  for (why in names(bad_replies)) {
    site <- whole_site()
    with_obr(site = site, {
      get_public_finances()
      path <- list.files(obr_cache_dir(), full.names = TRUE)
      Sys.setFileTime(path, as.POSIXct("2026-12-01 12:00"))
      before <- tools::md5sum(path)
      httr2::with_mocked_responses(function(req) {
        if (!grepl("databank", req$url)) return(reply(paste0("https://obr.uk/", at$bank)))
        if (is.function(bad_replies[[why]])) bad_replies[[why]]() else bad_replies[[why]]
      }, expect_warning(x <- get_public_finances(), "November 2026 edition saved on 2026-12-01"))
      expect_equal(pick(x, series = "Public sector net borrowing", period = "2020-21"), 310.834)
      expect_equal(tools::md5sum(path), before)
    })
  }
})

test_that("a saved copy that was damaged since is downloaded again, and never used", {
  damage <- function(path) {
    whole <- readBin(path, "raw", file.size(path))
    writeBin(whole[seq_len(length(whole) %/% 2L)], path)
  }
  with_obr({
    x <- get_public_finances()
    path <- list.files(obr_cache_dir(), full.names = TRUE)
    damage(path)
    expect_equal(as.data.frame(get_public_finances()), as.data.frame(x))
    expect_equal(sum(asked$for_ == at$bank), 2L)
    # and used again now that it is whole
    get_public_finances()
    expect_equal(sum(asked$for_ == at$bank), 2L)
    # Without the OBR there is an error, not a table from half a file
    damage(path)
    httr2::with_mocked_responses(function(req) {
      if (grepl("databank", req$url)) reply("Down", status = 503L) else reply(paste0("https://obr.uk/", at$bank))
    }, expect_error(get_public_finances(), "Nothing is saved"))
  })
})

test_that("a data page that is down or has changed is an error that says so", {
  down <- c(whole_site(), list("data/" = reply("Down", status = 503L)))
  with_obr(site = down, expect_error(get_public_finances(), "HTTP 503"))
  with_obr(links = "something/else/", {
    expect_error(get_public_finances(), "not among the links")
    expect_error(get_efo_table("6.5"), "not among the links")
  })
})

test_that("an edition asked for by name is never replaced by another", {
  with_obr({
    get_efo_table("6.5")
    expect_error(get_efo_table("6.5", vintage = "March 2025"), "There is no file at")
    expect_error(obr_headroom("April 2026"), "Could not get the April 2026 EFO fiscal tables")
  })
})

test_that("files are saved per edition, with the right address for each", {
  expect_equal(efo_address("efo_economy", "November 2022"),
    "https://obr.uk/download/november-2022-economic-and-fiscal-outlook-supplementary-economy-tables/")
  links <- paste0("https://obr.uk/", c(
    "efo/economic-and-fiscal-outlook-october-2026/",
    "download/long-term-economic-determinants-march-2027-economic-and-fiscal-outlook/",
    "download/historical-public-finances-database/"))
  expect_equal(newest_address("efo_aggregates", links), paste0("https://obr.uk/", at$fiscal("march-2027")))
  expect_true(is.na(newest_address("historical_forecasts", links)))
})

test_that("a long wait asked for by the website is reported, not slept through", {
  sent <- NULL
  httr2::with_mocked_responses(function(req) { sent <<- req; reply("x") }, obr_get("https://obr.uk/x"))
  again <- sent$policies$retry_is_transient
  expect_true(again(httr2::response(503L)))
  expect_true(again(httr2::response(403L)))
  expect_false(again(httr2::response(404L)))
  expect_false(again(httr2::response(503L, headers = "Retry-After: 3600")))
  expect_equal(sent$options$timeout, 300)
})

test_that("clear_cache() deletes this package's files and nobody else's", {
  with_obr({
    get_public_finances()
    mine <- c("thesis.docx", "forecasts.xlsx", "efo_economy_notes.xlsx")
    file.create(file.path(obr_cache_dir(), c(mine, "efo_economy_march_2026.xlsx", "forecast_revisions__x.xlsx")))
    clear_cache()
    expect_setequal(saved(), mine)
    get_public_finances()
    expect_equal(asked$for_, rep(c("data/", at$bank), 2L))
  })
})

test_that("bad options are refused", {
  with_obr({
    for (bad in list(-1, "a week", NA_real_, c(1, 2))) {
      options(obr.cache_ttl = bad)
      expect_error(get_public_finances(), "obr.cache_ttl")
    }
    options(obr.cache_dir = NA)
    expect_error(clear_cache(), "obr.cache_dir")
  })
})
