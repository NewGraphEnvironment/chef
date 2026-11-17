# Code check, round 1 (#26)

Diff: `origin/scaffold...a3f33d1` (merge-base 9fd9b82). Probes run in a detached scratch worktree
at HEAD, since removed; the repo tree was not touched.

## Checklist read

- `code-check-r.md`: read "Tests that silently do not run"; "testthat counts an uncaught error
  under `error`, not `failed`"; "A `skip_if_not()` skips only its own `test_that()` block";
  "`expect_gt()` and friends take no `info` argument"; "`\<` and `\>` are word boundaries in R's
  default regex, not escaped `<` and `>`"; "One very long table cell hangs paged.js, and it
  presents as a Chrome timeout"; "Under `R CMD check`, tests run from a temp dir against the
  INSTALLED package"; "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check`
  if `pkg` is undeclared"; "`sub()` takes one replacement, not one per element"; "A replacement
  function on an `xml_missing` node is a silent no-op". 10 read, 112 not read.
- `code-check-shell.md`: none apply (the diff has no shell). 0 read, 72 not read.
- `code-check-spatial.md`: none apply. 0 read, 94 not read.
- `code-check.md`: read every H3 under `## Mechanisms` (14 sections, prose without the table
  rows). 14 read, 24 not read.

## What was probed

- Restored the defect (the `chf_pandoc_escape()` call replaced by `out <- out`) and ran
  `test-chf_kable.R` with `NOT_CRAN=true`, counting `failed > 0 | error`: 0 failures at HEAD,
  7 blocks fail with the escape removed (both render tests among them). Removed the nested-table
  lookahead: the "cell that holds a table" test's premise flips (a span appears). Guards fire.
- 26 more block-level openers knit through `pagedown::html_paged` via `chf_kable()`
  (```` ``` ````, `~~~`, `---`, `___`, `: def`, `$$`, `% title`, `## Heading`, `#`,
  `    indented`, `=====`, `@ one`, tabs after markers, `IV.`/`C.`, ...): none became a block, and
  every row kept both cells. What changed was inline only (`~~~` subscript, `---` em dash,
  `\` as an escaped space), which the owner decision keeps.
- 10,000 wrapped cells: 9 ms; a 1 MB marker cell: 46 ms. No backtracking problem.
- A span around block HTML under `escape = FALSE` (`<div>`, `<p>`, `<ul>`, `<br>`): the row
  stays whole.
- `man/chf_kable.Rd` is what roxygen writes from the source (no diff after `roxygenise()`).

## Findings

- **[severity: bug]** R/chf_kable.R:41-44 (roxygen) and research/table-engine.md, the #26
  revision ("`column_spec(link = )` rewrites the cell without it"). The doc says
  `kableExtra::column_spec(link = )` "rewrites its cells without the `<span>`". It does not. In
  kableExtra 1.4.0, `column_spec_html_cell()` builds `<a href>` from `xml_text(target_cell)`,
  then runs `xml_text(target_cell) <- ""`. That clears the cell's first text node and leaves the
  `<span>` element in place. So every wrapped cell in a linked column prints its text twice.
  Measured through `rmarkdown::html_fragment()`, `chf_kable(data.frame(cell = "- a", control = "next"))`
  piped to `column_spec(1, link = "https://x.org")` writes
  `<td> <span>- a</span> <a href="https://x.org"> - a </a> </td>`. That is a regression. On
  the base branch the same call wrote `<td><a href="https://x.org"> - a </a></td>`, which
  printed once, because the leading `<a>` already kept pandoc from making a list. A report that
  links a column holding `1. ...`, `- ...` or `(a) ...` body cells now shows duplicated text
  with no warning. The limit is documented, but it describes a different and harmless outcome.
  Neither the code nor the doc matches what happens.
  - **Rule:** none

- **[severity: fragile]** research/table-engine.md:539-541 (Limits). The doc says "#26 keeps
  pandoc's inline Markdown and escapes only a leading list marker or `|`". But
  `chf_pandoc_escape()`'s `block_marker` also wraps a cell that starts with a link reference or
  footnote definition (`[1]:`, `[^1]:`). The roxygen, NEWS and the #26 revision paragraph all
  say so, and the tests assert it. The word "only" makes the sentence false about the code.
  - **Rule:** none

Not a finding: the code comment saying a `[1]:` cell loses its `</td>` looks contradicted by
the CSV (`cells_in_row` 2). Checked against pandoc's own output: the `</td>` really is dropped
(`<td style="text-align:left;">` followed directly by the next `<td>`), and libxml2's
`read_html()` repairs the row, which is why the probe counts 2 cells. So the comment is right.
The probe's `cells_in_row` cannot see a dropped `</td>` that the parser repairs, and only the
line-block case shows it.

## Triage (session)

- Finding 1 (column_spec(link =) prints a wrapped cell twice): reproduced. Fixed by putting the
  cell's spaces inside the span, so the span is the cell's only child and kableExtra empties it;
  the text prints once, in the link. It was the only kableExtra function that assigns
  `xml_text()` (scanned the namespace). New test fails against the round-1 escape.
- Finding 2 (Limits sentence said "only a leading list marker or `|`"): fixed.
