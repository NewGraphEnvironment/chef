# Which type scale should chf_kable() tables take in the paged PDF (chef#46)?
#
# chef's paged defaults are the ones it took over from the reports: table text at 9 px (6.75 pt)
# under a 10 pt body, and a caption kableExtra 1.4.0 resets to the browser's 16 px (12 pt) with
# an inline `font-size: initial !important`, larger than the report's 11 and 12 pt headings. This
# probe prints the same book under candidate scales so they can be compared side by side.
#
# The book: bookdown with pagedown::html_paged, chef from the source tree through pkgload, a letter
# page with 30 mm margins, a 10 pt Helvetica body with pagedown's 1.3 line height, and headings at
# 12 pt (level 1) and 11 pt (level 2), as the reports' stylesheet sets them. It holds the bundled
# test table (inst/testdata/pscis_assessments.csv, 120 rows) twice: all 13 columns, and 9 (the
# first 8 and the comment), each under a level-2 heading with a paragraph of body text before it.
#
# Scales (each sets table text, caption size and weight, and the line height of table and caption):
#   today  9 px table text, kableExtra's 16 px caption, normal weight, line height 1.3 (inherited);
#          chf_kable() as it is, the control
#   A      10 px (7.5 pt), caption 9 pt bold, line height 1.2
#   B      11 px (8.25 pt), caption 9 pt bold, line height 1.25
#   C      12 px (9 pt), caption 10 pt normal, line height 1.3
# For A-C the probe removes kableExtra's inline caption size from chf_kable()'s HTML and adds the
# scale's rules to the book's stylesheet; chef's package code is unchanged. chef's fit estimate
# (wrap and split marks) still assumes a 1.3 line height and a 16 px caption, so under A and B it
# reads a little high: it may split a row the scale would keep whole, never the reverse.
#
# Recorded per scale and table (results_type_scale.csv): the point size in the PDF of the body
# paragraph, the caption and the table's text (the median word-box height), the pages the table takes, the rows chef marks to split
# and whether it marks the table to wrap, and the right edge of the table's words against the text
# block's (526.96 pt on letter with 30 mm margins), so a table printed past the margin shows.
# Word boxes come from `pdftotext -bbox` (poppler), whose box height is the point size: 9.997,
# 12.000 and 6.750 for words set at 10 pt, 16 px and 9 px in Chrome's PDF. pdftools::pdf_data()
# rounds the same heights to whole numbers, too coarse to tell the scales apart.
# Pictures (out/type_scale/): each scale's page side by side, for the first page of each table and
# a page from the middle of the first, from pdftoppm at 100 dpi, joined with magick.
#
# The web book (results_type_scale_web.csv): the caption's computed size in bookdown::gitbook,
# with kableExtra's inline size and without it, so it shows what the theme sets for a caption.
#
# Run only while nothing else on the machine prints through Chrome.
#
# Usage, from the repo root:
#   Rscript research/table-engine/probe_type_scale.R [scales...] [out=<file>]
#   Rscript research/table-engine/probe_type_scale.R web
# With no scale, all four, and the CSV and pictures are written; a subset needs out= and draws no
# pictures.

args <- commandArgs(trailingOnly = TRUE)
arg <- function(key) sub(paste0("^", key, "="), "", grep(paste0("^", key, "="), args, value = TRUE))
dir_repo <- normalizePath(".", mustWork = TRUE)
dir_eng <- file.path(dir_repo, "research", "table-engine")
stopifnot(file.exists(file.path(dir_repo, "DESCRIPTION")), dir.exists(dir_eng))
pkgload::load_all(dir_repo, quiet = TRUE)

scales <- list(
  today = list(font = 9, cap_pt = NA, weight = "normal", lh = NA),
  A = list(font = 10, cap_pt = 9, weight = "bold", lh = 1.2),
  B = list(font = 11, cap_pt = 9, weight = "bold", lh = 1.25),
  C = list(font = 12, cap_pt = 10, weight = "normal", lh = 1.3)
)
words <- setdiff(args, grep("=", args, value = TRUE))
web_run <- identical(words, "web")
sel <- if (web_run) character() else if (length(words)) words else names(scales)
stopifnot(all(sel %in% names(scales)))
full <- !web_run && length(words) == 0
if (!web_run && !full && !length(arg("out"))) stop("a run of a subset needs out=<file>")
# The control, today, is chf_kable() as it was before #46 shipped its type. From then on
# chf_kable() sets chef's caption and line height itself, so today would print chef's scale under
# kableExtra's labels. The committed results come from a2ddc45; to print the scales again, run this
# from a worktree there (`git worktree add --detach <dir> a2ddc45`). The web run reads only the web
# book, which #46 left as it was.
if (!web_run && exists("chf_kable_type", envir = asNamespace("chef"), inherits = FALSE)) {
  stop("this tree's chf_kable() already sets chef's type, so the control would not be today's; ",
       "run from a worktree at a2ddc45 (see the comment above)", call. = FALSE)
}
f_out <- if (length(arg("out"))) arg("out") else
  file.path(dir_eng, if (web_run) "results_type_scale_web.csv" else "results_type_scale.csv")

