# Can chef freeze an lt table's left columns with CSS alone? (chef#75)
# chf_dt() freezes the first columns through DT's FixedColumns extension; lt has none. lt
# already keeps its header in view with `position: sticky` inside its scroll box (lt.css), so
# this tries the same rule sideways: the first k columns' cells get `position: sticky`, a
# `left` offset and an opaque background, through a <style> in the page head. k = 1 needs
# `left: 0`; k = 2 and 3 need each column's `left` to be the widths before it, so those widths
# are fixed with lt_width(). Each case renders the test table (table.csv, first 20 rows,
# interactive as chf_dt() is) in a box narrower than the table, scrolls the box, and reads
# from the browser:
#   wrap_scrolls        the box scrolls sideways (its content is wider than it)
#   head_shift_px       the largest horizontal move of a frozen header cell when the box scrolls
#                       300 px (0 means frozen)
#   body_shift_px       the same for the frozen body cells
#   free_shift_px       the move of the first unfrozen body cell (about -300 means it scrolled)
#   frozen_gap_px       left edge of each frozen column minus the right edge of the one before,
#                       after the scroll (k > 1; 0 is flush, negative overlaps, positive a gap)
#   gap_after_resize_px the first of those gaps after a reader drags column 1's resize handle
#                       80 px wider (k > 1): the fixed `left` does not follow the new width
#   top_at_frozen_body  which element is drawn on top at the centre of a frozen body cell after
#                       the scroll: "frozen" when the frozen cell covers what scrolled under it
#   top_at_corner       the same at the centre of the first header cell, the box also scrolled
#                       down, where the sticky header and the sticky column meet
#   group_cell_shift_px the move of a row-group row's cell (group case only)
#   css_lines           lines of CSS the freeze took (one rule a line)
#   js_lines            lines of script that set the offsets from measured widths (the _js cases)
#
# Usage: Rscript research/table-engine/probe_lt_frozen.R
# Writes research/table-engine/results_lt_frozen.csv, replacing the rows of an earlier run with
# the same lt version.

tab <- utils::read.csv("research/table-engine/table.csv", na.strings = "", check.names = FALSE,
                       encoding = "UTF-8")[1:20, ]
names(tab) <- tolower(names(tab))
w1 <- "7em"    # widths fixed on the first columns for k > 1; each `left` is the sum before it
w2 <- "12em"
w3 <- "10em"

# Sets each frozen column's `left` to the widths of the columns before it, measured on the last
# header row, and again whenever one of those header cells changes size.
freeze_js <- function(k) {
  c(
  "<script>",
  "addEventListener('load', function() {",
  sprintf("  var k = %d, t = document.querySelector('.lt-table'); if (!t) return;", k),
  "  var hr = t.querySelectorAll('thead tr'), h = hr[hr.length - 1];",
  "  var fix = function() {",
  "    var x = 0;",
  "    for (var j = 0; j < k; j++) {",
  "      h.children[j].style.left = x + 'px';",
  "      t.querySelectorAll('tbody tr').forEach(function(r) {",
  "        if (r.children.length > k) r.children[j].style.left = x + 'px'; });",
  "      x += h.children[j].getBoundingClientRect().width;",
  "    }",
  "  };",
  "  fix();",
  "  var ro = new ResizeObserver(fix);",
  "  for (var j = 0; j < k; j++) ro.observe(h.children[j]);",
  "});",
  "</script>"
  )
}

freeze_css <- function(k) {
  # One rule per frozen column: the header cells and body cells in that position. `:nth-child()`
  # counts a row's cells, not its columns, so in a spanner row it picks the wrong cells (the
  # k2_spanner case measures the column-label row only).
  # `!important` on position: lt-interactive.css sets `th:has(.lti-resizer) { position: relative }`
  # for the resize handle, later in the page and as specific as this rule; a sticky cell still
  # anchors the handle, which is absolutely positioned.
  lefts <- c("0", w1, sprintf("calc(%s + %s)", w1, w2))[seq_len(k)]
  rule <- paste0(".lt-table th:nth-child(%d), .lt-table tbody td:nth-child(%d) {",
                 " position: sticky !important; left: %s; z-index: 1; background: Canvas; }")
  rules <- sprintf(rule, seq_len(k), seq_len(k), lefts)
  # The header row stays above the body as it scrolls under it (lt.css gives thead z-index 2);
  # the frozen header cells sit above the other header cells.
  c(rules, sprintf(".lt-table thead th:nth-child(-n+%d) { z-index: 3; }", k))
}

