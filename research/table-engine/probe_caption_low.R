# Does a chf_kable() table that starts low on a page keep its numbered caption, and which rule
# keeps it (chef#34)?
#
# Under `.chf-kable tr { break-inside: avoid; }` (#7) a first row that does not fit below the
# caption and header moves whole to the next page. The part left behind holds the caption and
# header with no body row; pagedown's hideEmptyTables() (hooks.js) hides it, and the PDF prints no
# "Table 1.1:" (found in #13's code-check round 4). Here the tests' book (bookdown, a 10 pt body on
# a letter page with 30 mm margins, chef from the source tree through pkgload) prints the PSCIS test
# table through chf_kable() after 0 to 14 paragraphs of prose. Candidates:
#
#   none  chef's stylesheet alone (chef's paged.js handler, inst/chf_kable/chf_kable.js, blanked)
#   A1    none + `.chf-kable tbody > tr:first-child { break-before: avoid; }`
#   A2    A1 + `.chf-kable thead { break-after: avoid; }`
#   E     none + `.chf-kable { break-inside: avoid; }`
#   B     chef as shipped: the stylesheet and the handler, which moves the table whole
#   C     none, with pagedown's hooks.js patched to move an empty part's table (unguarded)
#   D     none + `.chf-kable tbody > tr:first-child { break-inside: auto; }` (row 1 breaks in place)
#   F     none, with pagedown's hooks.js replaced by the file `hooks=` names (a fork's fix)
#   FB    F with chef's handler too, which must then do nothing
#
# Cases (the table, and what is around it):
#   row1                row 1's comment cut to about 1,050 characters, start and end markers
#                       around it: too tall to fit low on a page, short enough that chef does not
#                       mark it too tall. The case #34 reported.
#   short               the table as it is (control)
#   heading             row1, with a level-2 heading right before the table
#   long120             row1, in all 120 rows of the table
#   row1_tall, row5_tall   that row's comment twice the longest (marked by chef: #13)
#   footnote, two_piece    row1, with a footnote; with a caption of two pieces
#   row1_tall_unmarked  row1_tall with the text block set so tall that chef marks nothing, as an
#                       estimate that misses would: the row then fits no page
#
# For each print: "Table 1.1:" (how many times, which page), the pages of the long row's id, start
# and end, the heading's page, ids missing and printed twice, rows split (the tests'
# rows_split()), whether the closing sentence after the table printed (`again`: "After the
# table:" in the pages' text, white space collapsed), pages holding nothing but the running head
# and number, the page count and the print time.
#
# The committed results' rows_split is from the rule before #89, which counted pages holding words
# that only the row before them has. Today's counts the page boundaries whose text does not balance,
# plus 1 if the table's first page does not: it reads above 0 for the footnote case, whose note
# prints between the table and the closing sentence, and NA where no id or no closing sentence
# prints. The committed results' again matched any "again" (chef#103), the prose's "against"
# included, so with prose ahead of the table (before > 0) it reads TRUE whether or not the
# closing sentence printed.
#
# Run only while nothing else on the machine prints through Chrome.
#
# Usage, from the repo root:
#   Rscript research/table-engine/probe_caption_low.R [candidates...] [before=0,4,8] [cases=row1,short]
#     [keep=<dir>] [out=<file>] [hooks=<path to a hooks.js>]
# With keep=, each PDF is copied there as <candidate>_<before>_<case>.pdf, for reading by eye.
# Writes research/table-engine/results_caption_low.csv unless out= names a file.

args <- commandArgs(trailingOnly = TRUE)
arg <- function(key) sub(paste0("^", key, "="), "", grep(paste0("^", key, "="), args, value = TRUE))
dir_repo <- normalizePath(".", mustWork = TRUE)
dir_eng <- file.path(dir_repo, "research", "table-engine")
stopifnot(file.exists(file.path(dir_repo, "DESCRIPTION")),
          file.exists(file.path(dir_repo, "inst", "chf_kable", "chf_kable.js")))
