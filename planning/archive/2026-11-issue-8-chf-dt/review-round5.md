# Code-check round 5 (#8)

Reviewed 2026-11-13 against `branch5.diff` (branch `8-chf-dt-the-interactive-table-on-dt-repla`
vs merge-base with `origin/scaffold`, HEAD `6ca1bfb`). R 4.5.2, DT 0.34.0 (bundles DataTables
1.13.6, FixedColumns 4.3.0, Buttons with `jszip.min.js`). The roxygen regeneration ran in a
detached scratch worktree of HEAD, removed afterwards. The checkout was not edited apart from
this file.

## Checklist read

- `code-check.md`: the prose of all 14 Mechanisms H3s (A guard that fails toward pass; A fixture
  that cannot reach the failure mode; A proxy is not the property; Verification that reads its own
  output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that
  share a harness; Restore the bug and prove the guard fires; A shared working tree, and what
  generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three
  different things; The probe is broken before the world is; Written data outlives the fix;
  Serialization loses meaning silently; One fact derived twice). 24 of 38 headings not read (the
  stand-alone, security and spreadsheet rules: their index lines do not touch this diff).
- `code-check-r.md`: A library call that dispatches on a global option is not a pure function;
  Verify a float-formatting fix in its consumer, not through `as.numeric()`; One very long table
  cell hangs paged.js, and it presents as a Chrome timeout. 118 of 121 not read (rounds 1-4 read
  the testthat and R CMD check rules; this round's commit is roxygen only).
- `code-check-shell.md`: index only; 71 of 71 not read (no shell in the diff).
- `code-check-spatial.md`: index only; 94 of 94 not read (no spatial code).

## Every behaviour claim about chf_dt(), by output

Sources: R/chf_dt.R roxygen (and man/chf_dt.Rd), NEWS.md, research/table-engine.md.
W = web book (client-side), S = Shiny, P = paged PDF.

| # | Claim | Verdict |
|---|---|---|
| 1 | Takes `my_dt_table()`'s arguments by name and in order; an existing call works unchanged except `style_input` | Holds: formals 1-5 match `my_dt_table()` (ng_reporting.R:19-25); `style_input` errors, accepted (#17). |
| 2 | "The table it builds is `my_dt_table()`'s" / research: `identical()` on the calls the reports make | Holds. The initComplete string is byte-for-byte the glue template's (`paste()` inside `JS()` drops the glue class). Default `chf_font()` = 11 gives `"11px"`, `my_dt_table()`'s default. Checked the reports' call sites by org code search: the ones passing a size pass strings (`font_size = '12px'`); the `font_size = font` calls go to kableExtra, not `my_dt_table()`. |
| 3 | A filter box above each column | Holds W/S (`filter = "top"`). |
| 4 | Excel and CSV buttons export the rows the filters leave | Holds W, and S with `server = FALSE` (Buttons export `rows({search: "applied"})` held by the browser). With `server = TRUE` it does not, and the new wording says so. |
| 5 | First `cols_freeze_left` columns frozen; `0` freezes none | Holds: FixedColumns 4.3.0 maps `leftColumns` to `left` (`leftColumns===F||(this.c.left=this.c.leftColumns)`), so 0 freezes none rather than falling back to its default of 1. |
| 6 | Columns the reader can drag into another order | Holds (`colReorder = TRUE`, ColReorder loaded). |
| 7 | A choice of 5, 10, 25 or 50 rows a page, or all | Holds; `l` is in `dom`. (Cosmetic, not a finding: DataTables 1.13.6 sets the menu with `.val(_iDisplayLength)`, so the example's `page_length = 20`, not in the menu, shows a blank menu. Same in `my_dt_table()`.) |
| 8 | No row names | Holds (`rownames = FALSE`). |
| 9 | Type size from `chf_font()`, set once for `chf_dt()` and `chf_kable()`; NEWS "one option sets it for both tables" | Holds per output: `chef.font_web` sets both on W and S (chf_output() "shiny" falls to the web size); both read the number as pixels. |
| 10 | DT's own `caption` is not numbered by bookdown | Accepted (#9). |
| 11 | Shiny: `DT::renderDT(chf_dt(dat), server = FALSE)`; with the default `server = TRUE` the browser holds one page, so buttons export only the page on screen | Holds. `args(DT::renderDT)` in 0.34.0 is `(expr, server = TRUE, ...)`; a widget is a valid `expr`; DT's own code points crosstalk/Select at `server = FALSE` for the same client-side reason. When the reader picks "All" the page on screen is every row, which the wording still covers. |
| 12 | P: prints only its first page of rows; use `chf_kable()` via `chf_output()` | Accepted as stated (not measured here); `chf_output()` returns `"paged"` for paged.js knits. |
| 13 | `options`, `filter`, `class`, `extensions`, `rownames` in `...` stop with an error | Holds: each is matched twice in the `DT::datatable()` call ("formal argument matched by multiple actual arguments"). |
| 14 | `font_size`: a number as pixels, a string as a CSS length | Holds; `sprintf("%.15g")` fix from round 1 in place. |
| 15 | Returns a `datatables` HTML widget that prints in a knit | Holds. |

## The last commit's wording

Accurate as written. `man/chf_dt.Rd` matches a fresh `roxygen2::roxygenise()` of HEAD (no
diff in the scratch worktree) and `tools::checkRd()` reports nothing.

## Clean

No issues found.