cases <- list(
  list(case = "k1", k = 1, spanner = FALSE, group = FALSE),
  list(case = "k2", k = 2, spanner = FALSE, group = FALSE),
  list(case = "k2_spanner", k = 2, spanner = TRUE, group = FALSE),
  list(case = "k2_group", k = 2, spanner = FALSE, group = TRUE),
  list(case = "k3", k = 3, spanner = FALSE, group = FALSE),   # chf_dt()'s default cols_freeze_left
  # The same with each frozen column's `left` set from the measured widths by a script, again
  # whenever a frozen header cell changes size (a resize drag, a font load)
  list(case = "k3_js", k = 3, spanner = FALSE, group = FALSE, js = TRUE),
  list(case = "k3_js_group", k = 3, spanner = FALSE, group = TRUE, js = TRUE)
)

d <- tempfile("chef-lt-frozen-")
dir.create(d)

probe <- function(cs) {
  css <- freeze_css(cs$k)
  x <- lt::lt(tab)
  if (cs$group) x <- lt::lt_group(x, ~ crossing_type_desc)
  if (cs$spanner) x <- lt::lt_spanner(x, "Crossing", c("stream_crossing_id", "stream_name"))
  if (cs$k == 2) x <- lt::lt_width(x, stream_crossing_id = w1, stream_name = w2)
  if (cs$k == 3) x <- lt::lt_width(x, stream_crossing_id = w1, stream_name = w2, road_name = w3)
  x <- x |>
    lt::lt_interactive() |>
    lt::lt_wrap(style = "max-width: 700px; max-height: 20em; overflow: auto")
  page <- file.path(d, paste0(cs$case, ".html"))
  html <- format(x, fragment = FALSE)
  html <- sub("</head>", paste0("<style>\n", paste(css, collapse = "\n"), "\n</style>\n</head>"), html,
              fixed = TRUE)
  js_lines <- if (isTRUE(cs$js)) freeze_js(cs$k) else character()
  if (length(js_lines)) html <- sub("</body>", paste0(paste(js_lines, collapse = "\n"), "\n</body>"), html, fixed = TRUE)
  writeLines(html, page)

  b <- chromote::ChromoteSession$new(width = 1000, height = 800)
  on.exit(b$close(), add = TRUE)
  loaded <- b$Page$loadEventFired(wait_ = FALSE)
  b$Page$navigate(paste0("file://", normalizePath(page)), wait_ = FALSE)
  b$wait_for(loaded)
  Sys.sleep(1)
  js <- function(expr) b$Runtime$evaluate(expr, returnByValue = TRUE)$result$value
  # Left edges of the first k header cells (last header row), the first k cells and the first
  # free cell of the first body row that is not a group row.
  edges <- function() {
    js(sprintf(paste0(
    "(function() { var k = %d, t = document.querySelector('.lt-table');",
    "  var hr = t.querySelectorAll('thead tr'), h = hr[hr.length - 1];",
    "  var body = Array.from(t.querySelectorAll('tbody tr')).find(function(r) {",
    "    return r.children.length > k + 1; });",
    "  var g = Array.from(t.querySelectorAll('tbody tr')).find(function(r) {",
    "    return r.children.length === 1; });",
    "  var L = function(e) { return e ? e.getBoundingClientRect().left : null; };",
    "  var R = function(e) { return e ? e.getBoundingClientRect().right : null; };",
    "  var out = {free: L(body.children[k]), group: g ? L(g.children[0]) : null,",
    "    gaps: [], frozen: []};",
    "  for (var j = 1; j < k; j++) out.gaps.push(L(body.children[j]) - R(body.children[j - 1]));",
    "  out.head = []; for (var j = 0; j < k; j++) { out.head.push(L(h.children[j])); out.frozen.push(L(body.children[j])); }",
    "  return out; })()"
    ), cs$k))
  }
  scroll <- function(x, y) {
    js(sprintf(paste0(
      "(function() { var w = document.querySelector('.lt-wrap'); w.scrollLeft = %d; w.scrollTop = %d;",
      "  return w.scrollWidth > w.clientWidth; })()"
    ), x, y))
  }
  wrap_scrolls <- scroll(0, 0)
  e0 <- edges()
  scroll(300, 0)
  Sys.sleep(0.3)
  e1 <- edges()
  # Which cell is drawn at a point: the frozen one, or whatever scrolled under it.
  top_at <- function(sel) {
    js(sprintf(paste0(
    "(function() { var c = document.querySelector('%s'); if (!c) return 'no cell';",
    "  var r = c.getBoundingClientRect();",
    "  var e = document.elementFromPoint(r.left + r.width / 2, r.top + r.height / 2);",
    "  var cell = e && e.closest('td, th');",
    "  return cell === c ? 'frozen' : cell ? cell.tagName + ' ' + (cell.textContent || '').slice(0, 20) : 'none'; })()"
    ), sel))
  }
  body_sel <- ".lt-table tbody tr td:nth-child(1)"
  top_body <- top_at(body_sel)
  scroll(300, 120)
  Sys.sleep(0.3)
  top_corner <- top_at(".lt-table thead tr:last-child th:nth-child(1)")
  # A reader drags the first column's resize handle 80 px wider (lt_interactive(resize = TRUE),
  # the default): a fixed `left` on the next frozen column does not follow; the _js cases
  # re-measure.
  gap_resized <- NA_real_
  if (cs$k > 1) {
    scroll(0, 0)
    h <- js(paste0(
      "(function() { var r = document.querySelector('.lt-table thead tr:last-child th:nth-child(1) .lti-resizer');",
      "  if (!r) return null; var b = r.getBoundingClientRect();",
      "  return {x: b.left + b.width / 2, y: b.top + b.height / 2}; })()"
    ))
    if (!is.null(h)) {
      mouse <- function(type, x) {
        b$Input$dispatchMouseEvent(type = type, x = x, y = h$y, button = "left", clickCount = 1L)
      }
      mouse("mousePressed", h$x)
      for (dx in seq(10, 80, by = 10)) mouse("mouseMoved", h$x + dx)
      mouse("mouseReleased", h$x + 80)
      Sys.sleep(0.3)
      scroll(300, 0)
      Sys.sleep(0.3)
      gap_resized <- edges()$gaps[[1]]
    }
  }
  num <- function(x) if (is.null(x)) NA_real_ else round(as.numeric(x), 1)
  data.frame(
    case = cs$case,
    k = cs$k,
    wrap_scrolls = wrap_scrolls,
    head_shift_px = max(abs(unlist(e1$head) - unlist(e0$head))),
    body_shift_px = max(abs(unlist(e1$frozen) - unlist(e0$frozen))),
    free_shift_px = num(e1$free) - num(e0$free),
    frozen_gap_px = if (cs$k > 1) paste(round(unlist(e1$gaps), 1), collapse = " ") else NA_character_,
    gap_after_resize_px = round(as.numeric(gap_resized), 1),
    top_at_frozen_body = top_body,
    top_at_corner = top_corner,
    group_cell_shift_px = if (cs$group) num(e1$group) - num(e0$group) else NA_real_,
    css_lines = length(css),
    js_lines = max(0L, length(js_lines) - 2L),   # without the <script> tags
    lt = as.character(utils::packageVersion("lt")),
    chrome = b$Browser$getVersion()$product,
    run_utc = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  )
}

res <- do.call(rbind, lapply(cases, probe))
print(res[, 1:10])

out <- file.path("research", "table-engine", "results_lt_frozen.csv")
prev <- if (file.exists(out)) utils::read.csv(out, colClasses = "character") else res[0, ]
prev <- prev[!prev$lt %in% res$lt, , drop = FALSE]
utils::write.csv(rbind(prev, res), out, row.names = FALSE)
cat("wrote", nrow(prev) + nrow(res), "rows to", out, "\n")
