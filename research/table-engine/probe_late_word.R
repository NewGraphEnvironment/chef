# Does a row that measures a few lines short of a page alone still hang the paged PDF when a later
# row's long unbroken word narrows its column on the page they share (chef#66, raised by the plan
# review of chef#55 as S1)?
#
# The tests' book (tests/testthat/helper-render.R, render_chf_kable()), the 9-column test table's
# first 20 rows at 9 px. Row 5 is given the longest comment twice and `n` more characters of it, so
# laid out alone with the header it sits 7.9 (n = 400) or 3.9 (n = 600) lines under the height at
# which chef splits a row. With `token`, row 6's stream name is a word of S1_TOKEN x 10 letters
# (default 5, which keeps the table narrower than the page, 575 of 589 px; 6 makes chef mark it
# too wide, and the case changes). Each case is printed with chrome_print() (120 s timeout).
# Recorded: chef's estimate for row 5, the print's status, chf_kable.js's warning, ids missing, and
# the pages of row 5's start and end.
#
# Run 2026-11-22 22:04 UTC (word of 50 letters): without the word every case printed; with it both timed out.
# Measuring each row inside the whole table as well (prototyped, not shipped) printed both, with row 5
# marked, but also marked row 119 of the plain 120-row test table.
#
# Usage, from the repo root: Rscript research/table-engine/probe_late_word.R
library(testthat)
pkgload::load_all(quiet = TRUE)
source("tests/testthat/helper-render.R")
com <- read_pscis()[["assessment comment"]]
long <- com[which.max(nchar(com))]
token <- strrep("Abcdefghij", as.integer(Sys.getenv("S1_TOKEN", "5")))
res <- list()
for (n in c(400, 600)) for (tok in c(FALSE, TRUE)) {
  tab <- read_pscis()[1:20, c(1:8, 13)]
  tab[["assessment comment"]][5] <- paste(paste(rep(long, 2), collapse = " "), substr(long, 1, n), "rowfiveend")
  if (tok) tab[["stream name"]][6] <- token
  old <- knitr::opts_knit$get("is.paged.js"); knitr::opts_knit$set(is.paged.js = TRUE)
  h <- suppressWarnings(chf_kable(tab, font = 9)); knitr::opts_knit$set(is.paged.js = old)
  e <- chf_kable_height(h, 9, 589)
  need <- e$rows[5] + e$head[5] + 8
  t0 <- Sys.time()
  out <- tryCatch({
    pdf <- render_chf_kable(tab, "paged", js = TRUE, env = environment())
    txt <- output_text(pdf)
    w <- pdftools::pdf_data(pdf)
    # row 5's printed extent: from its id to the word "rowfiveend"
    id5 <- as.character(tab[["stream crossing id"]][5])
    pg <- which(vapply(w, function(x) id5 %in% x$text, TRUE))[1]
    pg_end <- which(vapply(w, function(x) "rowfiveend" %in% x$text, TRUE))[1]
    list(status = "ok", js = paste(chef_js(pdf), collapse = " | "), ids_missing = length(ids_missing(pdf, tab)),
         end = grepl("rowfiveend", txt), row5_page = pg, end_page = pg_end)
  }, error = function(e) list(status = paste("error:", substr(conditionMessage(e), 1, 80)), js = NA,
                               ids_missing = NA, end = NA, row5_page = NA, end_page = NA))
  res[[length(res) + 1]] <- data.frame(n = n, token = tok, est_need = round(need), lines_under = round((794.15 - need) / 11.7, 1),
                                       secs = round(as.numeric(difftime(Sys.time(), t0, units = "secs"))), out)
  print(utils::tail(res[[length(res)]], 1), row.names = FALSE)
}
options(width = 250); r <- do.call(rbind, res); r$js <- substr(r$js, 1, 60); print(r, row.names = FALSE)
