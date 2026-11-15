# Code-check round 4 (#18): `styled()` OutDec pin around `kable_styling()`

Reviewed `git diff fb0527c...HEAD -- R tests` at f0aa33b, kableExtra 1.4.0, R from the
machine's default `Rscript`. All probes ran in a scratch session with
`pkgload::load_all()` (read only); no file in the repo was edited except this one.

## Checklist read

- **code-check-r.md:** read 7 headings in full: "`on.exit()` at a script's top level never
  fires", "Tests that silently do not run", "A library call that dispatches on a global
  option is not a pure function", "Verify a float-formatting fix in its consumer, not through
  `as.numeric()`", "A `function(...)` mock hides arguments the real callee no longer
  accepts", "`tryCatch()` nests its handlers, so a `stop()` in one is caught by a later
  one", "A `skip_if_not()` skips only its own `test_that()` block". Not read: the rest
  (about 110), which name tools this diff does not use.
- **code-check-shell.md:** read 0; nothing in the diff is shell. Not read: all.
- **code-check-spatial.md:** read 0; nothing in the diff is spatial. Not read: all.
- **code-check.md:** read the prose of all the `## Mechanisms` H3s ("A guard that fails
  toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the
  property", "Verification that reads its own output", "A guard's scope, escape hatches,
  and remedies", "A fix lands in one of two callers that share a harness", "Restore the bug
  and prove the guard fires", "A shared working tree, and what generators leave in it", and
  skimmed the rest), skipping table rows. Not read: the stand-alone rules, Security, and
  Spreadsheets/PDFs sections, which do not apply.

## Verdict

Clean. No finding that causes a failure, a security problem or data loss.

One note on the same mechanism, which is **not** a finding under the repo's rule (broken on
base fb0527c too, and not made worse): see "Assumption the mechanism makes" below,
`scipen`.

## Assumption the mechanism makes

`styled()` assumes that **OutDec is the only session option that changes how kableExtra
writes the size**. For `paste0()` on a double (`as.character()`), that is not quite true:
`digits` has no effect (`as.character()` uses 15 significant digits), but `scipen` does.
Measured at HEAD:

| `options(scipen =)` | HTML, `font = 10.5` | HTML, `font = 9` | `format = "latex"`, `font = 10.5` |
|---|---|---|---|
| 0  | `font-size: 10.5px;` | `font-size: 9px;` | `\fontsize{10.5}{12.5}` |
| -1 | `font-size: 10.5px;` | `font-size: 9px;` | `\fontsize{10.5}{12.5}` |
| -5 | `font-size: 1.05e+01px;` | `font-size: 9e+00px;` | `\fontsize{1.05e+01}{1.25e+01}` |

The HTML forms are still valid CSS (CSS Syntax 3 numbers take an exponent), so the
documented output, HTML, is unaffected; the LaTeX form is broken, but only for a caller who
both passes `format = "latex"` and runs a negative `scipen`. Base fb0527c behaves the same
way. code-check-r.md "A library call that dispatches on a global option is not a pure
function" prescribes pinning `options(OutDec = ".", scipen = 0, digits = 7)` together; if
the author wants the pin to match that rule, `options(OutDec = ".", scipen = 0)` in
`styled()` closes it at no cost (`digits` does not reach `paste0()`). Also note the first
new test sets `digits = 1`, which cannot reach the defect: it is harmless but proves
nothing about `digits`.

## Enumeration

### (1) What is evaluated while OutDec is "."

`styled(kableExtra::kable_styling(out, ..., font_size = font))`: the whole call is the
promise `x`, forced on `styled()`'s last line after `options(OutDec = ".")`.

