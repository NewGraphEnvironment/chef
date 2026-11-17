# Task: chf_kable(): a very tall row hangs chrome_print() under the rule that keeps rows whole (#13)

`chf_kable()` keeps each row on one page with `.chf-kable tr { break-inside: avoid; }` (#7). A
row that splits across a page loses cells, its id among them, so the rule is needed. But a row
too tall to fit hangs `pagedown::chrome_print()` until it times out, where the same table prints
in about 3 s without the rule.

Branch `13-chf-kable-a-very-tall-row-hangs-chrome-p` off `origin/scaffold` (a14b181, which has
#26 and #16). PR into `scaffold`.

## Context

`chf_kable()` keeps every row on one page (`.chf-kable tr { break-inside: avoid; }`, #7),
because a row split by paged.js can lose cells. But a row taller than the text block cannot be
kept whole, and `pagedown::chrome_print()` hangs until it times out (`probe_tall_row.R`:
3,002- and 8,986-character comments time out at 90 s with the rule and print in ~3 s without
it, ids included). #10's probes add that at 12 px with 9 columns the table's own 1,495-character
comment already hangs, so the threshold moves with type size and column width, not character
count alone (issue comment, 2026-11-16).

## Decided at the gate

- **A row estimated taller than the page splits, and the knit warns** (owner, 2026-11-17).
  Only those rows lose the rule: they get a class whose CSS sets `break-inside: auto`; every
  other row stays whole. *Refined in Phase 1:* the class also sets `break-before: page`, since a
  row split partway down a page loses its first fragment (id, short cells, start of the long
  cell) and one that starts a page does not. The warning names the table and the row and says it may split.
- Mechanism (mine): the height estimate reuses #10's width model (`chf_unbreakable()`,
  `chf_text_px()`, `chf_css_px()`), adds each column's max-content width, lays columns out by
  CSS's automatic table layout, wraps each cell's runs into its column, and multiplies lines by
  the measured line height. The text-block height defaults to a letter page with 30 mm
  margins; a report on another page sets `options(chef.height_paged = )` in px, beside
  `chef.width_paged`.

## Phase 1: Measure row heights and the hang threshold

- [x] `research/table-engine/probe_row_height.R`: render chf_kable() tables (the test table at
      9 and 12 px, 9 and 13 columns, comments at several lengths) through `pagedown::html_paged`,
      open them in headless Chrome with page scripts off (as `probe_table_width.R` does), and
      read each body row's height, each column's laid-out width, the cell padding and the
      line height. Writes `results_row_height.csv`.
- [x] Timed prints (`chrome_print()`, 90 s) with the rule, for one long row at heights stepped
      across the text block's height minus the header, to find where the hang starts. Run only
      while nothing else on the machine prints through Chrome or Quarto (check first).
      Writes `results_tall_row_threshold.csv`.
- [x] Without the rule on that row only (the class chef will write), print the hanging cases:
      does the PDF build, and does the split row keep its id and its end marker?
- [x] A fixed-height probe (a td with an explicit `height`, stepped about 700-900 px), with the
      tall row as row 5 and as row 1 (sharing the first page with the caption), so the threshold
      is measured apart from the text model (plan review G1, G3).
      *Done another way:* the threshold probe reads Chrome's own row heights, so the threshold
      is already apart from chef's text model; row 1 is its last two runs (findings.md).
- [x] Findings into `findings.md`: line height, padding, the layout rule Chrome follows, and the
      threshold against the text block, stated as height − header − spacing − margin (G9).

## Phase 2: Failing tests

- [x] Unit: the height estimate is within a stated tolerance of Chrome's for Phase 1's rows.
- [x] Unit: in paged output a row estimated taller than the page gets the class and a warning
      naming the table and row; rows that fit get neither; web and Shiny never do.
- [x] Unit: `chef.height_paged` sets the height and is checked like `chef.width_paged`.
- [x] Unit: pinned to the print outcomes seen: split for 3,002 and 8,986 characters at 9 px and
      for the 9-column table at 12 px with full comments; whole for 1,506 characters at 9 px, the
      9-column table at 12 px cut to 300, and 13 columns at 9 px (plan review).
- [x] Change on purpose the width tests that now warn on height (`pscis_9` at 12 px, `font =
      NULL`, `chef.width_paged = 800`), and test that `<br>` is a forced break and a newline a
      space (G5).
- [x] Render: replace the skipped test with one that prints the tall-row table (row 5 at 8,986
      characters) to PDF under chef's CSS: the PDF builds, the end marker and every other id print,
      and the warning is in the document (the split row's own id is not guaranteed, A4).

## Phase 3: Implement

- [x] `chf_kable_height()` (internal, in `R/chf_kable.R`): each body row's estimated height in
      px, from the HTML table, the type size and the text width.
- [x] Wire it into `chf_kable_fit()` (paged output only): add the row class, warn once per table
      naming the rows; CSS rule `.chf-kable tr.chf-kable-split { break-before: page; break-inside: auto; }` in
      `inst/css/chf_kable.css`.

## Phase 4: Documentation

- [x] Roxygen: replace the chef#13 limit with what chf_kable() now does, and the option.
- [x] NEWS bullet; `research/table-engine.md` (Limits entry and the measurement); research
      README row if a new topic file is made.
- [x] Edit #13's body: the decision and what was measured.

## Owed at the end (reported, done after merge)

None.

## Validation

- [ ] Tests pass (`devtools::test()`, render tests included)
- [ ] `lintr::lint_package()` adds no lint against scaffold
- [ ] `devtools::check()` clean
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Verification: the render test prints a row taller than a page to PDF under chef's CSS (it hangs
today); unit tests pin the estimate against Chrome's measured heights; with the row class
disabled, the render test must time out or fail.

