# Code-check round 3, #46 (branch diff against origin/scaffold, merge-base 2b894f9, diff at b86a1a5; HEAD a79a6e7 adds planning files only)

## Checklist read

- **code-check.md**: I read the prose of the 14 H3s under `## Mechanisms` and skipped the `|` rows. In full: A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; One fact derived twice. From earlier rounds' reading and the index: Verification that reads its own output; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently. Index only for the rest. Not read in full: 27 (the stand-alone rules, Security, and Spreadsheets and PDFs).
- **code-check-r.md**: read in full: One very long table cell hangs paged.js, and it presents as a Chrome timeout; Tests that silently do not run; A `function(...)` mock hides arguments the real callee no longer accepts; `$` on a list partial-matches, so a longer sibling key answers for a missing one. Index only for the rest. Not read in full: 122.
- **code-check-shell.md**: index only. No heading names a tool or shape this diff uses. Not read in full: 72.
- **code-check-spatial.md**: index only. Nothing in the diff is spatial. Not read in full: 94.

## The mechanism behind rounds 1 and 2

All three round-1 findings share one assumption: **what prints is what chef's own code and stylesheet say, so chef can derive the printed type from its own intent (its class, its CSS numbers, its package code) and never has to ask the cascade.**

- Round 1, finding 1: the estimate assumed chef's caption on a kable that chef's class never reached. kableExtra's inline rule still won there.
- Round 1, finding 2: the CSS assumed chef's rule would lose to a report's rule. Specificity said otherwise.
- Round 1, finding 3: the probe labelled its control from chef's code as it once was, instead of measuring it.

In "two lists" terms, the list behind `chf_kable_type()` and the docs held two competitors: kableExtra's inline caption size and a report's own rule. The real list of stylesheets that can set a `chf_kable()` table's caption and cell type in the paged PDF is longer. I enumerated it, and checked every other place the assumption reaches.

