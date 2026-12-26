# The EFO tables: arguments offline, then values in the OBR's own files.

test_that("the catalogue and the list of measures work offline", {
  tables <- obr_efo_catalogue()
  expect_s3_class(tables, "data.frame")
  expect_true(all(c("6.5", "1.7", "1.14") %in% tables$table_id))
  expect_equal(anyDuplicated(tables$table_id), 0L)
  expect_setequal(tables$file, c("aggregates", "economy"))
  m <- list_efo_economy_measures()
  expect_setequal(m$measure, c("inflation", "labour", "output_gap"))
})

test_that("bad arguments are refused", {
  expect_error(get_efo_economy("NOT_A_MEASURE"), "should be one of")
  expect_error(get_efo_table("99.99"), "Unknown EFO table id")
  expect_error(get_efo_table(c("6.5", "1.7")), "single character")
  expect_error(get_efo_table(NULL), "single character")
  expect_error(get_efo_table("6.5", period_type = "month"), "should be one of")
})

test_that("an edition without the tables is refused before any download", {
  asked <- local_obr()
  expect_error(quiet(get_efo_fiscal(vintage = "March 2020")), "March 2024")
  expect_error(quiet(get_efo_economy(vintage = "March 2015")), "March 2020")
  expect_length(asked(), 0L)
})

test_that("a pin applies to every EFO function and an argument beats it", {
  b <- workbook(list("6.5" = sheet_of(
    "6.5 Components of net borrowing", c(NA, "\u00a3 billion"),
    c(NA, "2028-29", "2029-30"), c("Current budget deficit", -5, -23.6),
    c("Net borrowing", 86, 63.4))))
  at <- function(v) sub("^https://obr.uk/", "", efo_address(v, "aggregates"))
  local_obr(stats::setNames(list(b, b), at(c("March 2026", "March 2025"))))
  quiet(obr_pin("March 2026"))
  expect_equal(obr_provenance(quiet(get_efo_fiscal()))$vintage, "March 2026")
  expect_equal(obr_provenance(quiet(obr_headroom()))$vintage, "March 2026")
  expect_equal(obr_provenance(quiet(get_efo_fiscal(vintage = "March 2025")))$vintage,
               "March 2025")
})

# Published figures: the borrowing forecasts are in the summary table of each
# EFO, and inflation and unemployment in its economy overview.
test_that("fiscal tables have the published values", {
  local_live()
  mar <- quiet(get_efo_fiscal(vintage = "March 2026"))
  expect_named(mar, heading_cols)
  expect_equal(value_of(mar, period = "2025-26", series = "Net borrowing"), 132.7, tolerance = 5e-4)
  expect_equal(value_of(mar, period = "2029-30", series = "Net borrowing"), 63.4, tolerance = 1e-3)
  oct <- quiet(get_efo_fiscal(vintage = "October 2026"))
  expect_equal(value_of(oct, period = "2029-30", series = "Net borrowing"), 73.8, tolerance = 1e-3)
  expect_true(all(mar$unit == "gbp_bn" & mar$period_type == "fiscal_year"))
  expect_equal(quiet(get_efo_table("6.5", vintage = "March 2026"))$value, mar$value)
})

test_that("the borrowing table adds up in every edition", {
  local_live()
  for (e in with(obr_efo_vintages(), vintage[fiscal_tables])) {
    x <- quiet(get_efo_fiscal(vintage = e))
    v <- function(s) value_of(x, series = s)
    expect_gte(length(v("Net borrowing")), 6L)
    deficit <- v("Current expenditure") + v("Depreciation") - v("Current receipts")
    expect_equal(v("Net borrowing"), deficit + v("Net investment"), tolerance = 1e-4, info = e)
    expect_equal(quiet(obr_headroom(e))$value, -deficit, tolerance = 1e-3, info = e)
    expect_equal(anyDuplicated(x[c("period", "series", "heading")]), 0L, info = e)
  }
})

test_that("growth, index and annual rows of the inflation table stay apart", {
  local_live()
  q <- quiet(get_efo_economy("inflation", vintage = "October 2026"))
  expect_true(all(q$period_type == "quarter"))
  expect_equal(anyDuplicated(q[c("period", "series", "heading", "unit")]), 0L)
  growth <- q[q$series == "CPI" & q$metric_type == "yoy_pct", ]
  index  <- q[grepl("^CPI", q$series) & q$metric_type == "index" & !grepl("CPIH", q$series), ]
  expect_true(all(growth$unit == "pct") && all(index$unit == "index"))
  # CPI inflation peaked at 10.7 per cent in 2022Q4 (ONS series D7G7)
  expect_equal(round(value_of(growth, period = "2022Q4"), 1), 10.7)
  # The growth rate is the change in the index over four quarters
  i <- stats::setNames(index$value, index$period)
  p <- paste0(2010:2030, "Q2")
  g <- 100 * (i[p[-1]] / i[p[-length(p)]] - 1)
  expect_equal(unname(g), growth$value[match(p[-1], growth$period)], tolerance = 5e-3)
  y <- quiet(get_efo_economy("inflation", vintage = "October 2026", period_type = "calendar_year"))
  expect_true(all(y$period_type == "calendar_year"))
})

test_that("sheets without numbers return NULL with a warning", {
  local_live()
  expect_warning(out <- quiet(get_efo_table("6.11", vintage = "October 2026")),
                 "no numbers in the October 2026 edition")
  expect_null(out)
})

test_that("the sub-sectors add up to the public sector", {
  local_live()
  x <- as.data.frame(quiet(get_efo_table("6.4", vintage = "October 2026")))
  expect_named(x, c(heading_cols, "sub_sector"))
  whole <- x$sub_sector == "Public sector"
  row   <- paste(x$heading, x$series)
  parts <- tapply(x$value[!whole], row[!whole], sum)
  expect_equal(unname(c(parts[row[whole]])), x$value[whole], tolerance = 1e-6)
})

test_that("index-linked gilts are a share of GDP, not an index", {
  local_live()
  x <- quiet(get_efo_table("6.13", vintage = "October 2026"))
  expect_true("Index-linked gilts" %in% x$series)
  expect_true(all(x$unit == "pct"))
})
