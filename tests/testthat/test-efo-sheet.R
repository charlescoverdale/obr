# Reading one EFO sheet, on small workbooks laid out like the OBR's.

read_table <- function(id, ..., sheet = id) {
  path <- workbook(stats::setNames(list(sheet_of(...)), sheet))
  read_efo_table(path, efo_catalogue_lookup(id))
}

test_that("cells are cleaned without losing digits", {
  path <- workbook(list(a = sheet_of(c("  Net\u00a0 borrowing \n1", "0.1234567890123"), c("", "x"))))
  cells <- read_sheet_cells(path, "a")
  expect_equal(cells[1, 1], "Net borrowing 1")
  expect_equal(as.numeric(cells[1, 2]), 0.1234567890123, tolerance = 1e-15)
  expect_true(is.na(cells[2, 1]))
  expect_equal(mend_words(c("Private consu-mption", "Net acquisiti-on of valuables", "non-dom")),
               c("Private consumption", "Net acquisition of valuables", "non-dom"))
})

test_that("footnote marks go and real digits stay", {
  expect_equal(
    strip_footnotes(c("Gross investment1", "borrowers1,2", "borrowers3, 4",
                      "BoE3 (b)", "VAT3", "Surcharge and EGL)3", "Income tax 2")),
    c("Gross investment", "borrowers", "borrowers", "BoE (b)", "VAT",
      "Surcharge and EGL)", "Income tax")
  )
  same <- c("2008Q1", "2024", "Jan 1987=100", "Employment (16+)", "CO2", "Income tax")
  expect_equal(strip_footnotes(same), same)
})

test_that("periods are recognised in every form the OBR uses", {
  p <- as_periods(c("2024Q1", "2024 Q1", "Q1 2024", "2024", "2024-25", "2024/25",
                    "1999-00", "2028-292", "2028-30", "Total", NA))
  expect_equal(p$period, c("2024Q1", "2024Q1", "2024Q1", "2024", "2024-25", "2024-25",
                           "1999-00", "2028-29", NA, NA, NA))
  expect_equal(p$period_type[c(1, 4, 5)], c("quarter", "calendar_year", "fiscal_year"))
})

test_that("a mistyped year is corrected only when it cannot be right", {
  expect_message(
    p <- read_periods(c("2026-27", "2027-28", "2028-29", "2023-30", "2030-31"), "rents"),
    "2023-30"
  )
  expect_equal(p$period[4], "2029-30")
  # Two labels changed places
  expect_message(p <- read_periods(c("2024", "2025", "2026", "2027", "2029", "2028")), "2029")
  expect_equal(p$period, as.character(2024:2029))
  # A repeated year
  expect_message(p <- read_periods(c("2020", "2021", "2022", "2022", "2024", "2025")), "2022")
  expect_equal(p$period[4], "2023")
  # A gap is left alone
  gap <- c("2020", "2021", "2022", "2023", "2030")
  expect_silent(p <- read_periods(gap))
  expect_equal(p$period, gap)
})

test_that("units come from the nearest text that states one", {
  expect_equal(stated_unit("Average weekly earnings growth (per cent)"), c("yoy_pct", "pct"))
  expect_equal(stated_unit("Per cent of GDP"), c("pct", "pct"))
  expect_equal(stated_unit("\u00a3 billion"), c("level", "gbp_bn"))
  expect_equal(stated_unit("CPI (2015=100)"), c("index", "index"))
  expect_equal(stated_unit("Employment (16+, millions)"), c("level", "count_mn"))
  expect_null(stated_unit("Net borrowing"))
  expect_null(stated_unit(NA_character_))
  meta <- list(table_id = "x", default_metric_type = "level", default_unit = NA_character_)
  # Growth and index of the same thing, told apart by their heading
  expect_equal(series_unit(meta, "CPI", "Year-on-year growth"), c("yoy_pct", "pct"))
  expect_equal(series_unit(meta, "CPI", "Index (2015=100)"), c("index", "index"))
  # Nothing says: the unit stays unknown
  expect_true(is.na(series_unit(meta, "Mystery series")[2]))
})

