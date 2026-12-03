# The paged-PDF figures of the Get started article (vignettes/chef.Rmd) and the README.
#
# Prints the bundled 120 stream sample sites through chf_kable() in a paged book, with the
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

# The bundled example table, read from the source tree, with the names a report would print.
id_fiss <- "stream sample site id"
cols_text_fiss <- c("gazetted name", "dominant bed material", "channel pattern", "site comments")
read_fiss <- function() {
  tab <- utils::read.csv("inst/testdata/fiss_sample_sites.csv", na.strings = "", check.names = FALSE,
                         encoding = "UTF-8")
  names(tab) <- gsub("_", " ", tolower(names(tab)))
  stopifnot(all(c(id_fiss, cols_text_fiss) %in% names(tab)))
  tab
}

main <- function() {
  stopifnot(file.exists("DESCRIPTION"), file.exists("tests/testthat/helper-render.R"))
  # system2() only warns when git fails, and returns character(0), which would read as a clean
  # tree: check its exit status, and that the sha is one.
  git <- function(args) {
    out <- suppressWarnings(system2("git", args, stdout = TRUE, stderr = FALSE))
    if (!is.null(attr(out, "status"))) stop("git ", paste(args, collapse = " "), " failed")
    out
  }
  # Untracked files count where load_all() and the helper read them (R/, inst/, the tests),
  # and nowhere else, so a local build's pkgdown/favicon/ does not block the run.
  dirty <- c(git(c("status", "--porcelain", "--untracked-files=no")),
             git(c("status", "--porcelain", "--untracked-files=all", "--",
                   "R", "inst", "tests", "data", "DESCRIPTION", "NAMESPACE")))
  dirty <- unique(dirty)
  # A chef option set before the run (an .Rprofile, an open session) changes the figures and is
  # in no commit.
  set <- grep("^chef[.]", names(options()), value = TRUE)
  if (length(set)) stop("Unset these options first, so the figures use chef's defaults: ",
                        paste(set, collapse = ", "))
  if (length(dirty)) {
    stop("Commit or stash tracked changes first, so the recorded commit is the code that ran:\n",
         paste(dirty, collapse = "\n"))
  }
  sha <- git(c("rev-parse", "HEAD"))
  if (length(sha) != 1L || !grepl("^[0-9a-f]{40}$", sha)) stop("git rev-parse HEAD gave no commit")

  pkgload::load_all(".", quiet = TRUE)
  source("tests/testthat/helper-render.R", local = TRUE)

  tab <- read_fiss()
  pdf <- render_chf_kable(tab, "paged", env = environment(),
                          caption = "Stream inventory sample sites.",
                          intro_text = "Table \\@ref(tab:pscis) lists the sites.")

  # Every row prints, and none splits: the two properties the figure shows.
  # Whole words of the PDF, not a substring search: an id inside a date or a comment would pass.
  ids <- as.character(tab[[id_fiss]])
  missing <- ids_missing(pdf, tab, id = id_fiss)
  if (length(missing)) {
    stop(length(missing), " row id(s) missing from the PDF: ", paste(missing, collapse = ", "))
  }
  n_split <- rows_split(pdf, tab, id = id_fiss, cols_text = cols_text_fiss)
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
    cols = ncol(tab),
    pdf_pages = length(words),
    table_pages = paste(range(with_ids), collapse = "-")
  ), "vignettes/figures/paged-provenance.dcf")

  message("Wrote ", paste(c(out, "man/figures/README-paged.png"), collapse = ", "),
          " from ", substr(sha, 1, 7), ": ", nrow(tab), " rows on PDF pages ",
          min(with_ids), "-", max(with_ids), " of ", length(words), ".")
}

main()
