# Review round 3: chf_kable() / chf_font() (#7)

Reviewed 2026-11-13 against HEAD 8e1bb2f (branch `7-chf-kable-the-print-table-on-kableextra`,
base `scaffold`, merge-base 032bd3c). Every row below was probed with `pkgload::load_all()` of
the checkout beside `fpr_kable()` sourced from `fpr/R/fpr_kable.R` (knitr 1.52, kableExtra
1.4.0), outside a knit and in a simulated bookdown knit (`bookdown.internal.label = TRUE`,
`rmarkdown.pandoc.to = "html"`, chunk label set). No file in the repo was edited; probe
scripts live in the session scratchpad.

## Checklist read

- **code-check.md** (38 headings): read the prose of all 14 H3s under `## Mechanisms`
  (A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is
  not the property; Verification that reads its own output; A guard's scope, escape hatches,
  and remedies; A fix lands in one of two callers that share a harness; Restore the bug and
  prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's
  exit is not the work; Zero-length, empty, and unset are three different things; The probe
  is broken before the world is; Written data outlives the fix; Serialization loses meaning
  silently; One fact derived twice). 24 not read (Rules that stand alone, Security,
  Spreadsheets and PDFs: none applies to this diff).
- **code-check-r.md** (121 headings): read `nzchar(NA)` is TRUE; One very long table cell
  hangs paged.js; `expect_message(expr, regexp)` checks only the FIRST condition; testthat 3e
  `expect_message()` returns the condition; A `pkg::` call in a test passes
  `devtools::test()` and fails `R CMD check`; Under `R CMD check`, tests run from a temp dir
  against the INSTALLED package; Tests that silently do not run; `$` on a list
  partial-matches; A `function(...)` mock hides arguments; `tryCatch()` nests its handlers;
  A duplicate knitr chunk label fails the build. 110 not read.
- **code-check-shell.md** (71 headings): 0 read; the diff has no shell code.
- **code-check-spatial.md** (94 headings): 0 read; the diff has no spatial code.

## The mechanism

All three earlier findings, and the three below, share one assumption: **a caller's value has
the shape the author would type** (one named, non-NA character string). `knitr::kable()` and
`fpr_kable()` never inspect `caption_text`, `table.attr` or the order of `...`; they pass them
through, so they accept whatever kable accepts (and fpr's pipe path silently drops
`table.attr`). `chf_kable()` is the first layer that *inspects* caller values (`nzchar()`,
`grepl()` inside `if`, and filling `format` by name), and each inspection point imposes a
shape the layers around it never required. Round 1 (NULL caption into `nzchar`), round 2
(quote forms and `data-class` in `table.attr`) and the rows below are instances. The
remedy is one normalisation at the boundary of each inspected value, not another pattern:
`table.attr <- paste(table.attr, collapse = " ")` before the regex (NULL and `character(0)`
become `""`, a vector is joined, which is also what kable's HTML writer needs, since it fails
on the same three shapes), and `as.character()` before `nzchar()` in the message.

## Findings

- **[severity: fragile]** R/chf_kable.R:87 — `if (grepl(own_class, table.attr))` assumes
  `table.attr` is length 1. `table.attr = NULL` and `character(0)` error "argument is of length
  zero"; `table.attr = c('id="a"', 'style="b"')` errors "the condition has length > 1".
  `fpr_kable()` accepts all three, outside a knit and in one (its pipe table is rebuilt by
  `kable_styling()`, which drops `table.attr`). Fixing the `if` alone is not enough:
  `knitr::kable(format = "html")` itself fails on NULL and on length 2, so normalise with
  `paste(table.attr, collapse = " ")` before the regex. Likelihood is low (no existing call
  can have relied on fpr honouring `table.attr`), but it is an fpr-accepted input that now
  errors.
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things"
- **[severity: fragile]** R/chf_kable.R:110 — `nzchar(caption_text)` errors
  "'nzchar()' requires a character vector" on a factor caption, in the paged PDF with
  `scroll = TRUE` only. `fpr_kable()` and the web path of `chf_kable()` accept a factor
  caption (kable coerces it). Same class as round 1's NULL. `isTRUE(nzchar(as.character(caption_text)))`
  closes it; numeric and `list("a")` captions already work.
  - **Rule:** none
