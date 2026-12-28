# The Public Finances Databank, on an extract of the November 2026 edition.

test_that("the databank gives the published figures, and adds up", {
  with_obr({
    x <- get_public_finances()
    v <- function(s) stats::setNames(pick(x, series = s), pick(x, series = s, column = "period"))
    borrowing <- v("Public sector net borrowing")
    y <- names(borrowing)
    # ONS: a surplus of GBP 0.5bn in 1948-49 and a deficit of 310.8 in 2020-21
    expect_equal(borrowing[["1948-49"]], -0.496)
    expect_equal(borrowing[["2020-21"]], 310.834)
    expect_equal(borrowing, v("Total managed expenditure")[y] - v("Public sector current receipts")[y], tolerance = 1e-6)
    expect_equal(range(x$period), c("1946-47", "2031-32"))
    expect_equal(unique(x$period[x$is_forecast]), paste0(2026:2031, "-", 27:32))
    expect_equal(unique(x$unit[grepl("Output gap", x$series)]), "pct")
    expect_equal(unique(x$unit[grepl("Deflator", x$series)]), "index")

    expect_equal(get_psnb()$value, unname(borrowing))
    expect_equal(get_expenditure()$value, unname(v("Total managed expenditure")))
    debt <- get_psnd()
    expect_equal(debt$value, unname(v("Public sector net debt")))
    expect_equal(unique(debt$series), "PSND")
    expect_equal(debt$period[1], "1974-75")

    # The taxes and other receipts add up to the total
    r <- get_receipts()
    totals <- c("Public sector current receipts", "National accounts taxes")
    parts <- tapply(r$value[!r$series %in% totals], r$period[!r$series %in% totals], sum)
    total <- r[r$series == totals[1], ]
    expect_equal(as.vector(parts[total$period]), total$value, tolerance = 1e-3)
    expect_named(r, names(x))
  })
})

test_that("a renamed sheet or series is an error, not another one", {
  wrong <- stats::setNames(list(workbook("forecasts.xlsx")), at$bank)
  with_obr(site = wrong, expect_error(get_psnb(), "no sheet called"))
  with_obr(expect_error(databank_series("Net debt", "PSND", FALSE), "no series called"))
})

test_that("the source stays with a subset and goes when tables are stacked", {
  with_obr({
    x <- get_psnb()
    part <- x[x$period > "2020-21", c("period", "value")]
    expect_s3_class(part, "obr_tbl")
    expect_equal(attr(part, "source"), attr(x, "source"))
    expect_output(print(part), "OBR Public Finances Databank, November 2026")
    expect_type(x[["value"]], "double")
    both <- rbind(x, get_psnd())
    expect_identical(class(both), "data.frame")
    expect_null(attr(both, "source"))
    expect_equal(nrow(both), nrow(x) + nrow(get_psnd()))
    expect_error(get_psnb("yes"), "`refresh` must be")
  })
})
