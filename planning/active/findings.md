# Findings — Backlog move 7: consolidate the table-engine research (#71)

## Issue context

**If we do it:** `research/table-engine.md` states what is known about chef's table engine in its current form, with a fresh `**Verified:**` date, and a reader finds the answer without reading a log of runs. **If we never do:** each probe appends, the file stays flagged by the research check, and the next reader re-derives the current answer from 11,000 words.

Backlog move 7 in `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR into `scaffold`. It waits on move 6, which edits the same file and will change what it says about the paged.js handler.
When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 7, and leaves it out of `planning/backlog.md`: the next `/backlog-sweep` folds it into another move.

## Batch 8: Consolidate the table-engine research (#64)

**Why here:** the file holds nearly all of chef's research, and every table probe since #1 appended to it (`research_check.sh` on 2026-11-24: 11,830 words, flagged). Revised after move 6, it states the handler's current behaviour once instead of being revised twice.

**Touches:** `research/table-engine.md`, `research/README.md`

**Decide at the gate:** whether the file splits into topic files (the engine choice, the paged-PDF rules, Quarto with Typst, the type scale, fitting from the browser's layout), each revised in place, or stays one file rewritten into current statements. Splitting changes the paths `CLAUDE.md`, `?chf_kable`, the archives and the tests' comments cite.

| issue | title |
|---|---|
| #64 | Consolidate research/table-engine.md: grown into a log, over 11,000 words |

## Batch issue #64

**If done:** `research/table-engine.md` states what is known about the table engine (the kableExtra choice, the paged-PDF rules, Quarto with Typst, the type scale, fitting from the browser's layout) in its current form, with a fresh `**Verified:**` date, and the dated runs live in their archive READMEs. **If never:** each new probe appends, and a reader re-derives the current answer from a log.

## Problem

The research check flags the file at 11,042 words (`research_check.sh`, 2026-11-21: `words=11042 sections=2 verified=2026-11-12 FLAG words`). Move 3 (#55, PR #67) added a section on the browser's fit: 11,826 words on 2026-11-23 (`words=11826 sections=3 verified=2026-11-12 FLAG words sections`). It has grown run by run as each probe (#1, #3, #4, #10, #13, #46, #47) appended its findings. Revise it in place into the current statement of each finding, keeping the evidence pointers (scripts under `research/table-engine/`, archive READMEs) and dropping the run narration the archives already hold.

Touches `research/table-engine.md`, which move 3 (#55) also edits; the next backlog pass places this issue.

## Inventory: where each section of the old `research/table-engine.md` went (2026-11-25)

The plan named four files; the paged-PDF material (about 5,000 words) would not fit under 3,000 in one, so it is two: sizes and page breaks. Five files, 10.4k prose words against 12.8k.

| old section (words) | destination |
|---|---|
| header, Produced by (≈ 700) | each file's own header carries only its producers |
| The answer (867) | `table-engine.md` "The answer"; the three rules point to the files holding them; "Revised" notes dropped |
| What was rendered, Results, Why each engine (1,200) | `table-engine.md`, table kept verbatim |
| Quarto with Typst, with its four subsections (2,500) | `table-quarto-typst.md` |
| Fitting from the browser's layout, five subsections (3,400) | `table-browser-fit.md`; the #66 and #38 part of "The handler chef ships" moved to `table-paged-breaks.md` |
| Type scale (863) | `table-paged-size.md` |
| What the reports already do (285) | `table-engine.md`, shortened |
| The function names (2,683): width #10, cell text #26, type size under a comma `OutDec` #18/#22 | `table-paged-size.md`; scroll and rule scope #7 to `table-paged-breaks.md`; `chf_output()`, `chf_dt()` (#8, #19), `chf_caption()` (#9), forwarders to `table-engine.md`; the proposal's tense changed to what shipped; the `chf_table()` alternative cut to one sentence |
| Limits (2,435): tall row #13, caption low #34, table printed twice #38 | `table-paged-breaks.md`; width limits to `table-paged-size.md`; Typst limits to `table-quarto-typst.md`; browser-fit limits to `table-browser-fit.md`; run lists kept in `table-engine.md` |

Dropped, not moved: "Revised <date>" narration, per-run timings, the comparison against the 1.8.25 runs except its three results, the `all3` isolation detail, the stale "a proposal for the user to settle" text. Each is in the archive READMEs or `git log --follow research/table-engine.md`.

Checks made: the shipped values the files state (2.5 em floor, three-line margin, 8 px, scroll message, `OutDec` pin, `is.paged.js`) against `R/` and `inst/`; row counts of `results_quarto.csv` (138), `results_breaks.csv` (288 strings), `results_tall_row_threshold.csv` and `results_type_scale.csv` against the figures quoted. Two figures that the old file mixed up were corrected against their sources: the header growth under the floor (112 px, where it was 206–299) and the 587–600 px tables' rows.