test_that("a fiscal table keeps its headings and drops its notes", {
  tab <- read_table("6.5",
    c("Back to contents"),
    c("6.5 Components of net borrowing"),
    c(NA, "\u00a3 billion"),
    c(NA, "Outturn", "Forecast"),
    c(NA, "2025-26", "2026-27"),
    c("Current budget"),
    c("Current receipts1", "1200", "1300"),
    c("Current expenditure", "1190", "1250"),
    c("of which:"),
    c("Debt interest", "110", "120"),
    c(NA),
    c("Net borrowing", "130", "115"),
    c("1 Receipts exclude something."),
    c("Note: a note.")
  )
  d <- tab$data
  expect_equal(unique(d$series),
               c("Current receipts", "Current expenditure", "Debt interest", "Net borrowing"))
  expect_equal(d$heading[d$period == "2026-27"],
               c("Current budget", "Current budget",
                 "Current budget > Current expenditure", ""))
  expect_equal(d$value[d$series == "Net borrowing"], c(130, 115))
  expect_true(all(d$unit == "gbp_bn" & d$metric_type == "level"))
})

test_that("a quarterly table keeps growth and index apart", {
  quarters <- paste0(rep(2024:2025, each = 4), "Q", 1:4)
  rows <- Map(function(p, g, i) c(p, g, i), quarters, 2 + 1:8 / 10, 130 + 1:8)
  tab <- do.call(read_table, c(list("1.7",
    c(NA, "1.7 Inflation"),
    c(NA, "Year-on-year growth (per cent)", "Index (2015=100)"),
    c("Period", "CPI", "CPI")), unname(rows)))
  d <- tab$data
  expect_equal(nrow(d), 16L)
  expect_equal(value_of(d, period = "2025Q1", metric_type = "yoy_pct"), 2.5)
  expect_equal(value_of(d, period = "2025Q1", metric_type = "index"), 135)
  expect_equal(anyDuplicated(d[c("period", "series", "heading", "unit")]), 0L)
})

test_that("a table is found by its title when it has been renumbered", {
  path <- workbook(list(
    "6.4" = sheet_of("6.4 Something else", c(NA, "2025-26", "2026-27"), c("A", 1, 2)),
    "6.7" = sheet_of("6.7 Components of net borrowing", c(NA, "\u00a3 billion"),
                     c(NA, "2025-26", "2026-27"), c("Net borrowing", 130, 115))
  ))
  tab <- read_efo_table(path, efo_catalogue_lookup("6.5"))
  expect_equal(tab$sheet, "6.7")
  expect_equal(tab$data$value, c(130, 115))
  expect_null(read_efo_table(path, efo_catalogue_lookup("6.13")))
})

test_that("a sheet that only points at the report gives the pointer", {
  tab <- read_table("6.11",
    "6.11 Public sector net debt: year-on-year changes",
    "See Table 6.3 of our October 2026 Economic and fiscal outlook")
  expect_null(tab$data)
  expect_match(tab$pointer, "See Table 6.3")
})

test_that("rows that cannot be told apart raise a warning", {
  d <- obr_long(c("2025-26", "2025-26"), "fiscal_year", "A", c(1, 2), "gbp_bn", "level")
  expect_warning(warn_repeated_rows(d, "Table X"), "more than one row")
  expect_silent(warn_repeated_rows(d[1, ], "Table X"))
})

test_that("one period type is picked, quarterly first", {
  d <- rbind(obr_long("2025Q1", "quarter", "A", 1, "pct", "pct"),
             obr_long("2025", "calendar_year", "A", 2, "pct", "pct"))
  expect_equal(pick_periods(d, NULL, "x")$value, 1)
  expect_equal(pick_periods(d, "calendar_year", "x")$value, 2)
  expect_equal(nrow(pick_periods(d, "all", "x")), 2L)
  expect_error(pick_periods(d, "fiscal_year", "x"), "calendar_year")
})