| place | verdict |
|---|---|
| kableExtra's inline `font-size: initial !important` on the caption | Removed wherever the class is added. Probed in memory: one caption, two pieces, a footnote, `col_width_min`, `font = NULL`; every table tag carries `chf-kable-paged` and no caption keeps the inline size. `format = "markdown"`/`"pipe"` gets neither the class nor the removal, and the estimate falls back to 16 px regular. The three gates agree (class regex, `chf-kable-paged` grep, CSS scope). |
| kableExtra changing the inline string | Fails loud: the paged test asserts `initial !important` is absent. |
| pagedown `default.css`, `default-page.css`, `default-fonts.css` | `html { line-height: 1.3 }` (inherited, so chef's rule beats it); `caption` sets breaks only. Clean. |
| kableExtra `lightable.css` (always attached) | Only `.lightable-*` selectors, which chef never adds. Clean. |
| **kableExtra `bootstrapTable.min.css` (attached when `kableExtra.html.bsTable` is TRUE)** | **Beats chef's cell rule. Finding below.** |
| a report's own rule on `caption` or the cells | A stated limit; accepted. |
| `chf_kable_type()` against `chf_kable.css` numbers | Tied by the CSS-parsing test. |
| `chf_kable_fit()`'s 3-line margin | Reads `chf_kable_type()$line_height`. Clean. |
| `chf_kable.js` | Reads the DOM and keys on `table.chf-kable`, which the class change leaves intact. Clean. |
| probes that load chef from the source tree | `probe_type_scale.R` is guarded. `probe_browser_fit.R`'s `lh16`/`all3` labels describe the report's body CSS, which is still applied, and it records the browser's own cell line height, so a re-run at HEAD reports HEAD truthfully. `probe_row_height.R`, `probe_tall_row_threshold.R` and `probe_caption_low.R` record measured values and hard-code no caption size. Clean. |
| NEWS, `?chf_kable`, `?chf_font`, research "Type scale" | True for the configurations tested. Not true under bsTable (below). |

## Findings

- **[severity: fragile]** inst/chf_kable/chf_kable.css:44-47 (`.chf-kable-paged th, .chf-kable-paged td { line-height: 1.3; }`), with R/chf_kable.R:360 (`chf_kable_type()`) and :566-574 (`chf_kable_height()`).

  **Trigger.** kableExtra 1.4.0's `.onLoad` sets `options(kableExtra.html.bsTable = TRUE)` when `rmarkdown::metadata$output[1]` is `bookdown::gitbook` (or ioslides, slidy, distill). That happens in a book whose `index.Rmd` front matter lists `output: bookdown::gitbook:` first and is then rendered with `output_format = pagedown::html_paged()`. `knit_print.kableExtra` then attaches `bootstrapTable.min.css` to the paged PDF.

  **What that stylesheet does.** Its `.table>tbody>tr>td{padding:8px;line-height:1.42857143}` has specificity (0,1,3), which beats chef's (0,1,1). It is also inlined after chef's stylesheet (lines 32675 and 32359 of the rendered HTML). Its `.table-condensed>…>td{padding:5px}` and `caption{padding-top:8px;padding-bottom:8px}` add padding the estimate does not count, and `.table{width:100%}` stretches the table.

  **Measured.** In Chrome's computed style on a rendered `html_paged` book (chef from this tree, `pkgload::load_all`), 9 px table text:

  | | cell line height | cell padding | caption padding |
  |---|---|---|---|
  | `output:` in `index.Rmd` | 12.857 px (1.43 × 9) | 5 px | 8 px |
  | the same formats in `_output.yml` (control) | 11.7 px (1.3 × 9) | 1 px | 0 |

  The caption's 12 px bold held in both, because the bsTable `caption` rule sets no font.

  **Why it matters.** A row is then about 10% taller plus 8 px, against a split margin of 3 lines (about 35 px at 9 px). A row the estimate keeps whole can be too tall for the page and hang `chrome_print()`, the #13 failure. Three claims rest on chef's rule winning, and each is false here:
  - NEWS and `?chf_kable`: "the table's lines are 1.3 times its type size, whatever line height the report gives its body".
  - The CSS comment: "a report's line height on the body does not reach the table".
  - The estimate reading `chf_kable_type()` as what prints.

  The stated limit names only "a report rule … on the table's cells". This rule is kableExtra's own stylesheet, switched on by where the report lists its formats.

  **Not new in effect.** The same bsTable rule beat pagedown's inherited 1.3 before this branch. What is new is this branch's claim that chef now sets the cells' line height. The print tests cannot reach the case: `render_chf_kable()`'s book has no `output:` in its front matter (A fixture that cannot reach the failure mode).

  **Reach.** 3 of the 48 local report checkouts I counted list `bookdown::gitbook` in `index.Rmd`'s YAML. 44 use `_output.yml`, which does not trigger it, because `rmarkdown::metadata` holds the front matter only.

  **Fix (choose one).**
  - Raise chef's cell rule above (0,1,3), for example `.chf-kable-paged.chf-kable-paged > tbody > tr > td` and the matching `thead`/`th` selectors. Then decide whether the 5 px and 8 px paddings need the same treatment, or need adding to the estimate.
  - Name `kableExtra.html.bsTable` / `output:` in `index.Rmd` in the Limits bullet beside `kable_styling(font_size = )`.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "A fixture that cannot reach the failure mode"

## Checks run

- In memory against the checkout (`pkgload::load_all`, `is.paged.js = TRUE`): table tags and captions for a two-piece caption with a footnote, `font = NULL` with a footnote and `col_width_min`, `col_width_min` alone, and `format = "markdown"`. All agree with the gates, as in the table above.
- Rendered two bookdown books with `pagedown::html_paged()` in the scratchpad. One lists `output:` (gitbook first) in `index.Rmd`; the other carries the same formats in `_output.yml`. In both I read Chrome's computed style for the first `td` and the caption through chromote, without printing, and grepped which stylesheets were inlined and in what order.
- `tools:::.check_package_ASCII_code(".")`: clean. No new line over 120 characters.
- No worktree was created, and no file in the checkout was changed except this one.

## Triage (session)

1. kableExtra's Bootstrap table rule (0,1,3) beats chef's cell line height (0,1,1) when
   `kableExtra.html.bsTable` is set: **real**, confirmed in kableExtra 1.4.0's `.onLoad` and
   `bootstrapTable.min.css`. Test first: the line-height print test gained a Bootstrap render
   (`kableExtra.html.bsTable = TRUE`, a fixture check that the stylesheet is in the book), which went
   red at 39 pt for four line breaks (35.1 expected). Fixed: chef's cell rule at (0,2,3), class doubled
   with the table parts named; green after. The Bootstrap cell and caption padding the estimate does
   not allow for predates the branch: filed #51, named in `?chf_kable`'s limits and the research text.
   Not inside a previous round's fix (it is Phase 2's cell rule).
