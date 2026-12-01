# Render the test table through each engine to the paged PDF and the web book,
# and record what happened (chef#1).
#
# Each render runs in its own R subprocess (callr) with a hard timeout, so an
# engine that wedges paged.js or Chrome is recorded as a timeout and the loop
# goes on; chrome_print() also has its own timeout. The first row is a control:
# chrome_print() of a trivial page, which separates a Chrome problem from a
# document problem.
#
# Every engine runs with the comments as they are and cut to 300 characters, to
# both outputs; DT runs to the web book only, since it is not a print engine.
#
# Usage, from the repo root:
#   Rscript research/table-engine/run_engines.R        # #1's engines (not lt)
#   Rscript research/table-engine/run_engines.R gt     # one engine
#   Rscript research/table-engine/run_engines.R lt lt_visible lt_static lt_chunkcap
#     the lt runs (chef#75), named on every invocation
#   Rscript research/table-engine/run_engines.R kableExtra font=9 ncol=9
#     a diagnostic: type size in px, and the first ncol columns plus the comment
#   Rscript research/table-engine/run_engines.R kableExtra font=9 avoid=1
#     a diagnostic: CSS that keeps each row on one page
#   Rscript research/table-engine/run_engines.R kableExtra fixed=1
#     a diagnostic: CSS fixed table layout, so the table cannot exceed the text width
#     (flextable's own table-layout rule wins, so for flextable only its word wrap applies)
#   Rscript research/table-engine/run_engines.R lt_visible pad=1
#     a diagnostic (chef#75): chef's print spacing, its 1 px cell padding and no caption padding
#     (inst/chf_kable's stylesheet, #51), and no side borders on header cells (lt.css's 4 px ones)
#   Rscript research/table-engine/run_engines.R kableExtra wrap=1
#     a diagnostic: CSS overflow-wrap: anywhere alone, with the browser's automatic layout

dir_eng <- normalizePath("research/table-engine", mustWork = TRUE)
dir_out <- file.path(dir_eng, "out")
dir_web <- file.path(dir_out, "web")   # gitignored
dir.create(dir_web, recursive = TRUE, showWarnings = FALSE)

engines_all <- c("gt", "gt_visible", "flextable", "flextable_flat", "kableExtra", "fpr_kable", "fpr_kable_noscroll", "DT",
                 "lt", "lt_visible", "lt_static", "lt_chunkcap")   # lt: chef#75
args <- commandArgs(trailingOnly = TRUE)
opt <- args[grepl("=", args, fixed = TRUE)]
args <- setdiff(args, opt)
opt_int <- function(name, default) {
  v <- sub(paste0("^", name, "="), "", opt[startsWith(opt, paste0(name, "="))])
  if (length(v)) as.integer(v) else default
}
font_px <- opt_int("font", 12L)
ncol <- opt_int("ncol", 0L)
row_avoid <- opt_int("avoid", 0L) == 1L
fixed_layout <- opt_int("fixed", 0L) == 1L
wrap_anywhere <- opt_int("wrap", 0L) == 1L
chef_pad <- opt_int("pad", 0L) == 1L
stopifnot(!is.na(font_px), !is.na(ncol), all(grepl("^(font|ncol|avoid|fixed|wrap|pad)=[0-9]+$", opt)))
# With no names, #1's eight engines, as before chef#75: the lt engines run only when named. A bare
# run still re-renders #1's PDFs and rows, under whatever packages are installed.
engines <- if (length(args) >= 1) args else engines_all[!startsWith(engines_all, "lt")]
stopifnot(all(engines %in% engines_all))
runs <- expand.grid(output = c("paged", "web"), truncate = c(0L, 300L), engine = engines,
                    stringsAsFactors = FALSE)
runs <- runs[!(runs$engine == "DT" & runs$output == "paged"), ]

timeout_print <- 120   # chrome_print()
timeout_child <- 300   # the whole subprocess

render_one <- function(dir_eng, dir_out, dir_web, engine, truncate, output, timeout_print,
                       font_px, ncol, row_avoid, fixed_layout, wrap_anywhere, chef_pad) {
  stem <- paste0(
    engine, if (truncate > 0) paste0("_cut", truncate),
    if (font_px != 12) paste0("_f", font_px), if (ncol > 0) paste0("_c", ncol),
    if (row_avoid) "_rowavoid", if (fixed_layout) "_fixed", if (wrap_anywhere) "_wrap",
    if (chef_pad) "_pad1"
  )
  pdf <- file.path(dir_out, paste0(stem, ".pdf"))
  # A paged run that fails must not leave an earlier run's PDF standing. Only the
  # paged run touches the PDF: the web run shares its stem.
  if (output == "paged") unlink(pdf)
  work <- tempfile("chef-engine-")
  dir.create(work)
  # Render from a copy, so the knit's intermediates never land in the repo.
  file.copy(file.path(dir_eng, c("table-engine.Rmd", "table-engine.css", "table.csv")), work)
  fmt <- switch(output,
    paged = pagedown::html_paged(css = c("default-fonts", "default-page", "default", "table-engine.css")),
    web = bookdown::html_document2(self_contained = TRUE)
  )
  t0 <- Sys.time()
  html <- rmarkdown::render(
    file.path(work, "table-engine.Rmd"), output_format = fmt,
    output_file = paste0(stem, ".html"), output_dir = work,
    params = list(engine = engine, truncate = truncate, font_px = font_px, ncol = ncol,
                  row_avoid = row_avoid, fixed_layout = fixed_layout, wrap_anywhere = wrap_anywhere,
                  chef_pad = chef_pad),
    quiet = TRUE, envir = new.env()
  )
  render_s <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
  if (output == "web") {
    file.copy(html, file.path(dir_web, basename(html)), overwrite = TRUE)
    return(list(render_s = render_s, print_s = NA_real_, pages = NA_integer_))
  }
  file.copy(html, file.path(dir_web, paste0(stem, "_paged.html")), overwrite = TRUE)
  t1 <- Sys.time()
  pagedown::chrome_print(html, output = pdf, timeout = timeout_print)
  print_s <- as.numeric(difftime(Sys.time(), t1, units = "secs"))
  list(render_s = render_s, print_s = print_s, pages = pdftools::pdf_info(pdf)$pages)
}

