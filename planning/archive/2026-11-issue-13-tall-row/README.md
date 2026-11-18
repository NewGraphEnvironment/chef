## Outcome

Under `.chf-kable tr { break-inside: avoid; }` a row taller than the paged PDF's text block hung
`pagedown::chrome_print()`, or as the first row printed with its end cut off. `chf_kable()` now
estimates each body row's height laid out alone with the header, as paged.js lays a row out on a
fresh page (`chf_kable_height()`: CSS automatic table layout from each cell's narrowest and widest
text, greedy line wrapping at 1.3 × the type size, the header laid out with each row, character
filling in tables marked too wide, and the 16 px caption beside the first row), and gives a row too
tall the `chf-kable-split` class and a warning naming the table and row. The class starts the row
on a fresh page and lets it break (`break-before: page; break-inside: auto`); the first row breaks
in place below the caption. `options(chef.height_paged = )` sets the text block's height. The
owner chose "split and warn" at the gate; the fresh page and the first-row exception came from
measurement. The durable record is `research/table-engine.md` (the #13 revision under Limits).

## Measurement

- Row heights (`research/table-engine/probe_row_height.R`, `results_row_height.csv`, 320 rows): a
  row is its lines × 1.3 × the type size + 2 px; chef's estimate is within 1 px on most rows, 12 px
  short at worst near a page tall, up to 3.5 % short on very tall rows.
- The threshold (`probe_tall_row_threshold.R`, `results_tall_row_threshold.csv`): with rows whole,
  row + header of 811 px printed and 835 px hung, against an 829 px text block. chef splits when row
  + header + 8 px (+ caption for row 1) is within three lines of the block's height.
- What a split row prints: with `break-inside: auto` alone, and with no rule, a row broken below
  other rows lost its first part (id, short cells, start of the long cell); started on a fresh page
  it printed whole at every length. A first row given a fresh page lost the caption (pagedown hides
  the caption's fragment); broken in place it kept everything.
- The caption is set in 16 px (kableExtra's `font-size: initial`), 20.8 px a line; the pieces of a
  caption of several pieces wrap at their longest word (Chrome 225 px, chef 229 px for two pieces).
  With such a caption the rows print at the body's 13.33 px, which the width check (#10) now also
  uses.

Wrong turns, kept: the plan's split class (`break-inside: auto` only) lost the row's start in every
case; the fresh page fixed it, and code-check round 3 then showed the fresh page hid the caption for
row 1. Three code-check rounds each found a defect inside the previous round's fix (a `<br>`
abbreviation read two ways; the caption term breaking zero-row tables; the caption width for lifted
pieces and the first-row page), ended by round 4's enumeration: 36 prints over every case a forced
break creates.

Tests: 420 pass, 0 fail, 1 skip (#16's Linux test). With the row marker disabled the render test
hangs until its timeout and three unit blocks fail; with the first-row rule removed the first-row
render test loses the caption. `devtools::check()` 0/0/0; no lint added.

## Evidence

`research/table-engine/results_row_height.csv`, `results_tall_row_threshold.csv`; `review-*.md` in
this directory. Filed from the review: chef#33 (`col_width_min` outside the table) and chef#34 (a
table starting low on a page loses its caption when its first row moves), both predating #13.

Closed by: PR into `scaffold` (number on open)
