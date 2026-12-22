# Mechanical checks on the rendered outputs (chef#1). Reads out/*.pdf and
# out/web/*.html written by run_engines.R and writes their rows into checks.csv.
#
# Per PDF:
#   ids_missing     table rows whose crossing id is not in the PDF (truncation, fpr#96)
#   ids_wrapped     the ids wrap across lines, so ids_missing, table_pages, header_pages
#                   and split_rows cannot be read and are NA
#   table_pages     pages with at least one crossing id in the first column
#   header_pages    of those, pages with the column header above the first id
#   split_rows      pages that carry part of the row before them (any text cell; the
#                   table's last row and rows taller than a page included)
#   overflow_words  words drawn past the left or right margin
#   caption_num     the caption is numbered ("Table 1.1:", numbered within the section)
#   xref_ok         both prose cross-references resolve to a number, with no ?? or raw label
#   in_lot          the caption is listed in the List of Tables
# Per web page: caption_num and xref_ok, read from the visible text.
#
# The Quarto runs (chef#3, run_quarto.R: out/typst/*.pdf and out/web/q_*.html) go
# through the same checks into checks_quarto.csv, with two more columns, because Typst
# can print a table whose text is all in the PDF yet unreadable, which ids_missing
# cannot see:
#   ids_stacked     crossing ids in the id column that share a line with another id on
#                   the same page: an unbreakable table running past the page bottom
#                   draws every remaining row at the foot of the page, one on another
#   words_overlap   words whose boxes overlap another word on the same line: text run
#                   out of its cell into the next one
#   overflow_table_words  overflow_words counted over the table's span only (its first
#                   page with an id to the page after its last, so a split row's continuation
#                   counts), not a book's cover, contents and chapter pages (chef#4)
#   words_below     words printed below the bottom margin, page numbers aside: with rows
#                   kept whole, Typst runs a row taller than a page off the foot of the page
#                   and never prints the rest (chef#4), which ids_missing cannot see because
#                   the row keeps its id. The bottom margin is 30 mm, 2.5 cm for the book,
#                   whose format sets its own page (orange-book 0.7.1, book()). It also counts
#                   a kept-whole row that only spills into the margin and is printed in full
#                   (probe_tall_rows.R tells the two apart, row by row)
# Two checks also read differently for them (chef#4), because the #1 form can pass or
# fail for a reason other than the table:
#   header_pages    header tokens from the columns the stem prints (9 for _c9 and the
#                   book), not all 13: 9 columns carry 17 of the 26 tokens, one above the 60%
#                   bar, so two hyphenated header words read as no header
#   in_lot          "list of tables" matched case-insensitively on the normalised text,
#                   since a book format may set the title in capitals
# caption_num is unchanged: Typst's List of Tables prints its entry with no colon
# ("Table 1 PSCIS ..."), so the colon form matches the caption alone (measured on
# out/typst/q_gt_c9_brk_keep.pdf, 1.8.25).
# checks.csv holds run_engines.R's runs only, computed as before.
#
# A run writes the rows of the files it read and keeps the rest (chef#78), since a row
# whose input is not on this machine (the web pages are gitignored) cannot be checked
# again. Rows are matched on `file`: a re-read row is replaced where it stands, a file
# with no row is added at the end, and a re-read value that changed is written and
# listed, to be read before the result file is committed. No run removes a row: delete
# it by hand, and while its input is still there the next run adds it back. A result
# file is not written where its columns differ from the run's or a `file` repeats, or
# where the run read nothing for it.
#
# Usage, from the repo root:
#   Rscript research/table-engine/check_outputs.R

dir_eng <- normalizePath("research/table-engine", mustWork = TRUE)
tab <- utils::read.csv(file.path(dir_eng, "table.csv"), na.strings = "", check.names = FALSE, encoding = "UTF-8")
ids <- as.character(tab$STREAM_CROSSING_ID)

margin_pt <- 30 / 25.4 * 72   # 30 mm
tol_pt <- 2
tokens_of <- function(nm) unique(unlist(strsplit(gsub("_", " ", tolower(nm)), " ")))
header_tokens <- tokens_of(names(tab))
header_min <- ceiling(0.6 * length(header_tokens))   # a comment fragment will not carry 60% of them
# The columns a Quarto stem prints: _c<n> keeps the first n - 1 and the comment
# (table-engine.qmd, book/results.qmd); the book runs at 9 (run_book.R).
cols_printed <- function(stem) {
  n <- if (grepl("_c[0-9]+", stem)) as.integer(sub(".*_c([0-9]+).*", "\\1", stem)) else
    if (startsWith(stem, "q_book")) 9L else ncol(tab)
  names(tab)[unique(c(seq_len(n - 1), ncol(tab)))]
}

