# Code-check round 2: branch 63-backlog-move-5-captions-that-read-on-any (base origin/scaffold a903a15, head 37cca85)

## Checklist read

- **code-check.md**: the prose of all 14 H3s under `## Mechanisms`, table rows skipped (A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently and One fact derived twice by index line). 24 headings under the other sections not read in full; their index lines name nothing this diff uses.
- **code-check-r.md**: read in full: Tests that silently do not run; testthat counts an uncaught error under `error`, not `failed`; A `skip_if_not()` skips only its own `test_that()` block; Under `R CMD check`, tests run from a temp dir against the INSTALLED package; A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared; `\<` and `\>` are word boundaries in R's default regex; `tempfile()` lives in the session tempdir; A `function(...)` mock hides arguments the real callee no longer accepts; testthat's failure snapshots land in `tests/`. The `expect_gt()` `info` rule checked from its index line (the diff passes `info =` only to `expect_true()`, which takes it). 120 others not read.
- **code-check-shell.md**: 0 read, 73 not; the diff has no shell.
- **code-check-spatial.md**: 0 read, 96 not; the diff has no spatial code.

## What was checked

- The round 1 fix (37cca85): after the loop the test re-mocks `chf_output()` as "web", so `scroll = TRUE` now builds the box (`has_scroll_box()` asserted) and the caption assertion reads a scrolled table. The pipe-format line now runs under "web" too; its expectation holds either way, since a rebuilt pipe kable lacks chef's class and keeps kableExtra's style in every output. Repeated `local_mocked_bindings()` calls in one block unwind in LIFO order back to the original. Correct.
- `chf_caption_top()`: the two `gsub()`s run in the order that keeps them disjoint (the second's lookahead sees the style the first added), so no caption gets two `style` attributes. It runs after `chf_kable_paged_type()`, which matches kableExtra's style exactly, and after `chf_kable_fit()`, so the height estimate never reads the new style. `chf_kable_height()` picks the caption type by class, not by style. Probed in a detached worktree: a `<caption>` inside an `escape = FALSE` cell, caption text holding `style="a"`, `caption_text = ""` and `NA`, `footnote_text`, a caller's `table.attr` style, and `row_spec()` afterwards. Each gives one caption with `caption-side: top;` first, or none where kable writes none. The cell case also gains the style, which is harmless.
- No other code in R/, inst/chf_kable/chf_kable.css or chf_kable.js matches a literal `<caption>`. The CSS sets no `caption-side`.
- `chf_dt()`: DataTables reads each caption's computed `caption-side` at init and, with `scrollX`, moves a `top` caption into the header table, so the inline style is what the Bootstrap 5 test measures. A caller's own `caption =` is left untouched, as the docs say.
- The vignette's removed CSS: pkgdown renders articles through its own format, which sets no `bookdown.internal.label`, so `chf_dt()` there writes DT's own caption, now inline on top. The vignette passes no `caption =` of its own.
- `print_pdf()` extraction: references no variable from the caller. Its `withr::defer()` and `local_options()` now unwind at `print_pdf()`'s exit, which is the same moment as before.
- `render_bs5_page()` and the Bootstrap 5 test: `at()` returns `NA` when a word is missing, and `expect_lt()`/`expect_identical()` fail on `NA`, so a clipped or absent caption reads red, not green. `197380` is the first row's id. bslib comes through rmarkdown's Imports, and `pdftools` is in Suggests.
- Issue numbers the branch adds (#60, #62, #63) resolve to this work.
- `devtools::test(filter = "chf_caption|chf_dt")` in the worktree: 36 blocks, 0 failed, 0 errors. The worktree was removed afterwards.

## Clean
No issues found.