pscis <- utils::read.csv(file.path(dir_repo, "inst", "testdata", "pscis_assessments.csv"),
                         na.strings = "", check.names = FALSE, encoding = "UTF-8")
names(pscis) <- gsub("_", " ", tolower(names(pscis)))
tabs <- list(full = pscis, nine = pscis[, c(1:8, 13)])
captions <- c(full = "Stream crossings assessed in 2019, all columns.",
              nine = "Stream crossings assessed in 2019, nine columns.")
right_edge_pt <- 8.5 * 72 - 30 / 25.4 * 72
override <- '<caption style="font-size: initial !important;">'

# The rules a scale adds to the book's stylesheet.
scale_css <- function(s) {
  if (is.na(s$cap_pt)) return(character())
  c(sprintf(".chf-kable th, .chf-kable td { line-height: %g; }", s$lh),
    sprintf(".chf-kable > caption { font-size: %gpt; font-weight: %s; line-height: %g; }",
            s$cap_pt, s$weight, s$lh))
}

# The chunk that prints table `k`, with kableExtra's inline caption size removed where `strip`.
table_chunk <- function(k, strip) c(
  sprintf("```{r %s, echo = FALSE, warning = FALSE}", k),
  sprintf("x <- chf_kable(readRDS('%s.rds'), caption_text = '%s')", k, captions[[k]]),
  if (strip) sprintf("x[] <- gsub('%s', '<caption>', x, fixed = TRUE)", override),
  "x", "```", ""
)

body_par <- paste(
  "The crossings below were assessed in the field in 2019. Each row is one crossing, with its",
  "stream, its road, the culvert's size and slope, and the score and barrier result that",
  "follow from them. This paragraph is body text, set at the report's own size, so the",
  "table's type and its caption can be read against it."
)

# Knit the book under scale `s` into directory `d` and print it; return the PDF and the HTML.
render_scale <- function(name, d) {
  s <- scales[[name]]
  strip <- !is.na(s$cap_pt)
  for (k in names(tabs)) saveRDS(tabs[[k]], file.path(d, paste0(k, ".rds")))
  writeLines(c(
    "---", "title: probe", "site: bookdown::bookdown_site", "---", "",
    "```{r setup, include = FALSE}",
    sprintf("pkgload::load_all('%s', quiet = TRUE)", dir_repo),
    sprintf("options(chef.font_paged = %g)", s$font),
    "```", "",
    "# Results", "",
    "## All thirteen columns", "",
    sprintf("%s Table \\@ref(tab:full) lists them.", body_par), "",
    table_chunk("full", strip),
    "## Nine columns", "",
    sprintf("%s Table \\@ref(tab:nine) lists them.", body_par), "",
    table_chunk("nine", strip),
    "After the tables."
  ), file.path(d, "index.Rmd"))
  writeLines(c('book_filename: "probe"', "new_session: no"), file.path(d, "_bookdown.yml"))
  writeLines(c(
    "@page { size: 8.5in 11in; margin: 30mm; }",
    "body { font-family: Helvetica, Arial, sans-serif; font-size: 10pt; }",
    "h1 { font-size: 12pt; } h2 { font-size: 11pt; }",
    "caption { break-inside: avoid; break-after: avoid; }",
    scale_css(s)
  ), file.path(d, "page.css"))
  fmt <- pagedown::html_paged(css = c("default-fonts", "default-page", "default", "page.css"))
  html <- withr::with_dir(d, bookdown::render_book(
    "index.Rmd", output_format = fmt, quiet = TRUE, envir = new.env(), output_dir = "_out"
  ))
  pdf <- file.path(d, paste0(name, ".pdf"))
  t0 <- Sys.time()
  withCallingHandlers(
    pagedown::chrome_print(html, output = pdf, timeout = 180),
    warning = function(w) {
      if (grepl("$ is not defined", conditionMessage(w), fixed = TRUE)) invokeRestart("muffleWarning")
    }
  )
  list(pdf = pdf, html = html, secs = as.numeric(difftime(Sys.time(), t0, units = "secs")))
}

# Index of the first run of `phrase` (a vector of words) in `w`, or NA.
find_run <- function(w, phrase) {
  n <- length(phrase)
  if (length(w) < n) return(NA_integer_)
  hit <- which(vapply(seq_len(length(w) - n + 1), function(i) all(w[i:(i + n - 1)] == phrase), NA))
  if (length(hit)) hit[1] else NA_integer_
}

