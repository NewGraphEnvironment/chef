# Task: A readable type scale for chf_kable() tables in the paged PDF: table text, caption and line height (#46)

**If we do this:** a `chf_kable()` table in the paged PDF reads at a size chosen for reading, under a caption sized below the report's headings, from defaults chef ships. **If we never do:** chef's defaults keep the sizes it took over from the reports it replaces: table text under 7 pt, under a caption as large as a chapter heading.

## Context

Today chef's paged-PDF table defaults are the ones it took over from the reports: the table's text is 9 px (6.75 pt) under a 10 pt body, and its caption is 16 px (12 pt), as big as a level-1 heading. kableExtra 1.4.0 writes `<caption style="font-size: initial !important;">` whatever `font_size` is. I checked this for both `9` and `"8pt"`. Because that inline `!important` wins over any stylesheet rule, a report cannot size the caption. The issue asks for three steps: render candidate scales side by side, have the owner pick one, then ship it as chef's defaults.

Branch `46-…` from `origin/scaffold`, the integration branch. The PR goes into `scaffold`.

What I found while exploring:
- `R/chf_font.R`: the paged default is `getOption("chef.font_paged", 9)`. It is a number, read by kableExtra as px. kableExtra also passes a string like `"8pt"` through unchanged, but chef keeps the default numeric so that `chf_font()`'s documented return type does not change.
- `R/chf_kable.R`: the line height 1.3 is written in at `:322` (the safety margin), `:527` (the row line height) and `:686` (the caption: `1.3 * 16 * lines`). The caption's 16 px is also fixed at `:664-665`, where caption words are measured. All of these are inside `chf_kable_fit()`, which runs only for paged output.
- Tests at `test-chf_kable.R:749-750,797-798` pin the estimate against Chrome measurements taken at line height 1.3, so the estimate needs a line-height argument they can pass.
- Without the inline override, the caption would inherit the table's own `style="font-size: 9px"`, so the override has to be removed together with a chef rule that sizes the caption.
- The done-when item says a report's `caption { … }` rule must still win. So chef's rule needs zero specificity, `:where(.chf-kable) > caption`, and it must survive paged.js's CSS rewriting. A render test proves that.
- `chf_caption()` belongs to the web book only (its docs gate it out of the paged PDF), so the paged PDF has a single caption path.
- Tools are on hand: `pdftoppm`, `magick`, `pdftools` 3.9.1, pagedown 0.25, and `research/table-engine/probe_browser_fit.R` (#48 suggests it for judging fit).

## Decided at the gate

Approved by the owner at the plan gate, 2026-11-20 (the plan as presented, recommendations taken):

1. **Order relative to #41 and #45.** Recommended: run #46 now, ahead of both. Chef's stylesheet sets the line height of its own tables and captions, and the height estimate reads that same constant. A report's body `line-height` then no longer reaches a `chf_kable()` table, which removes the #45 hazard for tables without needing `chef.line_height`. Afterwards I edit #45's body to say so; #48 already expects to supersede it. The alternative is to wait for #41, then #45, and use `chef.line_height` as the issue's plan wrote.
2. **The owner's pick happens mid-run.** No candidates exist yet, so the plan gate cannot hold the pick. When Phase 1 is done I send the side-by-side PNGs and ask one phone-answerable question: which scale, and whether the web caption takes the rule (see Phase 1). I commit, and the Phase 2 work that does not depend on the answer goes ahead while it is open.
3. **Candidates** (body 10 pt, level-2 heading 11 pt):

   | | table text | caption | weight | line height |
   |---|---|---|---|---|
   | today (control) | 9 px / 6.75 pt | 16 px / 12 pt | normal | 1.3 |
   | A | 10 px / 7.5 pt | 9 pt | bold | 1.2 |
   | B | 11 px / 8.25 pt | 9 pt | bold | 1.25 |
   | C | 12 px / 9 pt | 10 pt | normal | 1.3 |

4. **kableExtra upstream (the issue's open question 2).** Recommended: file nothing. The override is a deliberate kableExtra behaviour, chef removes it in its own HTML rewrite, and a report could do the same, so a fork issue would help few other users. This goes in the archive README as declined.

## Phase 1: Compare the candidate scales side by side
- [x] `research/table-engine/probe_type_scale.R` (header in the style of `probe_browser_fit.R`). It knits the tests' book (letter page, 30 mm margins, 10 pt Helvetica body) holding the test table `inst/testdata/pscis_assessments.csv`, in two versions: all 13 columns and the 9-column cut. It does this once per candidate. Each candidate is applied in the probe alone: it strips the inline caption override from `chf_kable()`'s output and adds the candidate's CSS for table line height and caption size and weight. No package code changes here.
- [x] For each candidate the probe records the PDF's word-box heights for body, table and caption (pdftools; height = 1.6 × pt), its page count, and how many tables and rows chef marks wrap or split. These go in `research/table-engine/results_type_scale.csv`. It also writes a `browser_fit` check of the same tables, so the pick is judged on fit as well as looks. (Done as a fit check on the print itself instead: the right edge of the table's words against the text block, and chef's wrap and split marks; plus chef's width estimate per size in findings.md.)
- [x] PNGs: the first table page and one mid-table page for each candidate, joined side by side with magick, saved to `research/table-engine/out/type_scale/`.
- [x] Web: render the gitbook with the override stripped and record the caption size the theme gives. This answers the issue's open question 1.
- [x] Send the PNGs to the owner and ask which scale, and whether the web caption takes chef's rule or is left to the theme. Record the answer in `task_plan.md`.

**Owner's answer, 2026-11-21:** table text stays **9 px** (6.75 pt), so a 13-column table prints
unbroken (it wraps from ~9.75 px); caption **9 pt bold**; line height **1.3, set by chef**. The
**web keeps today's caption** (kableExtra's 16 px): the override is removed in the paged PDF only.
Plan review (`review-46.md`) folded into Phase 2 below.

