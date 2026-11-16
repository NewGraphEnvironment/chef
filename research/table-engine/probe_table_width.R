# Measure each test table's narrowest layout in Chrome, the width #1 inferred decides
# whether chrome_print() hangs (chef#10).
#
# Each of #1's plain-layout kableExtra configurations (no fixed layout, no word breaking)
# is rendered to pagedown::html_paged exactly as run_engines.R renders it, with no print.
# The page is then opened in headless Chrome with page scripts disabled, so paged.js does
# not paginate it and the table is laid out once, with pagedown's CSS and the test page's
# own. Each table is moved into a zero-width box, where a table can be no narrower than its
# min-content width, and the table's width and each header cell's are read.
#
# Usage, from the repo root:
#   Rscript research/table-engine/probe_table_width.R
# Writes research/table-engine/results_table_width.csv.

dir_eng <- normalizePath("research/table-engine", mustWork = TRUE)
f_out <- file.path(dir_eng, "results_table_width.csv")

# The configurations, with what #1 recorded for them in results.csv.
cfg <- expand.grid(truncate = c(0L, 300L), id = 1:5, stringsAsFactors = FALSE)
base <- data.frame(
  id = 1:5,
  engine = c("kableExtra", "kableExtra", "kableExtra", "kableExtra", "fpr_kable_noscroll"),
  font_px = c(12L, 12L, 9L, 9L, 9L),   # fpr_kable runs at 9 px whatever font_px says
  ncol = c(0L, 9L, 0L, 0L, 0L),
  row_avoid = c(FALSE, FALSE, FALSE, TRUE, FALSE)
)
cfg <- merge(cfg, base, by = "id")
res <- utils::read.csv(file.path(dir_eng, "results.csv"), stringsAsFactors = FALSE)
res <- res[res$output == "paged" & !res$fixed_layout & !res$wrap_anywhere, ]
cfg$print_1 <- vapply(seq_len(nrow(cfg)), function(i) {
  r <- cfg[i, ]
  fp <- if (r$engine == "fpr_kable_noscroll") 12L else r$font_px  # fpr rows carry the default
  m <- res[res$engine == r$engine & res$truncate == r$truncate & res$font_px == fp &
             res$ncol == r$ncol & res$row_avoid == r$row_avoid, "status"]
  stopifnot(length(m) == 1)
  m
}, "")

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
# cell's padding and borders.
js <- "
(() => {
  const t = document.querySelector('table');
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
  v <- jsonlite::fromJSON(b$Runtime$evaluate(js)$result$value)
  out[[i]] <- data.frame(
    engine = r$engine, truncate = r$truncate, font_px = r$font_px,
    ncol = length(v$cols), row_avoid = r$row_avoid, print_1 = r$print_1,
    chrome_min_px = round(v$table, 1),
    cols_px = paste(round(v$cols, 1), collapse = " "),
    cell_pad_px = v$pad, cell_border_px = v$border, cell_font = v$font,
    border_collapse = v$collapse, border_spacing = v$spacing, font_family = v$family,
    run_utc = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  )
  print(out[[i]][, c("engine", "truncate", "font_px", "ncol", "row_avoid", "print_1",
                     "chrome_min_px", "cell_pad_px")], row.names = FALSE)
}
invisible(b$close())
out <- do.call(rbind, out)
out$text_width_px <- round(8.5 * 96 - 2 * 30 / 25.4 * 96, 1)
out$over <- out$chrome_min_px > out$text_width_px
utils::write.csv(out, f_out, row.names = FALSE)
cat("\nwrote", f_out, "\n")
