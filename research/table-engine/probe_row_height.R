# How tall is each row of a chf_kable() table on a page of its own (chef#13)?
#
# chf_kable() keeps each row on one page (`.chf-kable tr { break-inside: avoid; }`), and a row
# taller than the text block hangs chrome_print(): paged.js puts the row on a fresh page, finds
# it does not fit, and tries again. On that fresh page the table holds the header and that row
# alone, and Chrome lays its columns out from those two rows. So that is the layout measured
# here, for every body row: the header and the row, in a box as wide as the text block.
#
# The tables are the test table's first 20 rows as chf_kable() writes them in the paged PDF
# (is.paged.js set, so the type size and the print classes are paged ones), at 9 and 12 px, with
# all 13 columns and with 9 (the first 8 and the comment), and with row 5's comment replaced by
# the table's longest comment (1,495 characters) repeated 0 to 3 times. Each is rendered with
# pagedown::html_paged and chef's print stylesheet, on a letter page with 30 mm margins and a
# 10 pt body as the render tests do, then opened in headless Chrome with page scripts off, so
# paged.js does not paginate it. Recorded per row: its height, the header row's height, the
# table's classes (chf-kable-wrap when chef found it too wide), each column's laid-out width,
# and the cell padding and line height.
#
# Usage, from the repo root:
#   Rscript research/table-engine/probe_row_height.R
# Writes research/table-engine/results_row_height.csv.

dir_eng <- normalizePath("research/table-engine", mustWork = TRUE)
f_out <- file.path(dir_eng, "results_row_height.csv")
pkgload::load_all(normalizePath("."), quiet = TRUE)

pscis <- utils::read.csv(file.path(dir_eng, "table.csv"), na.strings = "", check.names = FALSE,
                         encoding = "UTF-8")
names(pscis) <- gsub("_", " ", tolower(names(pscis)))
long <- pscis[["assessment comment"]][which.max(nchar(pscis[["assessment comment"]]))]
text_width <- 8.5 * 96 - 2 * 30 / 25.4 * 96
text_height <- 11 * 96 - 2 * 30 / 25.4 * 96

cases <- expand.grid(font = c(9, 12), ncol = c(13L, 9L), reps = 0:3)

# The table as chf_kable() writes it in the paged PDF.
paged_kable <- function(tab, font) {
  old <- knitr::opts_knit$get("is.paged.js")
  knitr::opts_knit$set(is.paged.js = TRUE)
  on.exit(knitr::opts_knit$set(is.paged.js = old))
  suppressWarnings(chf_kable(tab, caption_text = "Cap.", font = font))
}

work <- tempfile("chef-row-height-")
dir.create(work)
css <- c(
  "@page { size: 8.5in 11in; margin: 30mm; }",
  "body { font-family: Helvetica, Arial, sans-serif; font-size: 10pt; }",
  readLines(system.file("chf_kable", "chf_kable.css", package = "chef"))
)
writeLines(css, file.path(work, "page.css"))

# Runs in the page: each body row laid out on its own with the header, in a box the text
# block's width.
js <- "
(() => {
  const t = document.querySelector('table.chf-kable');
  const out = [];
  const rows = Array.from(t.querySelectorAll(':scope > tbody > tr'));
  rows.forEach((tr, i) => {
    const box = document.createElement('div');
    box.style.cssText = 'width: WIDTHpx;';
    const c = t.cloneNode(false);
    const head = t.querySelector(':scope > thead').cloneNode(true);
    const body = document.createElement('tbody');
    body.appendChild(tr.cloneNode(true));
    c.appendChild(head); c.appendChild(body);
    box.appendChild(c);
    document.body.appendChild(box);
    const r = c.querySelector(':scope > tbody > tr');
    const h = c.querySelector(':scope > thead > tr');
    const cols = Array.from(r.children).map(td => td.getBoundingClientRect().width);
    out.push({row: i + 1, row_px: r.getBoundingClientRect().height,
              head_px: h.getBoundingClientRect().height,
              table_px: c.getBoundingClientRect().width, cols: cols.join(' ')});
    box.remove();
  });
  const td = t.querySelector('tbody td');
  const cs = getComputedStyle(td);
  return JSON.stringify({rows: out, cls: t.className, line_height: cs.lineHeight,
    font: cs.fontSize, pad_top: cs.paddingTop, pad_bottom: cs.paddingBottom,
    spacing: getComputedStyle(t).borderSpacing});
})()
"

b <- chromote::ChromoteSession$new()
invisible(b$Emulation$setScriptExecutionDisabled(value = TRUE))
out <- vector("list", nrow(cases))
for (i in seq_len(nrow(cases))) {
  k <- cases[i, ]
  tab <- pscis[1:20, ]
  if (k$reps > 0) tab[["assessment comment"]][5] <- paste(rep(long, k$reps), collapse = " ")
  if (k$ncol < 13) tab <- tab[, unique(c(seq_len(k$ncol - 1), ncol(tab)))]
  html_tab <- paged_kable(tab, k$font)
  stem <- sprintf("h_f%d_c%d_r%d", k$font, k$ncol, k$reps)
  writeLines(c("---", "title: probe", "---", "", as.character(html_tab)),
             file.path(work, paste0(stem, ".Rmd")))
  html <- rmarkdown::render(
    file.path(work, paste0(stem, ".Rmd")),
    output_format = pagedown::html_paged(css = c("default-fonts", "default-page", "default",
                                                 file.path(work, "page.css"))),
    quiet = TRUE, envir = new.env()
  )
  p <- b$Page$loadEventFired(wait_ = FALSE)
  b$Page$navigate(paste0("file://", html), wait_ = FALSE)
  b$wait_for(p)
  v <- jsonlite::fromJSON(b$Runtime$evaluate(
    gsub("WIDTH", sprintf("%.4f", text_width), js, fixed = TRUE)
  )$result$value)
  rows <- v$rows
  out[[i]] <- data.frame(
    font_px = k$font, ncol = k$ncol, reps = k$reps, row = rows$row,
    comment_chars = nchar(ifelse(is.na(tab[["assessment comment"]]), "",
                                 tab[["assessment comment"]]))[rows$row],
    row_px = round(rows$row_px, 2), head_px = round(rows$head_px, 2),
    table_px = round(rows$table_px, 2), cols_px = rows$cols,
    wrap = grepl("chf-kable-wrap", v$cls, fixed = TRUE),
    line_height = v$line_height, cell_font = v$font, pad_top = v$pad_top,
    pad_bottom = v$pad_bottom, border_spacing = v$spacing,
    text_width_px = round(text_width, 2), text_height_px = round(text_height, 2),
    run_utc = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  )
  cat(stem, "max row", max(rows$row_px), "head", rows$head_px[1], "wrap", out[[i]]$wrap[1], "\n")
}
invisible(b$close())
out <- do.call(rbind, out)
utils::write.csv(out, f_out, row.names = FALSE)
cat("wrote", f_out, "\n")