# Each page's words as `pdftotext -bbox` reads them: text, x, y, width and height in pt.
bbox_pages <- function(pdf) {
  f <- tempfile(fileext = ".html")
  stopifnot(system2("pdftotext", c("-bbox", shQuote(pdf), shQuote(f))) == 0)
  doc <- xml2::read_html(f)
  lapply(xml2::xml_find_all(doc, "//page"), function(pg) {
    w <- xml2::xml_find_all(pg, ".//word")
    num <- function(a) as.numeric(xml2::xml_attr(w, a))
    data.frame(text = xml2::xml_text(w), x = num("xmin"), y = num("ymin"),
               width = num("xmax") - num("xmin"), height = num("ymax") - num("ymin"))
  })
}

measure_scale <- function(name, r) {
  s <- scales[[name]]
  pd <- bbox_pages(r$pdf)
  html <- paste(readLines(r$html, warn = FALSE), collapse = "\n")
  # Each table's own HTML, from its <table to the next </table>, for chef's marks.
  marks <- lapply(names(tabs), function(k) {
    at <- regexpr(captions[[k]], html, fixed = TRUE)
    start <- max(gregexpr("<table", substr(html, 1, at), fixed = TRUE)[[1]])
    tbl <- substr(html, start, start - 1 + regexpr("</table>", substr(html, start, nchar(html)), fixed = TRUE))
    c(wrap = grepl("chf-kable-wrap", tbl, fixed = TRUE),
      split = lengths(regmatches(tbl, gregexpr("chf-kable-split", tbl, fixed = TRUE))))
  })
  names(marks) <- names(tabs)
  cap_page <- function(k) {
    ph <- strsplit(captions[[k]], " ")[[1]]
    for (p in seq_along(pd)) {
      i <- find_run(pd[[p]]$text, ph)
      if (!is.na(i)) return(list(page = p, i = i))
    }
    stop(name, ": caption of ", k, " not found in the PDF")
  }
  after_page <- function(phrase, from) {
    for (p in from:length(pd)) if (!is.na(find_run(pd[[p]]$text, phrase))) return(p)
    NA_integer_
  }
  c_full <- cap_page("full")
  c_nine <- cap_page("nine")
  # A table runs from its caption's page to the page of the text that follows it (the next
  # heading, or the closing line), which holds its last row or starts right after it.
  p_next <- after_page(c("Nine", "columns"), c_full$page)
  p_after <- after_page(c("After", "the", "tables."), c_nine$page)
  span <- list(full = c(c_full$page, p_next), nine = c(c_nine$page, p_after))
  rows <- lapply(names(tabs), function(k) {
    cp <- if (k == "full") c_full else c_nine
    w <- pd[[cp$page]]
    n_cap <- length(strsplit(captions[[k]], " ")[[1]])
    cap_h <- stats::median(w$height[cp$i:(cp$i + n_cap - 1)])
    # The body paragraph just above the table: its opening words, on this page or the one before.
    b <- find_run(w$text, c("The", "crossings", "below"))
    bw <- w
    if (is.na(b) && cp$page > 1) { bw <- pd[[cp$page - 1]]; b <- find_run(bw$text, c("The", "crossings", "below")) }
    body_h <- if (is.na(b)) NA_real_ else stats::median(bw$height[b:(b + 10)])
    # The table's text: every word on a page wholly inside the table (the median, so a page number
    # does not move it), else the words below the caption on its page.
    inside <- if (diff(span[[k]]) >= 2) seq(span[[k]][1] + 1, span[[k]][2] - 1) else integer()
    tw <- if (length(inside)) pd[[inside[ceiling(length(inside) / 2)]]] else w[w$y > w$y[cp$i], ]
    tab_h <- stats::median(tw$height)
    pages_tab <- (span[[k]][1]):(span[[k]][2])
    right <- max(vapply(pages_tab, function(p) {
      x <- pd[[p]]
      if (p == span[[k]][1]) x <- x[x$y >= w$y[cp$i], ]
      if (nrow(x)) max(x$x + x$width) else NA_real_
    }, 0), na.rm = TRUE)
    data.frame(
      scale = name, table = k, font_px = s$font, caption = if (is.na(s$cap_pt)) "16px (kableExtra)" else
        sprintf("%gpt %s", s$cap_pt, s$weight), line_height = if (is.na(s$lh)) "1.3 (inherited)" else s$lh,
      body_pt = round(body_h, 2), caption_pt = round(cap_h, 2), table_pt = round(tab_h, 2),
      first_page = span[[k]][1], pages = span[[k]][2] - span[[k]][1] + 1,
      wrap = as.logical(marks[[k]][["wrap"]]), rows_split = unname(marks[[k]][["split"]]),
      right_pt = round(right, 1), past_margin = right > right_edge_pt + 0.5,
      pdf_pages = length(pd), print_s = round(r$secs, 1), stringsAsFactors = FALSE
    )
  })
  do.call(rbind, rows)
}