- **[severity: fragile]** R/chf_kable.R:84,92 — an unnamed argument in `...` now lands on
  kable's `digits` instead of `format`. `html_kable()` passes `format` by name, so the first
  unnamed `...` value binds to kable's next positional formal, `digits`; in `fpr_kable()` no
  format is named, so it binds to `format`. `fpr_kable(dat, "c", 11, NULL, FALSE, "500px",
  NULL, "1in", "html")` works; the same call to `chf_kable()` errors "non-numeric argument to
  mathematical function". A ninth positional argument is an unlikely call shape; listed
  because the contract is fpr's accepted inputs.
  - **Rule:** none

No other defect. Parity checks that came back clean are in the table (captions `""`, NULL and
NA number identically in a bookdown knit; default escaping of cells and caption is
byte-identical to fpr's).

## Enumeration

Every place in R/chf_kable.R and R/chf_font.R where a caller-supplied value is inspected,
rewritten or passed on. "fpr" means `fpr_kable()`'s behaviour on the same input. OK = runs and
matches fpr's output or improves on it; ERR = errors.

| # | Place | Value | NULL | NA | length 0 | length > 1 | odd-but-legal shapes | Verdict |
|---|---|---|---|---|---|---|---|---|
| 1 | L92 `knitr::kable(dat, ...)` | `dat` | OK (empty table; fpr ERR) | n/a | 0-row frame OK (fpr prints an NA row) | n/a | matrix, tibble OK; `list(df, df)` OK via `kables` (fpr ERR) | no defect |
| 2 | L92 `caption = caption_text` | `caption_text` | OK, no caption (= fpr) | OK, no caption in knit (= fpr) | `""`: numbered empty caption `(\#tab:x)` in a bookdown knit, identical in fpr | passed to kable as fpr does | factor, numeric OK; `&`, `<i>`, quotes HTML-escaped identically to fpr; `caption =` in `...` partial-matches `caption_text` in both | no defect |
| 3 | L110-111 `nzchar()` / `anyNA()` in the scroll message (paged + `scroll = TRUE` only) | `caption_text` | OK, "a table" | OK, "a table" | `""` and `character(0)` OK, "a table" | OK, "a table" | numeric OK ("3"); `list("a")` OK; **factor ERR** | **finding 2** |
| 4 | L97 `font_size = font` | `font` (default `chf_font()`) | OK, no size (= fpr) | "NApx" (= fpr) | passed (= fpr) | passed, runs (= fpr) | `"12"` gives 12px (= fpr) | no defect |
| 5 | L98-99 `is.null()` then `footnote(symbol =)` | `footnote_text` | skipped | OK (= fpr) | `character(0)` ERR in kableExtra, identical in fpr | passed (= fpr) | none | no defect (parity) |
| 6 | L101-102 `is.null()` then `column_spec()` | `col_width_min`, `width_min` | skipped / passed | passed (= fpr) | `integer(0)` OK (= fpr) | passed (= fpr) | none | no defect |
| 7 | L104-120 `is.null()`, `identical(scroll, TRUE)` | `scroll` | scroll on web, none paged (intended) | none (accepted convention) | `logical(0)` none | `c(TRUE, TRUE)` none (accepted) | `"yes"`, `F`, `0` none; `TRUE` paged gives message and none | no defect (owner's decision) |
| 8 | L121 `scroll_box(height =)` | `scroll_box_height` | passed (= fpr) | passed (= fpr) | passed (= fpr) | passed (= fpr) | none | no defect |
| 9 | L84 `html_kable(..., format = "html")` exact-name intercept | `format` in `...` | OK, kable picks its default (pipe outside a knit), class lost, warning (= fpr) | ERR in both | n/a | n/a | `"latex"` OK in both; `"pipe"`, `"simple"`, `"rst"` OK, class lost, warning (= fpr) | no defect |
| 10 | L86-91 regex rewrite of `table.attr` | `table.attr` in `...` | **ERR** (fpr OK) | `class="chf-kable" NA`: stray `na` attribute, harmless | **ERR** (fpr OK) | **ERR** (fpr OK) | `'id="t1"'`, `class="m"`, `class='m'`, `data-class="x"`, `class = "m"` OK; `CLASS='m'` and unquoted `class=m` keep chef's class and drop the caller's (duplicate attribute; fpr drops all of `table.attr`, so not a regression) | **finding 1** |
| 11 | L92-93 `...` passed to kable after `format` and `table.attr` | unnamed values in `...` | n/a | n/a | n/a | n/a | **first unnamed value binds to `digits`, not `format`** (fpr: `format`) | **finding 3** |
| 12 | L92-93 `...` passed to kable | named values: `label` | n/a | n/a | n/a | n/a | `label = "x"` OK (fpr ERR, matched by multiple) | no defect |
| 13 | L92-93 `...` passed to kable | named values: `booktabs`, `col.names`, `digits`, `align` | n/a | n/a | n/a | n/a | `booktabs = FALSE` OK (both go to kable's `...`, = fpr); `col.names`, `dig =` (partial) OK (= fpr); `form =` ERR in both; `table.a =` ignored in both | no defect |
| 14 | L92-93 `...` passed to kable | `escape` | n/a | n/a | n/a | n/a | default TRUE: cells and caption byte-identical to fpr; `escape = FALSE` now passes HTML, so a bare `<` mangles its cell (`"a<b"` prints `a<b < td>`), where fpr ignored `escape`. Documented in NEWS | accepted change, not reported |
| 15 | L123 `isTRUE(getOption("knitr.in.progress"))` | option | not registered | not registered | not registered | not registered | `"yes"` not registered | no defect |
| 16 | L78 `chf_output() == "paged"` (and in `chf_font()`, L168) | not caller-supplied; always a length-1 string | n/a | n/a | n/a | n/a | n/a | no defect |
| 17 | chf_font.R L169 `getOption("chef.font_paged", 9)` | option, returned untouched | falls back to 9 | returned; becomes "NApx" (= fpr `font = NA`) | returned, passed (= fpr) | returned; kable_styling runs | `"12"` becomes 12px | no defect (no inspection) |
| 18 | chf_font.R L171 `getOption("chef.font_web", 11)` | option, returned untouched | falls back to 11 | as row 17 | as row 17 | as row 17 | as row 17 | no defect |
| 19 | L130-137 `chf_kable_dependency()` | no caller value | n/a | n/a | n/a | n/a | n/a | no defect |

Rows 10 and 11 are where the mechanism still lives. Rows 3 and 10 are the only places a caller
value meets `if`, `grepl` or `nzchar`; every other row passes the value through untouched, so it
inherits kable's and kableExtra's behaviour, identical to fpr's.

## Triage (main session, 2026-11-13)

All three findings fixed by normalising each inspected value once, where it enters, as the mechanism section prescribes:
- Row 3: `cap <- as.character(caption_text)`, named only when one non-NA, non-empty string.
- Row 10: `table.attr` collapsed to one string with NA pieces dropped, before the class regex.
- Row 11: `html_kable(format = "html", ..., table.attr = "")`, so a positional value in `...` binds to kable's `format`, as in fpr.

Enumeration re-run on the three rows (scratchpad `probe_rows.R`, chef against `fpr::fpr_kable()`, paged output, scroll = TRUE):
caption NULL / "" / NA / character(0) / factor all ok in both, and a two-piece caption is ok in chef where fpr errors;
table.attr NULL / character(0) / NA / two pieces / single-quoted class / data-class all keep the class;
a positional format, and format plus digits, are ok in both. The other 16 rows were already sound or matched fpr (table above).
The loop ends by this enumeration.
