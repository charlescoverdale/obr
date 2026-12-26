test_that("the three rules and their sources are those of the Autumn 2025 Charter", {
  r <- obr_fiscal_rules()
  expect_equal(r$rule, c("stability", "investment", "welfare_cap"))
  expect_named(r, c("rule", "metric", "target_description", "target_year_rule",
                    "direction_of_pass", "source_charter", "source_act"))
  expect_true(all(nzchar(as.matrix(r))))
  expect_match(r$source_charter, "Autumn 2025", all = TRUE)
  expect_match(r$source_act, "National Audit Act 2011", all = TRUE)
  expect_match(r$target_year_rule[1:2], "^2029-30, until that is the third year", all = TRUE)
})
