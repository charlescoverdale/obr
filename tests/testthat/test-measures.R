# The Policy Measures Database, on three Budgets in the October 2026 edition.

test_that("measures add up to the OBR's own summary, tax and spending alike", {
  with_obr({
    x <- get_policy_measures()
    expect_named(x, c("type", "event", "measure", "head", "fiscal_year", "value_mn"))
    total <- function(...) sum(pick(x, ..., column = "value_mn"))
    # From the "Borrowing Summary" sheet, which is not in the extract
    expect_equal(total(event = "Autumn Budget 2024", type = "tax", fiscal_year = "2029-30"), 41538.204246586371)
    expect_equal(total(event = "Autumn Budget 2024", type = "spending", fiscal_year = "2029-30"), -71596.325147874682)
    expect_equal(total(event = "Budget 2010 #2", fiscal_year = "2010-11"), 8075)
  })
})

test_that("measures are filtered, and nothing found is an empty table", {
  with_obr({
    all_ <- get_policy_measures()
    x <- get_policy_measures("tax", search = "ALCOHOL", since = "2025-26")
    expect_gt(nrow(x), 0L)
    expect_true(all(grepl("alcohol", paste(x$measure, x$head), ignore.case = TRUE)))
    expect_true(all(x$type == "tax" & x$fiscal_year >= "2025-26"))
    none <- get_policy_measures(since = "2090-91")
    expect_equal(nrow(none), 0L)
    expect_equal(lapply(none, class), lapply(all_, class))
    # One tax has one spelling
    expect_equal(anyDuplicated(tolower(unique(all_$head))), 0L)
  })
})

test_that("a changed file and bad arguments stop with a clear message", {
  wrong <- stats::setNames(list(workbook("databank.xlsx")), at$measures)
  with_obr(site = wrong, expect_error(get_policy_measures(), "no sheet called"))
  for (bad in list("bananas", NULL, NA, 1)) expect_error(get_policy_measures(bad), "`type` must be")
  for (bad in list("(", "", c("a", "b"), NA_character_, 1)) {
    expect_error(get_policy_measures(search = bad), "`search` must be")
  }
  for (bad in list("20-21", "2020-22", 2020, c("2020-21", "2021-22"), NA_character_)) {
    expect_error(get_policy_measures(since = bad), "`since` must be one fiscal year")
  }
})
