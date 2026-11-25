# code-check round 2 (#26), branch diff against origin/scaffold at 6422a04

## Checklist read

- `code-check-r.md`: read "Tests that silently do not run", "testthat counts an uncaught error under `error`, not `failed`", "A `skip_if_not()` skips only its own `test_that()` block", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "One very long table cell hangs paged.js, and it presents as a Chrome timeout", "`\<` and `\>` are word boundaries in R's default regex, not escaped `<` and `>`", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared", "A `function(...)` mock hides arguments the real callee no longer accepts". 8 read, 114 not read.
- `code-check-shell.md`: read "In a Perl replacement, `$1` followed by a digit is a different group" (it covers Perl's `$1`, not R's `\\1`; the replacement `\\1<span>\\3</span>\\4` has no digit after a backreference). 1 read, 71 not read.
- `code-check-spatial.md`: nothing in the diff uses its tools. 0 read, 94 not read.
- `code-check.md`: read the prose of all 14 H3s under `## Mechanisms` (table rows skipped). 14 read, 24 not read.

## What was checked, and held

- The fix in 6422a04 (spaces inside the span), run end to end: every one of the probe's 51 cells
  (37 candidates, 14 controls) written by the current `chf_kable()` and read by pandoc 3.9.0.2
  (`markdown+autolink_bare_uris+tex_math_single_backslash`, the reader html_paged uses). All 51 stayed
  text, each row kept both cells, and the paragraph after the table stayed where it was. Each
  printed as written, except `- *a* b` (italics) and `1. x -- y` (en dash), which are meant to render.
  The committed probe measured the earlier form (spaces outside the span), so this confirms the research claim holds for the
  form that shipped.
- kableExtra 1.4.0 functions applied after `chf_kable()`, then read by pandoc: `column_spec(link =)`,
  `link =` with `color =`, `tooltip =`, `image =`, `add_indent()`, `collapse_rows()`, `pack_rows()`,
  `row_spec(0, ...)` and `footnote()`. None made a list or line block, and none duplicated or dropped text. Every
  kableExtra internal that edits a cell's children or text (`column_spec_html_cell`,
  `add_indent_html`, `collapse_rows_html`, `remove_column_html`, `row_spec_html`,
  `read_table_data_from_xml`) reads `xml_text()` or sets attributes, so the span is transparent
  to them. The one exception is below.
- The regex: `<t([hd])\b` excludes `<thead>`/`<tfoot>`/`<tr>`. The lazy body stops at the cell's own
  closing tag of the same type. The tempered `<table` token leaves an outer cell holding a table
  unwrapped. A wrapped cell does not start with a marker any more, so a second pass would not wrap it again. A 1 MB cell starting with `- ` matched in 0.2 s with no PCRE warning.
  A footnote row is added after the escape and starts with `<sup>`.
- The width estimate reads `xml_text()` of th/td, and its column count reads element siblings,
  so the span changes neither. `chf_kable_fit()`'s `<table` regexes do not touch cells.
- Test packages are all declared (`tools:::.check_packages_used_in_tests` returned nothing). The
  link test fails on the pre-fix form, because the text appears twice. The render tests go through
  pandoc, the real consumer.

## Findings

- **[severity: bug]** R/chf_kable.R:323-340 (`chf_pandoc_escape()`), with roxygen at 39-40. `kableExtra::header_separate()` applied after `chf_kable()` reads each header cell as markup, `trimws(as.character(xml2::xml_contents(th)))`, and splits that string with `sep`. It does not split the text. A wrapped header cell's only child is now `<span> 1. Site </span>`, so the default `sep = "[^[:alnum:]]+"` splits the tag itself. Measured, kableExtra 1.4.0, `chf_kable(data.frame(a = 1, b = 2), col.names = c("1. Site", "Count total")) |> kableExtra::header_separate()`: the header grows to six rows, two of which print the word `span`, and `1` appears twice. The same call on the unescaped kable gives the intended two rows, `1` / `Site`. With an explicit `sep = "_"` and the header `- a_b`, the top label prints a literal `<span> - a` (add_header_above escapes it). An ordinary use of a kableExtra function now prints chef's markup, on exactly the header cells the roxygen says "print as written". Unmarked headers are unaffected. If header cells must stay wrapped, the roxygen needs `header_separate()` named beside the `add_header_above()` limit. The other option is to leave th cells unwrapped, which reverts the header half of the fix.
  - **Rule:** none

## Triage (session)

- header_separate() on a wrapped header: reproduced (six header rows). Not inside round 1's fix:
  a header wrapped with its spaces outside the span breaks the same way. Documented as a limit in
  the roxygen and research note; header cells stay wrapped, since unwrapped they print as lists.