## Phase 2: Ship the chosen scale
- [x] `R/chf_font.R`: no change to the default (9 px stays); `?chf_font` states the scale (Phase 3).
- [x] `R/chf_kable.R`: in the paged PDF, HTML only, after `kable_styling()` and outside `chf_kable_fit()`'s early return, and only where the kable carries `chf-kable` (review B1, G3): add `chf-kable-paged` to every `<table` tag and remove kableExtra's `font-size: initial !important` from every caption. Web, Shiny and LaTeX unchanged.
- [x] `inst/chf_kable/chf_kable.css`: `:where(.chf-kable-paged) > caption { font-size: 9pt; font-weight: bold; line-height: 1.3 }` (zero specificity, so a report's `caption` rule wins), and `.chf-kable-paged th, .chf-kable-paged td { line-height: 1.3 }` (normal specificity, so a report's body line height no longer reaches the table). A comment: no `+` or `-of-type` in these selectors, which paged.js rewrites (review A1).
- [x] The height estimate reads one internal `chf_kable_type()` (line height 1.3, caption 12 px, bold) at `:322`, `:527`, `:664-665`, `:686`; caption words measured bold. Tests measured at 16 px normal (`test-chf_kable.R:825-839`, `:891-901`, the low-caption render fixtures) mock it back to 16 px normal or are re-measured (review G1).
- [x] Tests: unit tests for the paged class and no override in paged HTML (nested caption: every piece), web and LaTeX output unchanged, a pipe kable left alone, and the estimate's caption at 12 px bold. Render tests: the PDF prints the caption at 9 pt bold and table text at 6.75 pt with no report rule (chef's rule survived paged.js), and a report's `caption { font-size: 14pt }` wins. `render_chf_kable()` gains a `css` argument (review AC1, AC2).

## Phase 3: Document and record
- [x] `?chf_font` states the scale and why, and the line-height limit in `?chf_kable` is updated (tables now take chef's line height; a report rule on `caption`, `td` or `table` overrides chef's size or line height while the estimate reads chef's; a report that pipes into `kable_styling(font_size =)` puts kableExtra's caption size back). Then `devtools::document()`.
- [x] NEWS: the paged defaults changed (table size, caption size and weight, table line height), and a report's caption rule now applies.
- [x] `research/table-engine.md`: a "Type scale (#46)" section with the measurements and the chosen scale, and that the probe's split marks read high under A and B. Add the issue to the header line and the probe to `research/README.md` if it is indexed there.
- [x] Edit #45's body to say what changed for tables (gate decision 1). Note on #48 that `probe_type_scale.R` exists.
- [x] File the collapsed-columns defect (wrap with long rows prints columns one letter wide; findings, Phase 1) as its own issue: #50.

## Validation
- [x] Tests pass (`devtools::test()`, with render and print tests run locally with Chrome)
- [x] `lintr::lint_package()` adds nothing; `pkgdown::check_pkgdown()` passes (it stops on the pre-existing missing `url`; no export added)
- [x] `/code-check branch` clean before the PR (ended by enumeration after 4 rounds; review-verdict.md)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: word-box sizes in a printed test book (the issue's done-when 2), a report's caption rule winning in a printed book (done-when 3), the PNGs and script committed and the scale recorded in `research/table-engine.md` (done-when 1). The existing fit tests stay green at line height 1.3, passed explicitly.

No work is owed after the merge; the issue is closed by hand once it merges into `scaffold` (CLAUDE.md).