control_print <- function(timeout_print) {
  html <- tempfile(fileext = ".html")
  writeLines("<html><body><p>control</p></body></html>", html)
  t1 <- Sys.time()
  pdf <- pagedown::chrome_print(html, output = tempfile(fileext = ".pdf"), timeout = timeout_print)
  list(render_s = NA_real_, print_s = as.numeric(difftime(Sys.time(), t1, units = "secs")),
       pages = pdftools::pdf_info(pdf)$pages)
}

run <- function(f, args, engine, truncate, output, font_px, ncol, row_avoid, fixed_layout, wrap_anywhere,
                chef_pad = FALSE) {
  r <- tryCatch(
    c(status = "ok", callr::r(f, args = args, timeout = timeout_child, cleanup_tree = TRUE), message = ""),
    callr_timeout_error = function(e) list(status = "timeout", message = conditionMessage(e)),
    error = function(e) {
      msg <- conditionMessage(e)
      if (!is.null(e$parent)) msg <- conditionMessage(e$parent)
      list(status = if (grepl("timeout", msg, ignore.case = TRUE)) "timeout" else "error", message = msg)
    }
  )
  data.frame(
    engine = engine, truncate = truncate, font_px = font_px, ncol = ncol, row_avoid = row_avoid,
    fixed_layout = fixed_layout, wrap_anywhere = wrap_anywhere, chef_pad = chef_pad, output = output,
    status = r$status,
    render_s = round(if (is.null(r$render_s)) NA_real_ else r$render_s, 1),
    print_s = round(if (is.null(r$print_s)) NA_real_ else r$print_s, 1),
    pages = if (is.null(r$pages)) NA_integer_ else r$pages,
    message = gsub("[\r\n]+", " ", substr(r$message, 1, 300)),
    run_utc = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  )
}

# Each row is written to results.csv as soon as its run ends, replacing an earlier
# row for the same configuration (control rows are all kept), so a crash loses nothing.
f_res <- file.path(dir_eng, "results.csv")
write_row <- function(row) {
  res <- row
  if (file.exists(f_res)) {
    old <- utils::read.csv(f_res, na.strings = "NA", stringsAsFactors = FALSE)
    if (is.null(old$font_px)) old$font_px <- 12L   # rows written before the diagnostics existed
    if (is.null(old$ncol)) old$ncol <- 0L
    if (is.null(old$row_avoid)) old$row_avoid <- FALSE
    if (is.null(old$fixed_layout)) old$fixed_layout <- FALSE
    if (is.null(old$wrap_anywhere)) old$wrap_anywhere <- FALSE
    if (is.null(old$chef_pad)) old$chef_pad <- FALSE
    old <- old[, names(row)]
    # control rows are kept, one per invocation, so every timeout has its control
    key <- function(d) {
      ifelse(d$engine == "control", paste("control", d$run_utc),
             paste(d$engine, d$truncate, d$font_px, d$ncol, d$row_avoid, d$fixed_layout, d$wrap_anywhere,
                   d$chef_pad, d$output))
    }
    res <- rbind(old[!key(old) %in% key(row), ], row)
  }
  res <- res[order(res$engine != "control", res$engine, res$truncate, -res$font_px, res$ncol, res$row_avoid, res$fixed_layout, res$wrap_anywhere, res$chef_pad, res$output, res$run_utc), ]
  utils::write.csv(res, f_res, row.names = FALSE, na = "NA")
  print(row[, c("engine", "truncate", "font_px", "ncol", "row_avoid", "fixed_layout", "wrap_anywhere", "chef_pad", "output", "status", "render_s", "print_s", "pages")], row.names = FALSE)
}

write_row(run(control_print, list(timeout_print = timeout_print), "control", 0L, "paged", 12L, 0L, FALSE, FALSE, FALSE))
for (i in seq_len(nrow(runs))) {
  r <- runs[i, ]
  write_row(run(
    render_one,
    list(dir_eng = dir_eng, dir_out = dir_out, dir_web = dir_web, engine = r$engine,
         truncate = r$truncate, output = r$output, timeout_print = timeout_print,
         font_px = font_px, ncol = ncol, row_avoid = row_avoid, fixed_layout = fixed_layout,
         wrap_anywhere = wrap_anywhere, chef_pad = chef_pad),
    r$engine, r$truncate, r$output, font_px, ncol, row_avoid, fixed_layout, wrap_anywhere, chef_pad
  ))
}
