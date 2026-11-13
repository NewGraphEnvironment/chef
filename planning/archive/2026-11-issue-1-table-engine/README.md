## Outcome

One long, wide table (120 public PSCIS assessments, 13 columns, comments of up to 1,495
characters) was rendered through gt, flextable and kableExtra to the pagedown PDF and the web
book, with `fpr_kable()` as the control and DT on the web. kableExtra is the engine: it alone
printed the full table with every row, readable cells, the header on every page and a numbered,
cross-referenced caption. chef must never put a scroll box in print, must keep rows whole, and
must keep a table no wider than the text block. `chf_kable()`, `chf_dt()` and `chf_caption()`
are proposed, for the user to settle. The verdict is kept in
[`research/table-engine.md`](../../../research/table-engine.md).

The wrong turns are part of the record. The first table carried an 88-character URL, whose
path named a project; code-check round 1 found it. The branch was unpushed, so its commits were
rebuilt on a table without URL comments and every run was repeated. The checker went through
several versions before its split-row count and its handling of wrapped ids matched the page
images; one version, which joined wrapped id pieces, hid a lost row and was removed. Four
review rounds found 24 defects, most of them claims that held for a narrower set of runs than
the sentence named. Round 4's enumeration of about 95 claims ended the loop.

## Measurement

- `fpr_kable()` as shipped prints 10 of 120 rows in the PDF: its scroll box clips the rest.
- 9 pt × 13 columns hangs `chrome_print()` past 120 s in kableExtra and flextable, with no
  word longer than 19 characters. It prints at 9 pt × 9 columns, at 6.75 pt × 13, or with
  `overflow-wrap: anywhere` (which breaks ids mid-word). Inferred cause: the table's
  narrowest layout exceeds the text block; one gt run does not fit that inference.
- Split rows lose cells. In 5 of 8 readable kableExtra/`fpr_kable` runs that split rows, at
  least one id is absent from the PDF. `tr { break-inside: avoid; }` gives 0 split and 0
  missing in kableExtra. flextable lost row 197446 under the same rule.
- gt prints at most two pages of rows, whatever the setting. The List of Tables is empty for
  every engine. Clean prints take 3–6 s; the control print takes 2.8–3.3 s.

## Evidence

`research/table-engine/results.csv`, `research/table-engine/checks.csv` and
`research/table-engine/out/*.pdf` (runs 2026-11-12T19:59Z–20:37Z).

## Owed

- Once the user agrees the names, file one chef issue per function (issue-per-function)
- `scaffold → main` PR, when the scaffold branch's first work is complete

Closed by: the PR from `1-pick-the-table-engine-render-one-long-ta` into `scaffold`
