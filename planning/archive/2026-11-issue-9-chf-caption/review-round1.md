# Code-check round 1: #9 branch (be21036...6028a1a)

## Checklist read

- **code-check.md**: all 14 H3s under `## Mechanisms` read as prose, `|` rows skipped. None of
  the 24 headings under "Rules that stand alone", Security or Spreadsheets and PDFs read
  (none names a tool or shape this diff uses).
- **code-check-r.md**: read "`$` on a list partial-matches, so a longer sibling key answers
  for a missing one"; "Tests that silently do not run"; "A `skip_if_not()` skips only its own
  `test_that()` block"; "Base name shadowing in formal args"; "Cross-function consistency for
  label/string normalization"; "Inserting a helper between a roxygen block and its function
  rebinds `@export`"; "`nzchar(NA)` is TRUE — non-empty checks silently pass NA"; "Under
  `R CMD check`, tests run from a temp dir against the INSTALLED package"; "A `pkg::` call in a
  test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared". Checked
  against the index only: "`expect_gt()` and friends take no `info` argument" (the diff passes
  `info` to `expect_error()`, which takes it) and "testthat counts an uncaught error under
  `error`, not `failed`" (used when running the suite). 9 read; 112 not read.
- **code-check-shell.md**: 0 read, 71 not read (the diff has no shell code).
- **code-check-spatial.md**: 0 read, 94 not read (no spatial code).

## What was run (in a detached worktree at 6028a1a, now removed)

- `NOT_CRAN=true` `test_file()` of test-chf_caption.R and test-chf_dt.R after `load_all()`:
  42 and 71 passed, 0 failed, 0 errors, 0 skipped (render tests ran).
- `tools:::.check_packages_used_in_tests()` and `tools:::.check_packages_used()`: no output.
- Checked `opts_knit$get("quarto.version")` against Quarto 1.8.25's `share/rmd/execute.R`
  (sets `quarto.version = 1`) and knitr's own `is_quarto` set-up: correct signal.
- Checked bookdown 0.47's regexes behind the label claims: numbering `[-/[:alnum:]]`
  (`parse_fig_labels`), HTML references `[-:[:alnum:]]` (`resolve_refs_html`), caption line
  `^\s*<caption`: the roxygen, NEWS and research claims about them hold.

## Findings

- **[severity: bug]** R/chf_dt.R:48-49 (and man/chf_dt.Rd, `caption_text` item) — the
  `caption_text` doc says the chunk label "must be made of letters, digits, `-` and `/`". The
  code calls `chf_caption()`, whose check is `^[A-Za-z0-9-]+$`, so a chunk label holding `/`
  stops the knit with an error; its own test lists `"a/b"` as refused. `chf_caption()`'s doc
  says ASCII letters, digits and `-` only, and gives the reason (`/` gets a number that no
  reference reaches). A report author who follows `chf_dt()`'s doc and names a chunk
  `tab/sites` gets a failed build. The doc should say what `chf_caption()` says.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** R/chf_dt.R:90 and 130 — the caption goes to the numbered path whenever
  `knitr.in.progress` is TRUE, but only bookdown turns `(#tab:label)` into a number. In any
  other knit (`rmarkdown::html_document`, `html_vignette`, a pkgdown article) the caption the
  reader sees is the literal `(#tab:sites)Sites.`. Measured: an `html_document` render of
  `chf_dt(head(mtcars[1:3]), caption_text = "Sites.")` in a chunk labelled `sites` writes
  `<caption>(#tab:sites)Sites.` into the page. Outside a knit the same call gives a clean DT
  caption, so the knit and no-knit split (doc lines 18-23) is not where the behaviour changes.
  This also makes "as for [chf_kable()]" (line 19) wrong: `chf_kable()` gets its label from
  `knitr::kable()`, and knitr's `create_label()` writes `(\#` only when
  `opts_knit$get("bookdown.internal.label")` is TRUE (bookdown's `common_format_config` sets
  it), so `chf_kable()` writes no label in a plain knit. NEWS ("instead of leaving a caption
  unnumbered") lists the Quarto knit and a bad label as the cases it refuses, and a plain
  rmarkdown knit is a third case that is neither refused nor handled. The predicate knitr
  uses, `isTRUE(knitr::opts_knit$get("bookdown.internal.label"))`, is the one that matches
  the property. Note that gating on it would also route a Quarto knit to DT's caption
  instead of the error NEWS promises, so the Quarto check would have to come first.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** R/chf_caption.R:86-91, reached from R/chf_dt.R:130 — when a
  `chf_dt(caption_text = )` chunk's label fails the check (e.g. a chunk named `my_table`,
  measured), the error reads "`label` must be one string of ASCII letters, digits and `-`".
  `chf_dt()` has no `label` argument, so the message's remedy points at an argument the
  caller cannot pass. The fix the caller needs is to rename the chunk. Together with the
  first finding (the doc that permits `/`), the message and the doc give the reader opposite
  instructions.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

No other issues. The partial-match reasoning for putting `caption_text` after `...` holds
(R partially matches only formals before `...`). `list(...)` evaluates the dots early, which
is harmless here. The tests' `info =` is passed to `expect_error()`, which accepts it, and
every package the tests reach with `::` is declared.