# Quarto's HTML puts a no-break space between "Table" and its number, which \s misses
norm <- function(x) gsub("[\\s\u00a0]+", " ", x, perl = TRUE)
cols_text <- c("STREAM_NAME", "ROAD_NAME", "CROSSING_TYPE_DESC", "BARRIER_RESULT_DESCRIPTION",
               "HABITAT_VALUE_DESC", "ASSESSMENT_COMMENT")
tokens <- function(x) {
  t <- unlist(strsplit(tolower(x[!is.na(x)]), "[^a-z0-9]+"))
  unique(t[nchar(t) >= 3])   # a 2-letter fragment of a broken word must not match
}
xref_ok <- function(txt) {
  t <- norm(txt)
  grepl("Table [0-9]+(\\.[0-9]+)? lists", t) && grepl("Table [0-9]+(\\.[0-9]+)? again", t) &&
    !grepl("??", t, fixed = TRUE) && !grepl("@ref", t, fixed = TRUE) && !grepl("(#tab:", t, fixed = TRUE) &&
    !grepl("?@tbl", t, fixed = TRUE)   # Quarto prints an unresolved reference as ?@tbl-label
}
caption_num <- function(txt) grepl("Table [0-9]+(\\.[0-9]+)?: PSCIS stream crossing", norm(txt))


