# Measure each test table's narrowest layout in Chrome, the width #1 inferred decides
# whether chrome_print() hangs (chef#10).
#
# Each of #1's plain-layout kableExtra configurations (no fixed layout, no word breaking),
# and three printed for #10 just over the text width, is rendered to pagedown::html_paged
# exactly as run_engines.R renders it, with no print.
# The page is then opened in headless Chrome with page scripts disabled, so paged.js does
# not paginate it and the table is laid out once, with pagedown's CSS and the test page's
# own. Each table is moved into a zero-width box, where a table can be no narrower than its
# min-content width, and the table's width and each header cell's are read. One more row
# gives column 1 the `min-width: 1in` that chf_kable(col_width_min = 1) writes.
#
# Beside Chrome's width, `est_px` is chef's own estimate (chf_kable_width(), loaded from the
# source tree) for the same table, and `err_px` how far it is from Chrome. `est_page_px` is
# chef's estimate of the widest the table can be on one page: the header with its widest row,
# which paged.js cannot lay out narrower; Chrome is not asked for it.
#
# Usage, from the repo root:
#   Rscript research/table-engine/probe_table_width.R
# Writes research/table-engine/results_table_width.csv.

dir_eng <- normalizePath("research/table-engine", mustWork = TRUE)
f_out <- file.path(dir_eng, "results_table_width.csv")

pkgload::load_all(normalizePath("."), quiet = TRUE)

# The configurations, with the print outcome results.csv records for each (#1, and #10 for
# the three near the text width); NA where no print was run.
cfg <- expand.grid(truncate = c(0L, 300L), id = 1:9, stringsAsFactors = FALSE)
base <- data.frame(
  id = 1:9,
  engine = c("kableExtra", "kableExtra", "kableExtra", "kableExtra", "fpr_kable_noscroll",
             "kableExtra", "kableExtra", "kableExtra", "kableExtra"),
  font_px = c(12L, 12L, 9L, 9L, 9L, 11L, 12L, 10L, 9L),   # fpr_kable runs at 9 px
  ncol = c(0L, 9L, 0L, 0L, 0L, 11L, 10L, 12L, 0L),
  row_avoid = c(FALSE, FALSE, FALSE, TRUE, FALSE, FALSE, FALSE, FALSE, FALSE),
  col_width_min = c(rep(NA, 8), 1L)
)
cfg <- merge(cfg, base, by = "id")
res <- utils::read.csv(file.path(dir_eng, "results.csv"), stringsAsFactors = FALSE)
res <- res[res$output == "paged" & !res$fixed_layout & !res$wrap_anywhere, ]
cfg$print <- vapply(seq_len(nrow(cfg)), function(i) {
  r <- cfg[i, ]
  if (!is.na(r$col_width_min)) return(NA_character_)
  fp <- if (r$engine == "fpr_kable_noscroll") 12L else r$font_px  # fpr rows carry the default
  m <- res[res$engine == r$engine & res$truncate == r$truncate & res$font_px == fp &
             res$ncol == r$ncol & res$row_avoid == r$row_avoid, "status"]
  stopifnot(length(m) <= 1)
  if (length(m) == 0) NA_character_ else m
}, "")

# The table as table-engine.Rmd builds it, as knitr writes it, and chef's estimate of it.
estimate <- function(r) {
  tab <- utils::read.csv(file.path(dir_eng, "table.csv"), na.strings = "", check.names = FALSE,
                         encoding = "UTF-8")
  if (r$truncate > 0) tab$ASSESSMENT_COMMENT <- substr(tab$ASSESSMENT_COMMENT, 1, r$truncate)
  if (r$ncol > 0) tab <- tab[, unique(c(seq_len(r$ncol - 1), ncol(tab)))]
  names(tab) <- gsub("_", " ", tolower(names(tab)))
  k <- knitr::kable(tab, format = "html", caption = "cap", booktabs = TRUE)
  chf_kable_width(k, r$font_px, col_width_min = if (is.na(r$col_width_min)) NULL else r$col_width_min,
                  width_min = "1.0in")
}

