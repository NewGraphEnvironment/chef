# The paged-PDF figures of the Get started article (vignettes/chef.Rmd) and the README.
#
# Prints the bundled 120 PSCIS crossings through chf_kable() in a paged book, with the
# render recipe the package's print tests use (tests/testthat/helper-render.R: a letter page,
# 30 mm margins, a 10 pt body, pagedown::chrome_print()), checks the PDF, and writes the
# first pages of the table as PNGs:
#
#   vignettes/figures/paged-<n>.png      the article's figure, one file per page
#   man/figures/README-paged.png         the README's figure, the table's first page
#   vignettes/figures/paged-provenance.dcf  the commit, date and versions they were built at
#
# Nothing is written unless every row id prints in the PDF and no row splits across pages.
# Run from the package root on a clean tree, so the commit it records is the code it ran:
#
#   Rscript data-raw/vignette_paged.R
#
# Needs Chrome, pagedown, bookdown, pdftools and xml2. Re-run it whenever chf_kable()'s print
# output changes (its stylesheet, script or type scale), and commit the PNGs it writes.

pages_out <- 2L    # table pages in the article's figure
dpi <- 110         # a letter page 935 px wide: legible at a ~700 px column

main <- function() {
  stopifnot(file.exists("DESCRIPTION"), file.exists("tests/testthat/helper-render.R"))
  dirty <- system2("git", c("status", "--porcelain", "--untracked-files=no"), stdout = TRUE)
  if (length(dirty)) {
    stop("Commit or stash tracked changes first, so the recorded commit is the code that ran:\n",
         paste(dirty, collapse = "\n"))
  }
  sha <- system2("git", c("rev-parse", "HEAD"), stdout = TRUE)

  pkgload::load_all(".", quiet = TRUE)
  source("tests/testthat/helper-render.R", local = TRUE)

  tab <- read_pscis()
  pdf <- render_chf_kable(tab, "paged", env = environment())

  # Every row prints, and none splits: the two properties the figure shows.
  # Whole words of the PDF, not a substring search: an id inside a date or a comment would pass.
  ids <- as.character(tab[["stream crossing id"]])
  missing <- ids_missing(pdf, tab)
  if (length(missing)) {
    stop(length(missing), " row id(s) missing from the PDF: ", paste(missing, collapse = ", "))
  }
  n_split <- rows_split(pdf, tab)
  if (n_split != 0L) stop(n_split, " page(s) carry part of a split row")

  # The table's first pages: those holding an id, from the first.
  words <- pdftools::pdf_data(pdf)
  with_ids <- which(vapply(words, function(w) any(w$text %in% ids), TRUE))
  pages <- seq(min(with_ids), length.out = pages_out)
  stopifnot(max(pages) <= length(words))

  dir.create("vignettes/figures", recursive = TRUE, showWarnings = FALSE)
  out <- file.path("vignettes/figures", sprintf("paged-%d.png", seq_along(pages)))
  pdftools::pdf_convert(pdf, format = "png", pages = pages, filenames = out, dpi = dpi,
                        verbose = FALSE)
  stopifnot(file.copy(out[[1]], "man/figures/README-paged.png", overwrite = TRUE))

  write.dcf(data.frame(
    commit = sha,
    built = format(Sys.time(), "%Y-%m-%d", tz = "UTC"),
    chef = as.character(utils::packageVersion("chef")),
    pagedown = as.character(utils::packageVersion("pagedown")),
    rows = nrow(tab),
    pdf_pages = length(words),
    table_pages = paste(range(with_ids), collapse = "-")
  ), "vignettes/figures/paged-provenance.dcf")

  message("Wrote ", paste(c(out, "man/figures/README-paged.png"), collapse = ", "),
          " from ", substr(sha, 1, 7), ": ", nrow(tab), " rows on PDF pages ",
          min(with_ids), "-", max(with_ids), " of ", length(words), ".")
}

main()
