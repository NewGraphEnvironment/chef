# Where does Chrome break a run of text, over every printable ASCII punctuation mark and the
# common non-ASCII ones (chef#10)? chf_kable() estimates a column's narrowest width from the
# runs Chrome cannot break, so its rule for them is checked here against the whole population,
# not a sample.
#
# Each case is a short string around one mark: letters or digits on each side (`abc-def`,
# `123-456`, `abc-456`, `123-def`), and the mark with a space before or after it (`abcd -efgh`,
# `abcd- efgh`). Headless Chrome (chromote) lays each out at its min-content width in 16 px
# Helvetica with `hyphens: auto` and no `lang`, as pagedown's CSS and the test page set it.
# `chrome_px` is that width. `chef_px` is the widest of the runs chef's chf_unbreakable() makes
# of the same string, each measured by Chrome on one line, so the two differ only where the
# rule does; `agree` allows 0.5 px for kerning. `split` names where Chrome broke, read from
# which candidate width it matched.
#
# Usage, from the repo root:
#   Rscript research/table-engine/probe_breaks.R
# Writes research/table-engine/results_breaks.csv.

dir_eng <- normalizePath("research/table-engine", mustWork = TRUE)
pkgload::load_all(normalizePath("."), quiet = TRUE)

ascii <- strsplit(rawToChar(as.raw(c(33:47, 58:64, 91:96, 123:126))), "")[[1]]
other <- c("\u2013", "\u2014", "\u2018", "\u2019", "\u201c", "\u201d", "\u2026", "\u00b0",
           "\u00b1", "\u00d7", "\u00b5", "\u00e9", "\u00a0", "\u00ad", "\u2022", "\u2032")
marks <- c(ascii, other)
sides <- list(LL = c("abc", "def"), DD = c("123", "456"), LD = c("abc", "456"), DL = c("123", "def"))
cases <- do.call(rbind, lapply(marks, function(m) {
  rbind(
    do.call(rbind, lapply(names(sides), function(k) {
      data.frame(mark = m, context = k, left = sides[[k]][1], right = sides[[k]][2],
                 text = paste0(sides[[k]][1], m, sides[[k]][2]))
    })),
    data.frame(mark = m, context = c("space_before", "space_after"), left = c("abcd ", "abcd"),
               right = c("efgh", " efgh"), text = c(paste0("abcd ", m, "efgh"), paste0("abcd", m, " efgh")))
  )
}))

b <- chromote::ChromoteSession$new()
html <- tempfile(fileext = ".html")
writeLines(paste0('<html><body style="font-family: Helvetica, Arial, sans-serif; font-size: 16px;',
                  ' hyphens: auto"></body></html>'), html)
p <- b$Page$loadEventFired(wait_ = FALSE)
b$Page$navigate(paste0("file://", html), wait_ = FALSE)
b$wait_for(p)
widths <- function(xs, min_content) {
  style <- if (min_content) "display: inline-block; width: min-content" else "white-space: pre"
  js <- sprintf("(() => JSON.stringify(%s.map(t => { const d = document.createElement('span');
    d.style.cssText = '%s'; d.textContent = t; document.body.appendChild(d);
    const r = d.getBoundingClientRect().width; d.remove(); return r; })))()",
    jsonlite::toJSON(xs), style)
  jsonlite::fromJSON(b$Runtime$evaluate(js)$result$value)
}
widest <- function(runs) vapply(runs, function(r) if (length(r)) max(widths(r, FALSE)) else 0, 0)

cases$chrome_px <- widths(cases$text, TRUE)
# A run that ends at a soft hyphen is drawn by Chrome with a hyphen there.
cases$chef_px <- widest(lapply(chf_unbreakable(cases$text), function(r) sub("\u00ad$", "-", r)))
# Which break Chrome made around the mark: none, before it, after it, or both.
trim <- function(x) gsub("^ +| +$", "", x)
cand <- cbind(
  none = widest(as.list(trim(cases$text))),
  after = widest(Map(function(l, m, r) trim(c(paste0(l, m), r)), cases$left, cases$mark, cases$right)),
  before = widest(Map(function(l, m, r) trim(c(l, paste0(m, r))), cases$left, cases$mark, cases$right)),
  both = widest(Map(function(l, m, r) trim(c(l, m, r)), cases$left, cases$mark, cases$right))
)
cases$split <- apply(abs(cand - cases$chrome_px), 1, function(d) {
  hit <- names(d)[d < 0.05]
  if (length(hit)) paste(hit, collapse = "|") else "other"
})
# Within half a pixel: kerning across a run boundary (d and a curly apostrophe) moves 0.3 px.
cases$agree <- abs(cases$chrome_px - cases$chef_px) < 0.5
cases$codepoint <- sprintf("U+%04X", vapply(cases$mark, utf8ToInt, 0L))
invisible(b$close())
cases$run_utc <- format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
utils::write.csv(cases[, c("codepoint", "mark", "context", "text", "chrome_px", "chef_px", "agree",
                           "split", "run_utc")],
                 file.path(dir_eng, "results_breaks.csv"), row.names = FALSE, fileEncoding = "UTF-8")
cat(sum(cases$agree), "of", nrow(cases), "cases agree\n")
print(cases[!cases$agree, c("codepoint", "context", "text", "chrome_px", "chef_px", "split")], row.names = FALSE)
