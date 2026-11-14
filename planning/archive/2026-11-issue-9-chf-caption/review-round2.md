# Code-check round 2: #9 branch (be21036...6a1a72d)

## Checklist read

- **code-check.md**: the prose of all 14 H3s under `## Mechanisms`, with `|` rows skipped.
  The latter half ("A shared working tree…" through "One fact derived twice") was skimmed
  rather than read closely, since the diff has no generator, wrapper or serializer. None of
  the 24 headings under "Rules that stand alone", Security, or Spreadsheets and PDFs were
  read: none names a tool or shape this diff uses.
- **code-check-r.md**: read "Cross-function consistency for label/string normalization",
  "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "Tests that
  silently do not run" and "Inserting a helper between a roxygen block and its function rebinds
  `@export`". Checked against the index line only: "`$` on a list partial-matches…",
  "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is
  undeclared" (round 1 ran `tools:::.check_packages_used_in_tests`; the test files' `::` set
  has not changed since) and "`expect_gt()` and friends take no `info` argument" (only
  `expect_error()` gets `info`). 4 read in full, 117 not.
- **code-check-shell.md**: 0 read, 71 not read (the diff has no shell code).
- **code-check-spatial.md**: 0 read, 94 not read (the diff has no spatial code).

## What was run (in a detached worktree at 6a1a72d, removed afterwards; checkout untouched)

- `NOT_CRAN=true` `test_file()` after `load_all()`: test-chf_caption.R passed 42 with 0 failed,
  0 errors and 0 skipped; test-chf_dt.R passed 75 with 0 failed, 0 errors and 0 skipped. The
  render tests ran.
- `roxygen2::roxygenise()` left the tree clean, so `man/` and `NAMESPACE` match the roxygen.
- **Where `bookdown.internal.label` is set:** in bookdown 0.47 only `common_format_config()`
  sets it. That function is called by `gitbook`, `html_document2`, `bs4_book`, `epub_book`,
  `html_chapters`, `markdown_document2` and `pdf_book`. pagedown 0.24's `html_format()`, which
  is behind `html_paged()` and every other pagedown format, builds on
  `bookdown::html_document2()`, so the paged PDF sets the option too. `rmarkdown::render()`
  restores `opts_knit` on exit, so a bookdown render cannot leak the option into a later plain
  knit in the same session.
- **Paged probe:** `bookdown::render_book(output_format = pagedown::html_paged())` of a chapter
  holding `chf_dt(caption_text =)` in chunk `crossings` and `chf_caption(label = "sites2")`.
  Output: "Table 1.1: Paged widget caption.", "Table 1.2: Standalone caption.", and each
  reference before and after resolved. So `chf_dt()`'s claim that the caption is numbered "in
  a bookdown knit (the web book or the paged PDF)" holds.
- **Label claims probe** (gitbook, en_US.UTF-8): captions labelled `été` and `a/b` were both
  numbered (1.1 and 1.2), and both `\@ref()` calls stayed literal. This matches the roxygen,
  which says such a label gets "a number no reference reaches", and the research file.

## Review of round 1's fixes

- **The doc that allowed `/`:** `chf_dt()`'s `caption_text` doc now says ASCII letters, digits
  and `-`, which is the same check `chf_caption()` makes (`chf_label_ok()`, shared).
- **The gate:** the gate is `knitr.in.progress` and (`bookdown.internal.label`, or a Quarto
  knit). That covers every bookdown-based format that reports use. A plain `html_document`,
  a vignette or a pkgdown article gets DT's caption, and a Quarto knit still reaches
  `chf_caption()`'s stop. The test "in a plain knit … caption_text is DT's caption" would go red
  under the old `knitr.in.progress`-only gate (it would see `prepended: 1`).
- **The remedy message:** the label error from `chf_dt()` now says "Rename the chunk". The test
  pins that text.
- **Does `chf_caption()` carry the same "any knit" assumption?** It writes `(#tab:)` in every
  knit, but it does not claim otherwise. Its "Limits" section says only bookdown numbers it and
  that in a plain R Markdown page the label prints as text. NEWS lists only a bad label and a
  Quarto knit as the cases that stop. Its pointer to `chf_dt()` ("which calls `chf_caption()`
  itself") is true in the bookdown context it describes, and `chf_dt()`'s own doc gives the
  non-bookdown route. No claim is wider than what the code does.

## Clean
No issues found.