# The default output is the committed full run, so only a run with no selection writes it.
full <- !any(grepl("^(before|cases)=", args)) && length(setdiff(args, grep("=", args, value = TRUE))) == 0
if (!length(arg("out")) && !full) stop("a run of a subset needs out=<file>: it would overwrite the full run's results")
f_out <- if (length(arg("out"))) arg("out") else file.path(dir_eng, "results_caption_low.csv")
k_arg <- arg("keep")
if (length(k_arg) && !dir.exists(k_arg)) stop("keep= names no directory: ", k_arg)
f_fork <- arg("hooks")
source(file.path(dir_repo, "tests", "testthat", "helper-render.R"))

cands <- setdiff(args, grep("=", args, value = TRUE))
if (length(cands) == 0) cands <- c("none", "A1", "A2", "E", "B", "C", "D")
befores <- if (length(arg("before"))) as.integer(strsplit(arg("before"), ",")[[1]]) else c(0L, 3L, 5L, 7L, 10L, 13L)
case_set <- if (length(arg("cases"))) strsplit(arg("cases"), ",")[[1]] else c("row1", "short")

f_tab <- file.path(dir_repo, "research", "table-engine", "table.csv")
pscis <- utils::read.csv(f_tab, na.strings = "", check.names = FALSE, encoding = "UTF-8")
names(pscis) <- gsub("_", " ", tolower(names(pscis)))
long <- pscis[["assessment comment"]][which.max(nchar(pscis[["assessment comment"]]))]

para <- paste(
  "The crossings below were assessed in the field against the provincial protocol, and each was",
  "scored for the barrier it presents to fish passage and the habitat value upstream of it. This",
  "paragraph stands in for the prose a report carries ahead of a table, so that the table starts",
  "partway down a page rather than at its top, as tables in reports usually do."
)

css_extra <- list(
  none = character(), B = character(), C = character(), F = character(), FB = character(),
  A1 = ".chf-kable tbody > tr:first-child { break-before: avoid; }",
  A2 = c(".chf-kable tbody > tr:first-child { break-before: avoid; }",
         ".chf-kable thead { break-after: avoid; }"),
  E = ".chf-kable { break-inside: avoid; }",
  D = ".chf-kable tbody > tr:first-child { break-inside: auto; }"
)

cases <- list(
  row1 = list(at = 1L, n = 1025L),
  short = list(at = NA_integer_),
  heading = list(at = 1L, n = 1025L, heading = TRUE),
  long120 = list(at = 1L, n = 1025L, rows = 120L),
  row1_tall = list(at = 1L, reps = 2L),
  row5_tall = list(at = 5L, reps = 2L),
  footnote = list(at = 1L, n = 1025L, foot = TRUE),
  two_piece = list(at = 1L, n = 1025L, cap2 = TRUE),
  row1_tall_unmarked = list(at = 1L, reps = 2L, height = 1e5)
)
stopifnot(all(case_set %in% names(cases)), all(cands %in% names(css_extra)),
          !any(cands %in% c("F", "FB")) || (length(f_fork) == 1 && file.exists(f_fork)))

