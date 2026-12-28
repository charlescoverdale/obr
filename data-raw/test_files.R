# Makes the small workbooks in tests/testthat/files from the OBR's own files:
# the same cells, but fewer rows, columns and sheets. Run from the package root
# with a folder of the OBR's files (the names are those that the package saves
# them under):
#   Rscript data-raw/test_files.R <folder>
# Needs writexl. The tests only need the results.

from <- commandArgs(TRUE)[1]
to   <- "tests/testthat/files"

# All the cells of a sheet, or those that `keep` picks from the matrix.
extract <- function(file, sheet, keep = identity) {
  x <- readxl::read_excel(file.path(from, file), sheet, col_names = FALSE, col_types = "text",
                          range = readxl::cell_limits(c(1, 1), c(NA, NA)), .name_repair = "minimal")
  as.data.frame(keep(unname(as.matrix(x))))
}
save <- function(sheets, name) writexl::write_xlsx(sheets, file.path(to, name), col_names = FALSE)
efo  <- function(edition, kind) {
  sprintf("efo_%s__%s-economic-and-fiscal-outlook-detailed-forecast-tables-%s.xlsx", kind, edition, kind)
}

bank <- "public_finances_databank__public-finances-databank-november-2026.xlsx"
save(list(
  "Aggregates (£bn)" = extract(bank, "Aggregates (£bn)", function(x) {
    x[, c(1:4, which(x[4, ] %in% c("Public sector net borrowing", "Public sector net debt", "Output gap (per cent of GDP)") |
                       grepl("^(Nominal GDP \\(|GDP Deflator)", x[4, ])))]
  }),
  "Receipts (£bn)" = extract(bank, "Receipts (£bn)")
), "databank.xlsx")

save(list("£PSNB" = extract("historical_forecasts__historical-official-forecasts-database-october-2026.xlsx", "£PSNB")),
     "forecasts.xlsx")

pmd <- "policy_measures_database__Policy_measures_database_October_2026.xlsx"
few <- function(x) {
  rows <- x[, 2] %in% c("Budget 1970", "Budget 2010 #2", "Autumn Budget 2024")
  rows[1:3] <- TRUE
  x[rows, c(1:4, which(x[3, ] %in% c("2010-11", "2024-25", "2025-26", "2029-30")))]
}
save(list("Tax Measures" = extract(pmd, "Tax Measures", few), "Spending Measures" = extract(pmd, "Spending Measures", few)),
     "measures.xlsx")

ag <- function(edition, tables) {
  save(stats::setNames(lapply(tables, function(t) extract(efo(edition, "aggregates"), t)), tables),
       paste0("fiscal_", sub("-", "_", edition), ".xlsx"))
}
ag("october-2026", c("6.1", "6.4", "6.5", "6.11"))
ag("november-2025", "6.5")

# Quarters from 2021 to 2024 and the last calendar and fiscal years
some <- function(x) {
  p <- x[, which.max(colSums(matrix(grepl("^20[0-9]{2}(Q[1-4]|-[0-9]{2})?$", x), nrow(x)), na.rm = TRUE))]
  x[!grepl("^20[0-9]{2}(Q[1-4]|-[0-9]{2})?$", p) | grepl("^202[1-4]", p), ]
}
save(list("1.7" = extract(efo("october-2026", "economy"), "1.7", some),
          "1.18" = extract(efo("october-2026", "economy"), "1.18")), "economy_october_2026.xlsx")
save(list("1.20" = extract(efo("october-2024", "economy"), "1.20", some),
          "1.21" = extract(efo("october-2024", "economy"), "1.21", some)), "economy_october_2024.xlsx")
