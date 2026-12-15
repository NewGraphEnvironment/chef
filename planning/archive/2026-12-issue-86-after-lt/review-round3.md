## Checklist read

- index: read for every heading line (rule headings of all four checklists).
- code-check.md: every H3 under `## Mechanisms` (14, table rows skipped) and "Documentation Staleness", in full; 24 other H3s not read.
- code-check-r.md: "A `data-raw/` script must load the source tree, not the installed package", "chromote waits on a private event loop, ...", "`tempfile()` lives in the session tempdir, ..."; the other headings not read in full.
- code-check-shell.md: none in full (the diff adds no shell).
- code-check-spatial.md: none in full (the diff touches no spatial code).
- index, diff and changed files read from file.

## Mechanism behind the earlier findings

A sentence written from the author's picture of what happened, not read back from the artifact
that would tell it apart from a neighbouring account. In the consolidation the same thing arrives
by merging: two sentences with different subjects become one, and a qualifier that belonged to one
("measured in X", "by chef", "off by default") now covers the other. The words all appear in the
old text, so a diff reads as nothing added.

## Where it reaches, and what was checked

- Merged or reworded sentences in `research/table-engine.md`: compared with the `origin/main` text.
  One over-reach, below. Control prints (23 rows of `results.csv`, all ok, 2.8 to 3.5 s), run dates,
  configuration columns, as-shipped missing rows (`checks.csv`, 106 to 110), DOM row counts
  (`results_lt_paged.csv`) and the harness's `cat()` caption hold.
- Why/who sentences on `as_is` (`CLAUDE.md`, `research/table-functions.md`, `findings.md`, the probe
  header): the installed pkgdown 2.2.0 template and `?build_articles` support them, and the CSV
  agrees. The 11 header cells match the 11 columns of the data and the `scroll_box()` call.
- The tip's default: roxygen, Rd, NEWS, vignette, tests, `chf_lt()` and `table-functions.md` agree.
  `probe_lt_gaps.R`'s header still says "default tip" while quoting the DT text; it records the
  question that probe asked, so it is not counted.
- Site numbering: `CLAUDE.md` and `table-functions.md` agree; no other copy in the README or vignette.
- Word count: 3,023 before and 2,637 after reproduce, as does the per-section table in
  `findings.md`; headings and the results table are unchanged. 2,629 survives only in a commit
  message and the round 1 report.

## Findings

- **[severity: fragile]** `research/table-engine.md`, "The web engine after DT", the **Verdict**
  paragraph: "`chf_lt()` replaced `chf_dt()` (#79), with the caption and the frozen columns from
  chef, measured in a knit and in Shiny". No chef caption was measured in Shiny. The Shiny run of
  `chf_lt()` (`probe_lt_shiny.R`, `frozen_app()`) passes no `caption_text`; the titled Shiny run is
  raw lt with `lt_header()`; and in Shiny `chf_lt()` writes no numbered caption at all
  (`R/chf_lt.R:25-27`, `:171-174`: the text becomes lt's own title). `origin/main` scoped the
  measurement to the frozen columns ("with frozen columns from chef's script, measured in a knit and
  in Shiny"); the consolidation merged "and the caption written by chef" from the sentence before it
  into that clause. A reader would take the captioned table in Shiny as tested. Fix by moving the
  caption out of the measured clause, for example "with the caption from chef, and frozen columns
  from chef's script measured in a knit and in Shiny".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
