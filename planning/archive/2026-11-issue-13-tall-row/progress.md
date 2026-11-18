# Progress — chf_kable(): a very tall row hangs chrome_print() under the rule that keeps rows whole (#13)

## Session 2026-11-17

- Plan-mode exploration — phases approved by user
- Gate: a row estimated taller than the page splits (class, break-inside: auto) and the knit warns (owner, 2026-11-17)
- Created branch `13-chf-kable-a-very-tall-row-hangs-chrome-p` off origin/scaffold
- Scaffolded PWF baseline from issue #13 with approved phases
- Next: start Phase 1
- Phase 1: probe_row_height.R and probe_tall_row_threshold.R; hang from 835 px of row + header against an 829 px block; split class needs break-before: page to keep the row's start; estimate within 1 px on most rows, -12 px worst near a page
- Phase 2: height tests (estimate vs Chrome, pinned print outcomes, class and warning, <br>, option, nested table, CSS) and the render test of an 8,986-character row; three width tests changed on purpose to expect the height warning. With chf_mark_rows disabled: 4 blocks fail, the render test by its 120 s timeout
- Phase 3: chf_kable_height() (auto table layout, greedy wrap, per-row header), chf_kable_cells() and chf_pandoc_text() shared with the width model, chf_paged_option(), chf_mark_rows(); split rule in chf_kable.css; threshold row + header + 8 > height - 3 lines
- Phase 4: roxygen (a row too tall for the page, chef.height_paged, the limit), NEWS, research/table-engine.md revision and index, CLAUDE.md clause, #13 body Decisions and measurements
- Validation: devtools::test() 401 pass / 0 fail / 1 skip (#16's); no new lints against scaffold; devtools::check() 0/0/0
- code-check round 1: br + abbreviation crash in wrap tables (fixed), caption not counted for row 1 (fixed, caption measured 16 px / 20.8 px line), line-height assumption documented; layout no longer stretches columns; 260 kable tests pass
- code-check round 2: zero-row tables errored (inside round 1's fix; fixed), multi-piece captions measured at the wrong size (fixed for width and height); enumeration over 140 edge calls: only a pre-existing kableExtra col_width_min error; 268 kable tests pass
- code-check round 3: a marked first row hid the caption (fixed: first row breaks in place, render test added), lifted caption pieces wrap at their longest word (fixed, 229 vs Chrome 225 px); both inside earlier fixes; 274 kable tests pass
- code-check round 4: no defect in #13; 36-print enumeration of split-table cases ends the loop (4 rounds, 3 with a defect inside the previous fix); pre-existing caption loss filed as #34
