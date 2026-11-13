# Bundle the engine comparison's test table as the package's test data (#7).
#
# research/table-engine/table.csv is built by research/table-engine/make_table.R from the
# BC Data Catalogue (WHSE_FISH.PSCIS_ASSESSMENT_SVW, Open Government Licence - British
# Columbia, retrieved 2026-11-12). research/ does not ship with the package, so the tests
# and examples read this copy. It is the same table #1 measured, so chf_kable()'s render
# test reproduces that run.
#
# Usage, from the repo root:
#   Rscript data-raw/testdata_pscis.R

src <- "research/table-engine/table.csv"
dst <- "inst/testdata/pscis_assessments.csv"
stopifnot(file.exists(src))
dir.create(dirname(dst), recursive = TRUE, showWarnings = FALSE)
stopifnot(file.copy(src, dst, overwrite = TRUE))
stopifnot(identical(unname(tools::md5sum(src)), unname(tools::md5sum(dst))))
tab <- utils::read.csv(dst, na.strings = "", check.names = FALSE, encoding = "UTF-8")
stopifnot(nrow(tab) == 120, ncol(tab) == 13, !anyDuplicated(tab$STREAM_CROSSING_ID))