# hooks.js with an empty part's table moved to the next page instead of hidden, for any table, as
# first drafted for chef (no guards beyond a table at the very top of its page): the measurement
# that the fix belongs in pagedown's hook. The upstream fix carries the shipped handler's guards.
patch_hooks <- function(f) {
  js <- readLines(f, warn = FALSE)
  call <- grep("this.hideEmptyTables(pageElement, node);", js, fixed = TRUE)
  def <- grep("hideEmptyTables(pageElement, breakTokenNode) {", js, fixed = TRUE)
  stopifnot(length(call) == 1, length(def) == 1)
  js[call] <- paste(js[call], "this.moveEmptyTables(pageElement, breakToken);")
  method <- c(
    "    moveEmptyTables(pageElement, breakToken) {",
    "        let node = breakToken.node;",
    "        let el = node.nodeType === 1 ? node : node.parentElement;",
    "        let table = null;",
    "        for (let t = el && el.closest('table'); t; t = t.parentElement && t.parentElement.closest('table')) table = t;",
    "        if (!table || !table.dataset.ref) return;",
    "        let frag = pageElement.querySelector(\"[data-ref='\" + table.dataset.ref + \"']\");",
    "        if (!frag || frag.style.visibility !== 'hidden') return;",
    "        let area = pageElement.querySelector('.pagedjs_page_content');",
    "        if (!area || frag.getBoundingClientRect().top - area.getBoundingClientRect().top < 1) return;",
    "        let spacer = frag.nextSibling;",
    "        if (spacer && spacer.style && spacer.style.visibility === 'hidden') spacer.remove();",
    "        frag.remove();",
    "        breakToken.node = table;",
    "        breakToken.offset = 0;",
    "    }",
    ""
  )
  js <- append(js, method, after = def - 1)
  writeLines(js, f)
}

