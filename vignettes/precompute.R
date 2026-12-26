# The guides and the README need files from the OBR's website, which R CMD check
# must not depend on. So they are run here, by hand, and the .Rmd files hold
# the results. After changing a .orig file, or for a new EFO, run from the
# package root:
#
#   Rscript vignettes/precompute.R
#
# Then read the results: text about the numbers may need changing too.

pkgload::load_all(".", quiet = TRUE, helpers = FALSE)
one <- function(x) formatC(x, format = "f", digits = 1)
at  <- function(x, period) x$value[x$period == period]

quietly <- function(x) suppressWarnings(suppressMessages(x))
values <- quietly({
  totals <- policy_measures_summary(get_policy_measures())
  aut24 <- totals$event == "Autumn Budget 2024" & totals$fiscal_year == "2029-30"
  path <- get_forecasts("PSNB")
  path <- path$value[path$period == "2024-25"]
  rev <- get_forecast_revisions()
  rev <- rev[rev$fiscal_year == "2024-25" & rev$forecast_date != "March 2020", ]
  part <- function(p) sum(rev$value[rev$component == p])
  list(tax24 = totals$value_mn[aut24 & totals$type == "tax"],
       spend24 = totals$value_mn[aut24 & totals$type == "spending"],
       first = path[1], last = path[length(path)],
       pol = part("Policy"), und = part("Underlying"))
})

old <- setwd("vignettes")
for (f in list.files(pattern = "[.]Rmd[.]orig$")) {
  env <- list2env(c(values, one = one, bn = function(x) one(x / 1000)),
                  parent = globalenv())
  knitr::knit(f, sub("[.]orig$", "", f), quiet = TRUE, envir = env)
}
setwd(old)
knitr::knit("README.Rmd", "README.md", quiet = TRUE,
            envir = list2env(c(values, at = at), parent = globalenv()))
