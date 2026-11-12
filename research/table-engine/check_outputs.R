# Mechanical checks on the rendered outputs (chef#1). Reads out/*.pdf and
# out/web/*.html written by run_engines.R and writes checks.csv.
#
# Per PDF:
#   ids_missing     table rows whose crossing id is not in the PDF (truncation, fpr#96)
#   table_pages     pages with at least one crossing id in the first column
#   header_pages    of those, pages with the column header above the first id
#   split_rows      rows whose comment ends on a later page than the row starts
#   overflow_words  words drawn past the left or right margin
#   caption_num     the caption is numbered ("Table 1.1:", numbered within the section)
#   xref_ok         both prose cross-references resolve to a number, with no ?? or raw label
#   in_lot          the caption is listed in the List of Tables
# Per web page: caption_num and xref_ok, read from the visible text.
#
# Usage, from the repo root:
#   Rscript research/table-engine/check_outputs.R

dir_eng <- normalizePath("research/table-engine", mustWork = TRUE)
tab <- utils::read.csv(file.path(dir_eng, "table.csv"), na.strings = "", check.names = FALSE, encoding = "UTF-8")
ids <- as.character(tab$STREAM_CROSSING_ID)

margin_pt <- 30 / 25.4 * 72   # 30 mm
tol_pt <- 2
header_tokens <- unique(unlist(strsplit(gsub("_", " ", tolower(names(tab))), " ")))
header_min <- ceiling(0.6 * length(header_tokens))   # a comment fragment will not carry 60% of them

norm <- function(x) gsub("\\s+", " ", x)
xref_ok <- function(txt) {
  t <- norm(txt)
  grepl("Table [0-9]+(\\.[0-9]+)? lists", t) && grepl("Table [0-9]+(\\.[0-9]+)? again", t) &&
    !grepl("??", t, fixed = TRUE) && !grepl("@ref", t, fixed = TRUE) && !grepl("(#tab:", t, fixed = TRUE)
}
caption_num <- function(txt) grepl("Table [0-9]+(\\.[0-9]+)?: PSCIS stream crossing", norm(txt))

last_words <- function(x, n = 2) {
  w <- strsplit(trimws(x), "\\s+")[[1]]
  utils::tail(w, n)
}

check_pdf <- function(f) {
  stem <- sub("\\.pdf$", "", basename(f))
  # _cut300 can be followed by other suffixes (_f9, _c9, _rowavoid, _fixed)
  truncate <- if (grepl("_cut[0-9]+", stem)) as.integer(sub(".*_cut([0-9]+).*", "\\1", stem)) else 0L
  comments <- tab$ASSESSMENT_COMMENT
  if (truncate > 0) comments <- substr(comments, 1, truncate)
  words <- pdftools::pdf_data(f)
  # flextable prints integers with a thousands separator ("197,380")
  words <- lapply(words, function(w) { w$text <- gsub("(?<=[0-9]),(?=[0-9]{3})", "", w$text, perl = TRUE); w })
  txt <- pdftools::pdf_text(f)
  size <- pdftools::pdf_pagesize(f)
  # crossing ids in the first column only: comments can quote other crossing ids
  id_x <- vapply(words, function(w) if (any(w$text %in% ids)) min(w$x[w$text %in% ids]) else NA_real_, 0)
  # 40 pt of slack: the continuation of a split row prints shifted right, and its
  # page's ids with it; comments, which can quote other ids, sit far to the right.
  left_col <- min(id_x, na.rm = TRUE) + 40
  first_id_y <- function(w) {
    hit <- w$text %in% ids & w$x <= left_col
    if (any(hit)) min(w$y[hit]) else NA_real_
  }
  table_pages <- which(vapply(words, function(w) any(w$text %in% ids & w$x <= left_col), TRUE))
  header_pages <- table_pages[vapply(table_pages, function(p) {
    w <- words[[p]]
    above <- tolower(w$text[w$y < first_id_y(w)])
    sum(header_tokens %in% above) >= header_min
  }, TRUE)]
  # A row is split when the last words of its comment sit above the first id on the next page.
  split_rows <- 0L
  for (p in table_pages[table_pages > min(table_pages)]) {
    prev <- words[[p - 1]]
    hit <- prev$text %in% ids & prev$x <= left_col
    if (!any(hit)) next
    last_id <- prev$text[hit][which.max(prev$y[hit])]
    cm <- comments[match(last_id, ids)]
    if (is.na(cm) || !nzchar(cm)) next
    lw <- last_words(cm)
    w <- words[[p]]
    above <- w$text[w$y < first_id_y(w)]
    if (all(lw %in% above)) split_rows <- split_rows + 1L
  }
  overflow <- sum(vapply(seq_along(words), function(p) {
    w <- words[[p]]
    if (!nrow(w)) return(0L)
    sum(w$x < margin_pt - tol_pt | w$x + w$width > size$width[p] - margin_pt + tol_pt)
  }, 0L))
  lot_page <- grep("List of Tables", txt, fixed = TRUE)
  data.frame(
    file = basename(f), pages = length(txt),
    ids_missing = sum(!ids %in% unlist(lapply(words, `[[`, "text"))),
    table_pages = length(table_pages), header_pages = length(header_pages),
    split_rows = split_rows, overflow_words = overflow,
    caption_num = caption_num(paste(txt, collapse = " ")),
    xref_ok = xref_ok(paste(txt, collapse = " ")),
    in_lot = length(lot_page) > 0 && any(grepl("PSCIS stream crossing", txt[lot_page], fixed = TRUE))
  )
}

check_web <- function(f) {
  doc <- xml2::read_html(f)
  xml2::xml_remove(xml2::xml_find_all(doc, "//script|//style"))
  txt <- xml2::xml_text(xml2::xml_find_first(doc, "//body"))
  data.frame(
    file = file.path("web", basename(f)), pages = NA_integer_, ids_missing = NA_integer_,
    table_pages = NA_integer_, header_pages = NA_integer_, split_rows = NA_integer_,
    overflow_words = NA_integer_, caption_num = caption_num(txt), xref_ok = xref_ok(txt), in_lot = NA
  )
}

pdfs <- sort(list.files(file.path(dir_eng, "out"), "\\.pdf$", full.names = TRUE))
webs <- sort(list.files(file.path(dir_eng, "out", "web"), "\\.html$", full.names = TRUE))
webs <- webs[!grepl("_paged\\.html$", webs)]
res <- do.call(rbind, c(lapply(pdfs, check_pdf), lapply(webs, check_web)))
utils::write.csv(res, file.path(dir_eng, "checks.csv"), row.names = FALSE, na = "NA")
print(res, row.names = FALSE)