check_pdf <- function(f, infer_wrapped = TRUE, quarto = FALSE) {
  stem <- sub("\\.pdf$", "", basename(f))
  if (quarto) {
    header_tokens <- tokens_of(cols_printed(stem))
    header_min <- ceiling(0.6 * length(header_tokens))
  }
  # _cut300 can be followed by other suffixes (_f9, _c9, _rowavoid, _fixed)
  truncate <- if (grepl("_cut[0-9]+", stem)) as.integer(sub(".*_cut([0-9]+).*", "\\1", stem)) else 0L
  cells <- tab[, cols_text]
  if (truncate > 0) cells$ASSESSMENT_COMMENT <- substr(cells$ASSESSMENT_COMMENT, 1, truncate)
  row_tokens <- lapply(seq_len(nrow(cells)), function(i) tokens(unlist(cells[i, ])))
  words <- pdftools::pdf_data(f)
  # flextable prints integers with a thousands separator ("197,380")
  words <- lapply(words, function(w) {
    w$text <- gsub("(?<=[0-9]),(?=[0-9]{3})", "", w$text, perl = TRUE)
    w
  })
  txt <- pdftools::pdf_text(f)
  size <- pdftools::pdf_pagesize(f)
  # crossing ids in the first column only: comments can quote other crossing ids
  id_x <- vapply(words, function(w) if (any(w$text %in% ids)) min(w$x[w$text %in% ids]) else NA_real_, 0)
  # 80 pt of slack: after a split row the id column can print shifted right (151 pt
  # against a leftmost 93 pt, measured); comments, which can quote other ids, sit
  # far to the right, and no column in between holds a six-digit number.
  left_col <- if (all(is.na(id_x))) margin_pt + 80 else min(id_x, na.rm = TRUE) + 80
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
  # A row is split when part of it prints on the next page. Cells are centred vertically,
  # so the first row's own text starts above its id; the test is therefore on content:
  # words that belong only to the previous row (not to the page's first row, not to the
  # header) appear on the page above its first id. Any text cell counts, not only the
  # comment, since a row whose comment fits can still wrap its stream or road name. On a
  # page with no id (after the last row, or inside a row taller than a page) the region
  # ends at the prose that follows the table. Tokens are lowercased and split on anything
  # not a letter or digit, so a name wrapped at its hyphen ("Lake-" / "Dunn") still
  # matches. A word broken mid-letter by a fixed layout does not, so for those runs the
  # count is a lower bound.
  split_rows <- 0L
  q_from <- min(table_pages) + 1
  q_to <- min(max(table_pages) + 1, length(words))
  prev_page <- min(table_pages)
  for (q in if (q_from <= q_to) q_from:q_to else integer()) {   # seq() would count down
    w0 <- words[[prev_page]]
    h0 <- w0$text %in% ids & w0$x <= left_col
    prev_row <- match(w0$text[h0][which.max(w0$y[h0])], ids)
    w <- words[[q]]
    y1 <- first_id_y(w)
    first_row <- NA_integer_
    if (is.na(y1)) {
      after <- w$y[w$text == "After"]
      y1 <- if (length(after)) min(after) else Inf
    } else {
      h <- w$text %in% ids & w$x <= left_col
      first_row <- match(w$text[h][which.min(w$y[h])], ids)
    }
    only_prev <- setdiff(row_tokens[[prev_row]], c(if (!is.na(first_row)) row_tokens[[first_row]], header_tokens))
    above <- tokens(w$text[w$y > margin_pt & w$y < y1])
    if (any(only_prev %in% above)) split_rows <- split_rows + 1L
    if (q %in% table_pages) prev_page <- q
  }
  overflow_p <- vapply(seq_along(words), function(p) {
    w <- words[[p]]
    if (!nrow(w)) return(0L)
    sum(w$x < margin_pt - tol_pt | w$x + w$width > size$width[p] - margin_pt + tol_pt)
  }, 0L)
  overflow <- sum(overflow_p)
  # Ids wrapped across lines ("197," then "380"): digit pieces in the id column that are
  # not ids. Joining the pieces back was tried and made false ids out of nearby numbers,
  # which hid a lost row, so a run with many pieces is marked wrapped instead, and the
  # id-based columns are left NA for it. Measured on #1's pagedown PDFs: readable runs
  # carry 2 to 24 pieces (the section number and the "120" in the prose on every PDF,
  # numbers from split rows' shifted cells, and road-column digits in fixed layouts);
  # wrapped runs carry 232 to 295. The threshold does not carry to Typst: where a pipe
  # table squeezes 12 columns into about 80 pt their numbers count as pieces (67 and
  # 124) while every id prints whole. So the Quarto runs pass infer_wrapped = FALSE,
  # and a wrapped id there counts as a missing row instead, which fails loudly.
  id_pieces <- sum(vapply(words, function(w) {
    sum(w$x <= left_col & grepl("^[0-9]{1,5},?$", w$text) & !w$text %in% ids & w$y > margin_pt)
  }, 0L))
  ids_wrapped <- infer_wrapped && id_pieces > 50
  lot_page <- grep("List of Tables", txt, fixed = TRUE)
  na_if_wrapped <- function(v) if (ids_wrapped) NA_integer_ else v
  if (quarto) {
    lot_page <- grep("list of tables", tolower(norm(txt)), fixed = TRUE)
    in_lot <- length(lot_page) > 0 && any(grepl("PSCIS stream crossing", norm(txt[lot_page]), fixed = TRUE))
    return(data.frame(
      file = basename(f), pages = length(txt),
      ids_missing = sum(!ids %in% unlist(lapply(words, `[[`, "text"))), ids_wrapped = FALSE,
      table_pages = length(table_pages), header_pages = length(header_pages),
      split_rows = split_rows, overflow_words = overflow,
      caption_num = caption_num(paste(txt, collapse = " ")),
      xref_ok = xref_ok(paste(txt, collapse = " ")), in_lot = in_lot,
      # A PDF whose table was dropped has no table page, and so no span.
      overflow_table_words = if (length(table_pages)) sum(overflow_p[seq(min(table_pages), min(max(table_pages) + 1, length(words)))]) else 0L,
      words_below = sum(vapply(seq_along(words), function(p) {
        w <- words[[p]]
        bottom <- if (startsWith(stem, "q_book")) 25 / 25.4 * 72 else margin_pt
        sum(w$y + w$height > size$height[p] - bottom + tol_pt & w$text != as.character(p))
      }, 0L))
    ))
  }
  data.frame(
    file = basename(f), pages = length(txt),
    ids_missing = na_if_wrapped(sum(!ids %in% unlist(lapply(words, `[[`, "text")))),
    ids_wrapped = ids_wrapped,
    table_pages = na_if_wrapped(length(table_pages)), header_pages = na_if_wrapped(length(header_pages)),
    split_rows = na_if_wrapped(split_rows), overflow_words = overflow,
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
    file = file.path("web", basename(f)), pages = NA_integer_, ids_missing = NA_integer_, ids_wrapped = NA,
    table_pages = NA_integer_, header_pages = NA_integer_, split_rows = NA_integer_,
    overflow_words = NA_integer_, caption_num = caption_num(txt), xref_ok = xref_ok(txt), in_lot = NA
  )
}