render_paged <- function(r, work) {
  file.copy(file.path(dir_eng, c("table-engine.Rmd", "table-engine.css", "table.csv")), work,
            overwrite = TRUE)
  fmt <- pagedown::html_paged(css = c("default-fonts", "default-page", "default", "table-engine.css"))
  rmarkdown::render(
    file.path(work, "table-engine.Rmd"), output_format = fmt,
    output_file = paste0("w", r$id, "_", r$truncate, ".html"), output_dir = work,
    params = list(engine = r$engine, truncate = r$truncate,
                  font_px = if (r$engine == "fpr_kable_noscroll") 12L else r$font_px,
                  ncol = r$ncol, row_avoid = r$row_avoid, fixed_layout = FALSE,
                  wrap_anywhere = FALSE),
    quiet = TRUE, envir = new.env()
  )
}

# Runs in the page: the table's min-content width, each column's, and the first body
# cell's padding and borders. MINCOL, when not 0, is the column given a 1 in minimum width,
# on its body cells, as kableExtra::column_spec(width_min =) writes it.
js <- "
(() => {
  const t = document.querySelector('table');
  if (MINCOL > 0) t.querySelectorAll('tbody tr td:nth-child(' + MINCOL + ')')
    .forEach(td => td.style.minWidth = '1in');
  const box = document.createElement('div');
  box.style.cssText = 'width: 0; overflow: visible;';
  t.parentNode.insertBefore(box, t);
  box.appendChild(t);
  const cols = Array.from(t.querySelectorAll('thead tr:last-child th'))
    .map(th => th.getBoundingClientRect().width);
  const td = t.querySelector('tbody td');
  const cs = getComputedStyle(td);
  return JSON.stringify({
    table: t.getBoundingClientRect().width,
    cols: cols,
    pad: parseFloat(cs.paddingLeft) + parseFloat(cs.paddingRight),
    border: parseFloat(cs.borderLeftWidth) + parseFloat(cs.borderRightWidth),
    font: cs.fontSize, family: cs.fontFamily,
    spacing: getComputedStyle(t).borderSpacing, collapse: getComputedStyle(t).borderCollapse
  });
})()
"

b <- chromote::ChromoteSession$new()
invisible(b$Emulation$setScriptExecutionDisabled(value = TRUE))
work <- tempfile("chef-width-")
dir.create(work)
out <- vector("list", nrow(cfg))
for (i in seq_len(nrow(cfg))) {
  r <- cfg[i, ]
  html <- render_paged(r, work)
  p <- b$Page$loadEventFired(wait_ = FALSE)
  b$Page$navigate(paste0("file://", html), wait_ = FALSE)
  b$wait_for(p)
  mincol <- if (is.na(r$col_width_min)) 0L else r$col_width_min
  est <- estimate(r)
  v <- jsonlite::fromJSON(b$Runtime$evaluate(gsub("MINCOL", mincol, js, fixed = TRUE))$result$value)
  out[[i]] <- data.frame(
    engine = r$engine, truncate = r$truncate, font_px = r$font_px,
    ncol = length(v$cols), row_avoid = r$row_avoid, col_width_min = r$col_width_min,
    print = r$print, chrome_min_px = round(v$table, 1), est_px = round(est[["table"]], 1),
    est_page_px = round(est[["page"]], 1),
    cols_px = paste(round(v$cols, 1), collapse = " "),
    cell_pad_px = v$pad, cell_border_px = v$border, cell_font = v$font,
    border_collapse = v$collapse, border_spacing = v$spacing, font_family = v$family,
    run_utc = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  )
  print(out[[i]][, c("engine", "truncate", "font_px", "ncol", "col_width_min", "print",
                     "chrome_min_px", "est_px")], row.names = FALSE)
}
invisible(b$close())
out <- do.call(rbind, out)
out$text_width_px <- round(8.5 * 96 - 2 * 30 / 25.4 * 96, 1)
out$err_px <- round(out$est_px - out$chrome_min_px, 1)
out$over <- out$chrome_min_px > out$text_width_px
out$est_over <- out$est_px > out$text_width_px
out$page_over <- out$est_page_px > out$text_width_px
utils::write.csv(out, f_out, row.names = FALSE)
cat("\nwrote", f_out, "\n")
