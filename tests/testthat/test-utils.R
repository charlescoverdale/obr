test_that("clear_cache() runs without error", {
  op <- options(obr.cache_dir = tempfile("obr_test_cache_"))
  on.exit(options(op))
  dir.create(getOption("obr.cache_dir"), recursive = TRUE)
  expect_invisible(quiet(clear_cache()))
})

test_that("obr_cache_dir() creates and returns a directory", {
  op <- options(obr.cache_dir = tempfile("obr_test_dir_"))
  on.exit(options(op))
  d <- obr_cache_dir()
  expect_type(d, "character")
  expect_true(dir.exists(d))
})

test_that("obr_long() builds the standard schema", {
  out <- obr_long(
    period      = c("2024-25", "2025-26"),
    period_type = "fiscal_year",
    series      = "PSNB",
    value       = c(120.5, 110.2),
    unit        = "gbp_bn",
    metric_type = "level"
  )
  expect_named(out, c("period", "period_type", "series",
                      "metric_type", "value", "unit"))
  expect_equal(nrow(out), 2)
  expect_equal(out$series, c("PSNB", "PSNB"))
  expect_equal(out$unit, c("gbp_bn", "gbp_bn"))
})

test_that("every table's units and types are in the documented lists", {
  local_live()
  tables <- obr_efo_catalogue()
  read <- 0L
  for (id in tables$table_id) {
    x <- suppressWarnings(quiet(get_efo_table(id, vintage = "October 2026", period_type = "all")))
    if (is.null(x)) next
    read <- read + 1L
    expect_true(all(x$unit %in% OBR_UNITS), info = id)
    expect_true(all(x$metric_type %in% OBR_METRIC_TYPES), info = id)
    expect_true(all(x$period_type %in% OBR_PERIOD_TYPES), info = id)
  }
  expect_gte(read, 30L)
})
