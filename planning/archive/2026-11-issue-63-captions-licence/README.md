## Outcome

Backlog move 5 (#63): captions read above their tables, on one line, on any page (#60, #62), and the bundled PSCIS table carries no licence claim (#58). Exploration found that chef's stylesheet joins a document only through `knitr::knit_meta_add()` inside `chf_kable()` during a knit, so the issues' proposed stylesheet rules would never reach a Shiny app or a page with only `chf_dt()` or `chf_caption()`. At the gate the owner chose inline styles: `caption-side: top` on every caption `chf_kable()` writes (`chf_caption_top()`) and on the caption `chf_dt()` hands DT outside bookdown, and `width: 100%` on `chf_caption()`'s rowless table. Accepted cost: a report's own `caption-side` rule cannot move these captions. A Bootstrap 5 page printed with Chrome checks all three by the printed words' positions (the Plan review's point: presence alone could pass with a clipped caption still written into the PDF). The Get started article's interim rule is gone. The licence sentence left `inst/testdata/README.md` and three source copies.

## Measurement

- Full suite on the final tree: 158 tests, 0 failed, 0 errors, 1 skip, 685 expectations (19:52 UTC, 2026-11-22).
- Bootstrap 5 render test: 6 expectations, 0 failed on the branch. With each fix reverted in a scratch worktree, failures were 2 (`chf_caption_top()` call), 1 (DT caption style) and 1 (`chf_caption()` width). The test's first version failed all three parts on the unfixed code.
- Phone width (390 px, chromote) on a local pkgdown build of the article: both captions sit above their tables and are whole. The installed vignette centres a `chf_kable()` caption across a table wider than the screen; that predates this branch.
- `/code-check branch`: 3 rounds, ended clean. Round 1 found a test whose loop left a paged mock in force, so its scroll-box assertion built no box. The fixed test fails 8 of 15 expectations with `chf_caption_top()` made a no-op. No round found a defect inside a fix (`review-verdict.md`).
- A first probe of the render test found nothing for the caption's first word, because outside bookdown the label prints joined to it (`(#tab:note)Notecap`). The probe was wrong, not the code.

## Owed

- Close #60, #62, #58 and #63 by hand after the merge. Closing keywords do nothing on `scaffold`.

Closed by: PR (into `scaffold`), opened from branch `63-backlog-move-5-captions-that-read-on-any`
