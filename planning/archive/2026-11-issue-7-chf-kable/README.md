## Outcome

Added `chf_kable()`, the print table on kableExtra, and `chf_font()`. `chf_kable()` takes
`fpr_kable()`'s arguments, by name and in order. It changes three of `fpr_kable()`'s defaults:

- **No scroll box in the paged PDF.** An explicit `scroll = TRUE` there is ignored with a
  message, the owner's choice at the gate.
- **Rows kept whole.** A stylesheet scoped to `.chf-kable tr` joins the knit.
- **Type size per output.** It comes from `chf_font()`, which reads `chef.font_paged` or
  `chef.font_web` and falls back to the reports' 9 and 11.

The plan review overturned two gate decisions:

- **`label = NA` never numbered anything.** `fpr_kable()`'s caption is numbered only because,
  with no `format`, `kable()` writes a pipe table and `kable_styling()` rebuilds it with the
  chunk label. That rebuild also drops `table.attr`, so the scoped class never reached the
  page.
- **An id count cannot see split rows.** #1's runs without the rule printed every id.

So the table is now HTML with the chunk label, and the render test counts split rows too.

A first tall-row probe hung even with no long text. It kept the raw column names, which made
the table too wide: a broken probe, not a finding. Rerun with the names a report prints, it
showed the rule is needed, and that it hangs `chrome_print()` once a row is too tall to keep
whole (#13). The List of Tables limit carried over from fpr#71 is #12.

The branch was cut from `scaffold`, the integration branch.

## Measurement

- **120-row table** (`inst/testdata/pscis_assessments.csv`, the table #1 measured),
  `bookdown::render_book` with `pagedown::html_paged`, letter page, 30 mm margins, 9 px:
  - 0 ids missing, 0 rows split, caption numbered, both cross-references resolved.
  - With the stylesheet dropped: 0 ids missing and **9 rows split**. The split count is what
    turns red.
  - With `fpr_kable()`'s scroll rule: ids missing.
- **Tall row** (`research/table-engine/probe_tall_row.R`, `results_tall_row.csv`), 20 rows,
  row 5's comment set to the 1,495-character comment repeated:

  | row 5's comment | without the rule | with the rule |
  |---|---|---|
  | 1,506 characters | prints, but row 5's id is missing | row 5's id printed |
  | 3,002 characters | prints | `chrome_print()` times out at 90 s |
  | 8,986 characters | prints | `chrome_print()` times out at 90 s |

  The research file's revision and "Limits" section carry it:
  [`research/table-engine.md`](../../../research/table-engine.md).
- **Final tree** (knitr 1.52, kableExtra 1.4.0, pagedown 0.24, bookdown 0.47):
  - Tests: 85 pass and 1 skip (the tall row, #13), under `devtools::test()` and under R CMD
    check against the installed package.
  - `devtools::check()`: 0 errors, 0 warnings, 1 note. The note, "No news entries found", was
    there before the branch.
- **Review:** a Plan review, then three code-check rounds:
  - Round 1: a NULL caption stopped the paged message.
  - Round 2: Clean, with a note on `data-class`, fixed.
  - Round 3: the mechanism, and a 19-place enumeration. Three edges were found in values
    `chf_kable()` inspects; all are fixed and probed shape by shape against `fpr_kable()`.

## Evidence

`research/table-engine/results_tall_row.csv`. `review-plan.md` and `review-round*.md` in this
directory.

## Owed

- When chef is public, file fpr's forwarder issue. `fpr_kable()` would warn once and call `chef::chf_kable()`. The issue closes fpr#96 and fpr#129, and moves fpr#71 to chef. It is #7's fourth "Done when" box, which stays open until then.
- Close #7 by hand after the merge into `scaffold`, because closing keywords act only on the default branch. #6 is still open for the same reason.

Update 2026-11-13, after the merge (PR #14, `8b1636f`): #7 is closed by hand, and the forwarder moved to its own issue, #15, which waits for chef to go public.

Closed by: PR into `scaffold` (branch `7-chf-kable-the-print-table-on-kableextra`)
