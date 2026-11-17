# Does one row too wide for the page hang chrome_print(), when the header fits (chef#10)?
#
# paged.js lays a long table out page by page, so each page's piece of the table is only as
# wide as its own rows and the repeated header. In #1 the table that hung had a header wider
# than the text block (656 px against 589 px), so every page was too wide; every table that
# printed fitted its header and each of its rows, though some were wider than 589 px as a
# whole. This probe takes a table that printed (9 columns at 12 px) and puts one long word in
# one row's comment, so that row with the header is too wide and the header alone is not.
#
# Each case renders table-engine.Rmd's kableExtra table in its own R process (callr) with
# #1's limits: 120 s for chrome_print(), 300 s for the process. With rows kept whole, the
# comments are also cut to 300 characters: the full 1,495-character comment in this narrow
# column makes a row too tall to keep whole, which hangs the print on its own (chef#13).
#
# Usage, from the repo root:
#   Rscript research/table-engine/probe_wide_row.R
# Writes research/table-engine/results_wide_row.csv and PDFs in out/wide_row/.

dir_eng <- normalizePath("research/table-engine", mustWork = TRUE)
dir_out <- file.path(dir_eng, "out", "wide_row")
dir.create(dir_out, recursive = TRUE, showWarnings = FALSE)
pkgload::load_all(normalizePath("."), quiet = TRUE)

# One unbreakable word: no space, no hyphen before a letter.
long_word <- function(n) paste0("Culvert_", strrep("x", n - 8))

render_print <- function(dir_eng, pdf, word, row_avoid, truncate) {
  work <- tempfile("chef-wide-row-")
  dir.create(work)
  file.copy(file.path(dir_eng, c("table-engine.Rmd", "table-engine.css")), work)
  tab <- utils::read.csv(file.path(dir_eng, "table.csv"), na.strings = "", check.names = FALSE,
                         encoding = "UTF-8")
  if (nzchar(word)) tab$ASSESSMENT_COMMENT[40] <- paste("Row forty:", word, "end.")
  utils::write.csv(tab, file.path(work, "table.csv"), row.names = FALSE, na = "")
  html <- rmarkdown::render(
    file.path(work, "table-engine.Rmd"),
    output_format = pagedown::html_paged(css = c("default-fonts", "default-page", "default",
                                                 "table-engine.css")),
    params = list(engine = "kableExtra", truncate = truncate, font_px = 12, ncol = 9,
                  row_avoid = row_avoid, fixed_layout = FALSE, wrap_anywhere = FALSE),
    quiet = TRUE, envir = new.env()
  )
  t1 <- Sys.time()
  pagedown::chrome_print(html, output = pdf, timeout = 120)
  list(print_s = as.numeric(difftime(Sys.time(), t1, units = "secs")),
       pages = pdftools::pdf_info(pdf)$pages)
}

# chef's estimate of the header alone, the header with the widest row (row 40 once it holds
# the long word), and the whole table.
widths <- function(word, truncate) {
  tab <- utils::read.csv(file.path(dir_eng, "table.csv"), na.strings = "", check.names = FALSE,
                         encoding = "UTF-8")
  if (truncate > 0) tab$ASSESSMENT_COMMENT <- substr(tab$ASSESSMENT_COMMENT, 1, truncate)
  if (nzchar(word)) tab$ASSESSMENT_COMMENT[40] <- paste("Row forty:", word, "end.")
  tab <- tab[, unique(c(1:8, ncol(tab)))]
  names(tab) <- gsub("_", " ", tolower(names(tab)))
  w <- chf_kable_width(knitr::kable(tab, format = "html"), 12)
  c(header = chf_kable_width(knitr::kable(tab[0, ], format = "html"), 12)[["table"]],
    page = w[["page"]], whole = w[["table"]])
}

margin_pt <- 30 / 25.4 * 72
past_margin <- function(pdf) {
  d <- pdftools::pdf_data(pdf)
  sz <- pdftools::pdf_pagesize(pdf)
  sum(vapply(seq_along(d), function(i) {
    sum(d[[i]]$x + d[[i]]$width > sz$width[i] - margin_pt + 1 | d[[i]]$x < margin_pt - 1)
  }, numeric(1)))
}

cases <- rbind(
  expand.grid(chars = c(0L, 30L, 40L), row_avoid = FALSE, truncate = 0L),
  expand.grid(chars = c(0L, 30L, 40L), row_avoid = TRUE, truncate = c(0L, 300L))
)
out <- vector("list", nrow(cases))
for (i in seq_len(nrow(cases))) {
  cs <- cases[i, ]
  word <- if (cs$chars > 0) long_word(cs$chars) else ""
  pdf <- file.path(dir_out, sprintf("wide_row_w%d%s%s.pdf", cs$chars,
                                    if (cs$truncate > 0) paste0("_cut", cs$truncate) else "",
                                    if (cs$row_avoid) "_rowavoid" else ""))
  unlink(pdf)
  r <- tryCatch(
    c(status = "ok", callr::r(render_print, list(dir_eng, pdf, word, cs$row_avoid, cs$truncate), timeout = 300)),
    error = function(e) {
      msg <- conditionMessage(e)
      if (!is.null(e$parent)) msg <- conditionMessage(e$parent)
      list(status = if (grepl("timeout|timed out", msg, ignore.case = TRUE)) "timeout" else "error",
           message = msg)
    }
  )
  w <- widths(word, cs$truncate)
  out[[i]] <- data.frame(
    word_chars = cs$chars, row_avoid = cs$row_avoid, truncate = cs$truncate,
    header_px = round(w[["header"]], 1), header_widest_row_px = round(w[["page"]], 1),
    whole_px = round(w[["whole"]], 1), status = r$status,
    print_s = if (is.null(r$print_s)) NA_real_ else round(r$print_s, 1),
    pages = if (is.null(r$pages)) NA_integer_ else r$pages,
    words_past_margin = if (r$status == "ok") past_margin(pdf) else NA_integer_,
    message = if (is.null(r$message)) "" else gsub("[\r\n]+", " ", substr(r$message, 1, 200)),
    run_utc = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  )
  print(out[[i]][, 1:10], row.names = FALSE)
}
out <- do.call(rbind, out)
utils::write.csv(out, file.path(dir_eng, "results_wide_row.csv"), row.names = FALSE)
