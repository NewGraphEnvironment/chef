## Outcome

Backlog move 4: a report that still calls `fpr_kable()`, `my_dt_table()` or `my_tab_caption()` can run through chef unchanged, with a one-time warning naming the new function. chef went public in move 9, so the forwarders could be proposed in the two public repos that hold the old helpers. No code changed in chef: the work was two issues filed there, each with a forwarder that was run before it was written down. [fpr#143](https://github.com/NewGraphEnvironment/fpr/issues/143) forwards `fpr_kable()` to `chef::chf_kable()` (with `Imports` and `Remotes`, `font` and `scroll` passed only as the caller gave them, fpr's own table functions moving too); [staticimports#23](https://github.com/NewGraphEnvironment/staticimports/issues/23) forwards `my_dt_table()` to `chef::chf_lt()` and `my_tab_caption()` to `chef::chf_caption()`. chef issues #15, #17 and #56 were edited to point at them, and this PR closes all three. The one chef file edited is a sentence in `research/table-functions.md` that said the move closes fpr#96 and fpr#129, which the filed issue does not claim.

What was learned: two plan decisions were wrong and were corrected by probing. A repeated `booktabs = TRUE` does not error (`knitr::kable()` takes it in `...`), only a repeated `scroll` does; and chef's indented `<caption>` is numbered and cross-referenced by bookdown in `html_document2`, gitbook and paged output, so `my_tab_caption()` needs no special snippet. chef 0.4.0 was released mid-review (the default caption tip removed), so the filed text names the version each result came from. `lt::lt_html()` takes column names, not a tidyselect formula.

## Measurement

Probes ran against chef 0.3.1 and again on 0.4.0 (lt 0.5.32, bookdown 0.48, pagedown 0.25, rlang 1.3.0). The `chf_kable()` call shapes of `fpr_kable()`, every translation in the `my_dt_table()` forwarder, the caption forwarder in three bookdown formats, the warn-once mechanism (one warning per chapter under `new_session: yes`) and the dependency resolution (`Imports` plus `Remotes` resolved chef and, through chef's own `Remotes:`, lt) all behaved as the filed issues state. A browser check showed `lt_html()` cells drawing as links, and the CSV download of such a column carrying the cell's HTML, tags included, where the DT table's carried the link text: this changes what staticimports#16 saw.

A search of `.Rmd`, `.R` and `.qmd` files in the local repos that call the helpers found 80 `my_dt_table()` call sites in 48 files (29 with `escape = FALSE`, 67 with `cols_freeze_left`, 38 with `page_length`, none with `col_align`, one piped into a `DT::` function) and 72 `my_tab_caption()` call sites in 34 files, none with a label outside ASCII letters, digits and `-`. Three earlier figures were wrong and corrected by the review: the first scan counted chef's own checkouts and a duplicate worktree (104 and 79 calls), then commented-out lines (92 and 73). The counts still include calls in `eval = FALSE` chunks and in four identical copies of one script, and the filed issues say so.

## Evidence

The probes are in the session's scratch directory, not committed; `findings.md` records each result. `/code-check branch` ran four rounds with an enumeration closing it (`review-round1.md` to `review-round4.md`, `review-verdict.md`).

Closed by: the pull request for branch 56-backlog-move-4-forwarders-from-fpr-and-s