# Measured on the first unbreakable Typst run: the rows past the page bottom print at
# one y (722 pt on a 792 pt page), so ids share a line exactly; distinct rows are
# separated by a line of text or more.
check_overprint <- function(f) {
  words <- pdftools::pdf_data(f)
  id_x <- unlist(lapply(words, function(w) w$x[w$text %in% ids]))
  left_col <- if (length(id_x)) min(id_x) + 80 else margin_pt + 80
  stacked <- sum(vapply(words, function(w) {
    y <- w$y[w$text %in% ids & w$x <= left_col]
    sum(y %in% y[duplicated(y)])
  }, 0L))
  overlap <- sum(vapply(words, function(w) {
    if (nrow(w) < 2) return(0L)
    w <- w[order(w$y, w$x), ]
    hit <- logical(nrow(w))
    for (yy in unique(w$y)) {
      i <- which(abs(w$y - yy) < 1)
      if (length(i) < 2) next
      for (a in i) for (b in i) {
        # 1 pt of tolerance: kerning and a following space can touch the next word
        if (a < b && w$x[a] < w$x[b] + w$width[b] - 1 && w$x[b] < w$x[a] + w$width[a] - 1) {
          hit[a] <- TRUE
          hit[b] <- TRUE
        }
      }
    }
    sum(hit)
  }, 0L))
  data.frame(ids_stacked = stacked, words_overlap = overlap)
}

# Read and written as text, so a kept row comes through byte for byte; `file`, the first
# column, is the only one quoted.
write_checks <- function(new, f) {
  if (is.null(new)) {
    cat(basename(f), ": nothing read, left as it is\n", sep = "")
    return(invisible())
  }
  new[] <- lapply(new, as.character)
  old <- if (file.exists(f)) utils::read.csv(f, colClasses = "character", check.names = FALSE) else new[0, ]
  if (!identical(names(old), names(new))) stop(basename(f), ": its columns differ from this run's; not written")
  if (anyDuplicated(old$file) || anyDuplicated(new$file)) stop(basename(f), ": a `file` repeats; not written")
  k <- match(new$file, old$file)
  seen <- !is.na(k)
  was <- as.matrix(old[k[seen], ])
  now <- as.matrix(new[seen, ])
  changed <- which(is.na(was) != is.na(now) | (!is.na(was) & !is.na(now) & was != now), arr.ind = TRUE)
  old[k[seen], ] <- new[seen, ]
  out <- rbind(old, new[!seen, ])
  utils::write.csv(out, f, row.names = FALSE, na = "NA", quote = 1)
  cat(sprintf("%s: %d rows re-read, %d added, %d kept unread; %d values changed\n", basename(f),
              sum(seen), sum(!seen), nrow(old) - sum(seen), nrow(changed)))
  if (nrow(changed)) {
    print(data.frame(file = now[changed[, 1], "file"], column = colnames(now)[changed[, 2]],
                     old = was[changed], new = now[changed]), row.names = FALSE)
  }
}

pdfs <- sort(list.files(file.path(dir_eng, "out"), "\\.pdf$", full.names = TRUE))
webs <- sort(list.files(file.path(dir_eng, "out", "web"), "\\.html$", full.names = TRUE))
webs <- webs[!grepl("_paged\\.html$", webs) & !startsWith(basename(webs), "q_")]
res <- do.call(rbind, c(lapply(pdfs, check_pdf), lapply(webs, check_web)))

# radix: the order new rows are added to checks_quarto.csv does not depend on the locale.
# The lists above keep the locale order checks.csv was first written in.
pdfs_q <- sort(list.files(file.path(dir_eng, "out", "typst"), "\\.pdf$", full.names = TRUE), method = "radix")
webs_q <- sort(list.files(file.path(dir_eng, "out", "web"), "^q_.*\\.html$", full.names = TRUE), method = "radix")
res_q <- do.call(rbind, c(
  lapply(pdfs_q, function(f) {
    r <- cbind(check_pdf(f, infer_wrapped = FALSE, quarto = TRUE), check_overprint(f))
    r$file <- file.path("typst", r$file)
    r
  }),
  lapply(webs_q, function(f) cbind(check_web(f), overflow_table_words = NA_integer_, words_below = NA_integer_,
                                   ids_stacked = NA_integer_,
                                   words_overlap = NA_integer_))
))

# Written last, so what each write kept and changed ends the output.
if (!is.null(res)) print(res, row.names = FALSE)
if (!is.null(res_q)) print(res_q, row.names = FALSE)
write_checks(res, file.path(dir_eng, "checks.csv"))
write_checks(res_q, file.path(dir_eng, "checks_quarto.csv"))