print_one <- function(cand, before, case) {
  cs <- cases[[case]]
  d <- tempfile("chef-caption-low-")
  dir.create(d)
  tab <- pscis[seq_len(if (is.null(cs$rows)) 20L else cs$rows), ]
  at <- cs$at
  if (!is.na(at)) {
    body <- if (is.null(cs$reps)) substr(long, 1, cs$n) else paste(rep(long, cs$reps), collapse = " ")
    tab[["assessment comment"]][at] <- paste("tallstart", body, "tallend")
  }
  cap <- if (isTRUE(cs$cap2)) "c('PSCIS stream crossing', 'assessments.')" else "'PSCIS stream crossing assessments.'"
  foot <- if (isTRUE(cs$foot)) ", footnote_text = 'From the assessment form.'" else ""
  saveRDS(tab, file.path(d, "tab.rds"))
  writeLines(c(
    "---", "title: probe", "site: bookdown::bookdown_site", "---", "",
    "```{r setup, include = FALSE}",
    sprintf("pkgload::load_all('%s', quiet = TRUE)", dir_repo),
    if (!is.null(cs$height)) sprintf("options(chef.height_paged = %g)", cs$height),
    "```", "",
    "# Results", "",
    "Table \\@ref(tab:pscis) lists the crossings.", "",
    rep(c(para, ""), before),
    if (isTRUE(cs$heading)) c("## Headingmarker crossings", ""),
    "```{r pscis, echo = FALSE}",
    sprintf("chf_kable(readRDS('tab.rds'), caption_text = %s%s)", cap, foot),
    "```", "",
    "After the table: Table \\@ref(tab:pscis) again."
  ), file.path(d, "index.Rmd"))
  writeLines(c('book_filename: "probe"', "new_session: no"), file.path(d, "_bookdown.yml"))
  writeLines(c(
    "@page { size: 8.5in 11in; margin: 30mm; }",
    "body { font-family: Helvetica, Arial, sans-serif; font-size: 10pt; }",
    "caption { break-inside: avoid; break-after: avoid; }",
    css_extra[[cand]]
  ), file.path(d, "page.css"))
  # Unbundled, so chef's script and pagedown's hooks.js can be blanked or patched after the render.
  fmt <- pagedown::html_paged(css = c("default-fonts", "default-page", "default", "page.css"),
                              self_contained = FALSE)
  html <- suppressWarnings(withr::with_dir(d, bookdown::render_book(
    "index.Rmd", output_format = fmt, quiet = TRUE, envir = new.env(), output_dir = "_out"
  )))
  # An unbundled book lands beside index.Rmd, its scripts under <book>_files.
  libs <- list.files(dirname(html), recursive = TRUE, full.names = TRUE)
  f_chef <- grep("chef-kable[^/]*/chf_kable\\.js$", libs, value = TRUE)
  stopifnot(length(f_chef) == 1)
  if (!cand %in% c("B", "FB")) writeLines("// blanked by probe_caption_low.R", f_chef)
  if (cand %in% c("F", "FB")) {
    f_hooks <- grep("/hooks\\.js$", libs, value = TRUE)
    stopifnot(length(f_hooks) == 1, file.copy(f_fork, f_hooks, overwrite = TRUE))
  }
  if (cand == "C") {
    f_hooks <- grep("/hooks\\.js$", libs, value = TRUE)
    stopifnot(length(f_hooks) == 1)
    patch_hooks(f_hooks)
  }
  pdf <- file.path(d, "probe.pdf")
  t0 <- Sys.time()
  res <- tryCatch({
    withr::with_options(list(pagedown.remote.maxattempts = 60L), withr::with_envvar(
      c(TMPDIR = tempdir()),
      suppressWarnings(pagedown::chrome_print(html, output = pdf, timeout = 90))
    ))
    "ok"
  }, error = function(e) "error")
  print_s <- round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 1)
  if (length(k_arg) && file.exists(pdf)) {
    kept <- file.copy(pdf, file.path(k_arg, sprintf("%s_%d_%s.pdf", cand, before, case)), overwrite = TRUE)
    if (!kept) warning("could not keep the PDF of ", cand, " ", before, " ", case)
  }
  got <- if (res == "ok") {
    pages_text <- pdftools::pdf_text(pdf)
    words <- pdftools::pdf_data(pdf)
    page_of <- function(w) {
      p <- which(vapply(words, function(x) w %in% x$text, TRUE))
      if (length(p)) p[1] else NA_integer_
    }
    ids <- as.character(tab[["stream crossing id"]])
    id_count <- table(factor(unlist(lapply(words, `[[`, "text")), levels = ids))
    cap <- gregexpr("Table 1\\.1:", pages_text)
    n_cap <- vapply(cap, function(m) sum(m > 0), 1L)
    # A page that holds only the running head and page number: three words or fewer.
    blank <- sum(vapply(words[-1], nrow, 1L) <= 3)
    data.frame(
      caption_n = sum(n_cap), caption_page = if (any(n_cap > 0)) which(n_cap > 0)[1] else NA_integer_,
      id_page = page_of(ids[if (is.na(at)) 1L else at]),
      start_page = if (is.na(at)) NA_integer_ else page_of("tallstart"),
      end_page = if (is.na(at)) NA_integer_ else page_of("tallend"),
      heading_page = if (isTRUE(cs$heading)) page_of("Headingmarker") else NA_integer_,
      ids_missing = sum(id_count == 0), ids_twice = sum(id_count > 1),
      rows_split = tryCatch(rows_split(pdf, tab), error = function(e) NA_integer_),
      again = grepl("After the table:", gsub("\\s+", " ", paste(pages_text, collapse = " ")), fixed = TRUE),
      blank_pages = blank, pages = length(pages_text)
    )
  } else {
    data.frame(caption_n = NA, caption_page = NA, id_page = NA, start_page = NA, end_page = NA,
               heading_page = NA, ids_missing = NA, ids_twice = NA, rows_split = NA, again = NA,
               blank_pages = NA, pages = NA)
  }
  cbind(data.frame(candidate = cand, before = before, case = case, status = res, print_s = print_s),
        got, run_utc = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"))
}

runs <- expand.grid(cand = cands, before = befores, case = case_set, stringsAsFactors = FALSE)
# The short-row control needs one position only.
runs <- runs[runs$case != "short" | runs$before == befores[ceiling(length(befores) / 2)], ]
if (nrow(runs) == 0) stop("the arguments select no runs")
out <- list()
for (j in seq_len(nrow(runs))) {
  r <- print_one(runs$cand[j], runs$before[j], runs$case[j])
  out[[j]] <- r
  print(r[, setdiff(names(r), "run_utc")], row.names = FALSE)
}
out <- do.call(rbind, out)
utils::write.csv(out, f_out, row.names = FALSE, na = "NA")
cat("wrote", f_out, "\n")