| # | Item evaluated under "." | What it formats with OutDec | Verdict |
|---|---|---|---|
| 1 | `out` | Nothing. It is the local variable already assigned by `out <- html_kable(...)` on the line before, so `knitr::kable()` wrote every cell in the caller's OutDec before the pin. | Right. Measured: `10,5` and `2,25` present in every format below. |
| 2 | `font` default, `chf_font()` | Returns `getOption("chef.font_paged"/"chef.font_web")`, a number; formats nothing. Calls `chf_output()`, which reads knitr state only. | Right. `options(chef.font_web = 10.5)` with OutDec "," gives `font-size: 10.5px;`. |
| 3 | `font` given by the caller as an expression (e.g. `paste0(10.5, "px")`) | The caller's expression now runs under "."; gives `"10.5px"` where base gave `"10,5px"`. | Right: `font` only ever reaches CSS or LaTeX, both of which want ".". Not a regression. |
| 4 | Loading kableExtra's namespace, if `kableExtra::` is the first touch | `.onLoad` sets `kableExtra.html.bsTable` / `kableExtra.knit_print.dependency` and may call `use_latex_packages()`; none reads OutDec. | No effect. |
| 5 | `kable_styling()` itself | `getOption()` reads, `match.arg()`; formats no number. | No effect. |
| 6 | HTML path: `extract_latex_from_kable()` | `paste0("latex", digest(block))`: a hash string. | No effect. |
| 7 | HTML path: `read_kable_as_xml()` / `as_kable_xml()` | `xml2::read_html()` and `as.character()` of nodes: C-level serialisation of existing text. Cells are not re-formatted. | No effect on cells. |
| 8 | HTML path: `htmlTable_styling()` size | `paste0(font_size, "px")` then `paste0("font-size: ", ...)`. | **This is the target**: "." is what CSS needs. Measured `font-size: 10.5px;` under OutDec ",". |
| 9 | HTML path: caption style, position, `fixed_thead` | Literal strings. | No effect. |
| 10 | HTML path: `replace_latex_in_kable()` | `str_replace_all()` of stored text. | No effect. |
| 11 | LaTeX path (`format = "latex"`): `solve_enc()` | `base::format()` on a **character** string (OutDec applies only to numbers). | No effect on cells. |
| 12 | LaTeX path: `magic_mirror()`, `styling_latex_full_width()` (`full_width = TRUE` from chef), `styling_latex_position()` | Parse and rewrite existing LaTeX; column specs are literal strings. | No effect on cells. |
| 13 | LaTeX path: `styling_latex_font_size()` | `row_height <- font_size + 2`, then `paste0("\\fontsize{", font_size, "}{", row_height, "}")`. | Right: "." is valid TeX. Measured `\fontsize{10.5}{12.5}`. |
| 14 | pipe/markdown, outside a knit: `md_table_parser()` then `kbl()` → HTML | Splits the pipe text into a **character** matrix with `line_separator()`, then `kbl()` → `knitr::kable()` on character cells: no numeric reformat. | Right. Measured: cells `10,5`, `2,25` kept; size `10.5px`. |
| 15 | pipe/markdown in an HTML knit (`rmarkdown.pandoc.to = "html"`) | Same as 14. | Right. Measured as 14. |
| 16 | pipe/markdown in a LaTeX knit | Same parse; `kbl()` picks `"latex"`, `use_latex_packages()` adds knit meta (no options), then 11–13. | Right. Measured: cells `10,5`, `2,25` kept; `\fontsize{10.5}{12.5}`. |
| 17 | `format = "latex"` inside a LaTeX knit | 11–13. | Right. Measured as 16. |
| 18 | simple / rst / jira / org | `kable_styling()` issues `warning("Please specify format ...")` and returns `kable_input` unchanged. The warning's text has no number. A calling handler (knitr/evaluate, a caller's `withCallingHandlers`) sees OutDec "." while it runs. | Harmless: the condition carries no number and the table is returned as written. Measured: cells kept, OutDec back to "," afterwards. These formats are outside chf_kable()'s documented contract (always HTML) anyway. |

Cell content is never re-formatted inside `kable_styling()` on any path, including
`md_table_parser()`'s rebuild (it reparses the already-written text as strings).

### (2) What runs after `styled()`, in the caller's OutDec

| Item | Writes the size? | Verdict |
|---|---|---|
| `kableExtra::footnote()` (`footnote`, `footnote_html`, `footnote_latex`) | No; source contains neither `font_size` nor `fontsize`. Symbols are marks, numbering is integer. | Not reached by this issue. |
| `kableExtra::column_spec()` | No `font_size` use; `width_min` is the caller's string. | Not reached. |
| `kableExtra::scroll_box()` | No `font_size` use; `width = "100%"`, height is the caller's string. | Not reached. |
| `knitr::knit_meta_add(chf_kable_dependency())` | `getNamespaceVersion()` string. | Not reached. |
| Print path (`knit_print.kableExtra`, `print.kableExtra`) | No `font_size` use; emits the stored HTML. | Measured: `knit_print()` output still carries `10.5px` under OutDec ",". |

Every kableExtra function that writes a size (`row_spec*`, `cell_spec*`, `text_spec`,
`add_header_above`, `spec_font_size`, `xml_cell_style`, `latex_new_row_builder`) is one
chf_kable() does not call.

### (3) Restore

`old <- options(OutDec = ".")` returns `list(OutDec = <caller's>)`; `on.exit(options(old))`
is registered in `styled()`'s frame (a function, not top level) before `x` is forced, and it
is the only `on.exit` there.

| Exit | Verdict |
|---|---|
| Normal return | Restored. Measured for every format in (1). |
| Error inside `kable_styling()` | Restored. The new test mocks `kable_styling` to `stop()`; also reasoned from `on.exit` semantics. |
| Error while forcing a caller's `font` expression | Restored: the promise is forced inside `kable_styling()`, inside `styled()`. |
| Warning converted to error (`options(warn = 2)`, simple format) | Restored. Measured: `try()` returns `try-error`, OutDec is "," after. |
| Warning muffled by a caller's calling handler | Restored; the handler itself runs under "." (row 18). |
| Interrupt | `on.exit` runs on an interrupt unwind. |
| Options set by kableExtra itself | kableExtra 1.4.0 touches `options()` only in `.onLoad`, `auto_set_format()` and `write_utf8()`, none of them OutDec, and `kable_styling()` calls none but possibly `.onLoad`. `options(old)` resets only OutDec, so kableExtra's own settings persist as kableExtra intends. |

### Tests

- `local_mocked_bindings(kable_styling = ..., .package = "kableExtra")` reaches the
  `kableExtra::kable_styling` call (namespace binding); the caller reports the no-on.exit
  mutant turning it red.
- `expect_match(..., info = fmt)`: `expect_match()` takes `info`, unlike `expect_gt()`.
- The LaTeX-knit test sets `rmarkdown.pandoc.to` and restores it with `withr::defer()`,
  so a failure inside the loop still restores it. `use_latex_packages()` adds entries to
  knitr's session-wide knit meta during the test; outside a knit nothing reads them.