versions <- function() {
  v <- vapply(c("pagedown", "bookdown", "kableExtra", "knitr", "rmarkdown"),
              function(p) as.character(utils::packageVersion(p)), "")
  paste(names(v), v, collapse = " ")
}
utc <- function() format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")

if (web_run) {
  # Caption size in the web book, as Chrome computes it, with and without kableExtra's inline size.
  out <- do.call(rbind, lapply(c(TRUE, FALSE), function(strip) {
    d <- tempfile("chef-type-web-")
    dir.create(d)
    saveRDS(tabs$nine[1:5, ], file.path(d, "nine.rds"))
    writeLines(c("---", "title: probe", "site: bookdown::bookdown_site", "---", "", "# Results", "",
                 "Body text before Table \\@ref(tab:nine).", "", table_chunk("nine", strip)),
               file.path(d, "index.Rmd"))
    writeLines(c('book_filename: "probe"', "new_session: no"), file.path(d, "_bookdown.yml"))
    html <- withr::with_dir(d, bookdown::render_book(
      "index.Rmd", output_format = bookdown::gitbook(), quiet = TRUE, envir = new.env(), output_dir = "_out"
    ))
    b <- chromote::ChromoteSession$new()
    on.exit(b$close())
    p <- b$Page$loadEventFired(wait_ = FALSE)
    b$Page$navigate(paste0("file://", html), wait_ = FALSE)
    b$wait_for(p)
    js <- paste(
      "(() => { const c = document.querySelector('table.chf-kable > caption');",
      "const p = document.querySelector('.page-inner p'); const td = document.querySelector('table.chf-kable td');",
      "const cs = e => getComputedStyle(e);",
      "return JSON.stringify({caption: cs(c).fontSize, caption_weight: cs(c).fontWeight,",
      "body: cs(p).fontSize, td: cs(td).fontSize}); })()"
    )
    v <- jsonlite::fromJSON(b$Runtime$evaluate(js, returnByValue = TRUE)$result$value)
    data.frame(inline_size = if (strip) "removed" else "kableExtra's", caption = v$caption,
               caption_weight = v$caption_weight, body = v$body, td = v$td)
  }))
} else {
  dir_pic <- file.path(dir_eng, "out", "type_scale")
  res <- list()
  pdfs <- character()
  for (name in sel) {
    d <- tempfile("chef-type-scale-")
    dir.create(d)
    r <- render_scale(name, d)
    res[[name]] <- measure_scale(name, r)
    pdfs[[name]] <- r$pdf
    message(name, ": ", paste(utils::capture.output(print(res[[name]][, c("table", "body_pt", "caption_pt",
                                                                          "table_pt", "pages", "rows_split")])), collapse = "\n"))
  }
  out <- do.call(rbind, res)
  if (full) {
    dir.create(dir_pic, showWarnings = FALSE, recursive = TRUE)
    # One picture per page kind, the scales side by side in the order above.
    pick <- list(
      full_first = function(x) x$first_page[x$table == "full"],
      full_middle = function(x) x$first_page[x$table == "full"] + 2,
      nine_first = function(x) x$first_page[x$table == "nine"]
    )
    for (kind in names(pick)) {
      pngs <- vapply(sel, function(name) {
        p <- pick[[kind]](res[[name]])
        f <- tempfile(fileext = "")
        system2("pdftoppm", c("-r", "100", "-f", p, "-l", p, "-png", "-singlefile", shQuote(pdfs[[name]]), shQuote(f)))
        img <- magick::image_read(paste0(f, ".png"))
        img <- magick::image_border(img, "grey70", "1x1")
        magick::image_append(c(img, magick::image_blank(magick::image_info(img)$width, 40, "white") |>
          magick::image_annotate(sprintf("%s (page %d)", name, p), size = 22, gravity = "center")), stack = TRUE) |>
          magick::image_write(paste0(f, "_l.png"))
        paste0(f, "_l.png")
      }, "")
      magick::image_append(magick::image_read(pngs)) |>
        magick::image_write(file.path(dir_pic, paste0(kind, ".png")))
    }
  }
}
out$run_utc <- utc()
poppler <- sub(".*version ", "", system2("pdftotext", "-v", stdout = TRUE, stderr = TRUE)[1])
out$versions <- paste(versions(), "pdftotext", poppler)
utils::write.csv(out, f_out, row.names = FALSE)
message("wrote ", f_out)
