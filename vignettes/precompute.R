# The guide and the README need files from the OBR's website, which R CMD check
# must not depend on. So they are run here, by hand, and efo-forecasts.Rmd and
# README.md hold the results. After changing efo-forecasts.Rmd.orig or
# README.Rmd, or for a new EFO, run from the package root:
#
#   Rscript vignettes/precompute.R
#
# It stops if a statement in the text is no longer true. Read the results as
# well, and look at the charts in man/figures.

pkgload::load_all(".", quiet = TRUE, helpers = FALSE)

old <- setwd("vignettes")
knitr::knit("efo-forecasts.Rmd.orig", "efo-forecasts.Rmd", quiet = TRUE, envir = new.env())
setwd(old)
knitr::knit("README.Rmd", "README.md", quiet = TRUE, envir = new.env())
