# Code-check review, round 1 (branch 63, base origin/scaffold a903a15)

## Checklist read

- **code-check.md**: every H3 under `## Mechanisms` as prose, table rows skipped (A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice). Also: An assertion that matches an interpolated value cannot see the claim around it; Documentation Staleness; Extracted PDF text carries corrupted glyphs, and a tolerant parser turns them into wrong numbers. 17 read; about 22 not read.
- **code-check-r.md**: Tests that silently do not run; Under `R CMD check`, tests run from a temp dir against the INSTALLED package; `kable()` with no `format` writes a pipe table, and `kable_styling()` rebuilds it without `table.attr`; `pagedown::chrome_print()` in a test leaves Chrome's scratch directories in `$TMPDIR`; chromote waits on a private event loop, and a throw inside a paged.js hook hangs `chrome_print()`; A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared. 6 read; about 125 not read (index lines only).
- **code-check-shell.md**: none read. The diff has no shell code. About 72 not read.
- **code-check-spatial.md**: none read. The diff has no spatial code. About 96 not read.

## What I checked, and how

- bookdown's numbering still finds the restyled captions. `bookdown:::parse_fig_labels` (bookdown 0.47) matches `^\s*<caption`, so it takes attributes. kableExtra already wrote `style=` on web captions before this branch.
- I ran `chf_caption_top()` in a detached worktree (since removed) on these inputs:
  - a web kable;
  - a kable afterwards passed through `row_spec()` and `add_header_above()` (the style survives both);
  - a caption whose text holds `style="..."` and HTML (kable escapes the text, and no attribute is added inside it);
  - a `chf_kable(scroll = TRUE)` on the web (the scroll box is built and the caption gets `caption-side: top`).
- The `escape = FALSE` cell that holds a literal `<caption>` also gets the style. That is not valid HTML anyway, so I did not raise it.
- The DT caption is above the table with `scrollX = TRUE`. DataTables reads the computed `caption-side` to decide whether the caption goes in the scroll head, and an inline `top` puts it in the head.
- `print_pdf()` is the same code moved out of `render_chf_kable()`, with no reference to `d` left in it. Its `withr::defer()` and `local_options()` now scope to the helper, which returns at the same point the old code did.
- Every package the new tests call with `::` is in Suggests: pdftools, rmarkdown, withr.

## Findings

- **[severity: fragile]** tests/testthat/test-chf_kable.R:1523-1525 — The scroll-box assertion never builds a scroll box.
  - **Why:** the `for (o in c("web", "shiny", "paged"))` loop above it leaves the last `local_mocked_bindings(chf_output = function() o)` in force for the rest of the `test_that()` block. So `chf_kable(dat, caption_text = "Cap.", scroll = TRUE)` runs under the "paged" mock. There `chf_kable()` messages "no scroll box for "Cap." in the paged PDF ... scroll = TRUE is ignored there" and sets `scroll <- FALSE`.
  - **Reproduced:** a probe of the same sequence printed that message, and `grepl("overflow-y", x)` was `FALSE`.
  - **Effect:** the comment says "In a scroll box, which wraps the table, the caption is still the table's and still on top", but the assertion only re-tests a paged table with no box. Nothing in the always-run suite exercises `chf_caption_top()` followed by `kableExtra::scroll_box()`. The only coverage of that order is the Bootstrap 5 render test, which skips wherever Chrome is missing. The test also leaks an unasserted message into the test output.
  - **Production is fine:** on the web the scroll box is built and the caption carries the style.
  - **Fix:** re-mock `chf_output` to "web" (or "shiny") before the pipe and scroll lines.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"
