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
