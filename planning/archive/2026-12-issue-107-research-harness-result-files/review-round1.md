## Checklist read

- Index: read in full (`code-check-r.md`, `code-check-shell.md`, `code-check-spatial.md`, `code-check.md` headings and first sentences).
- `code-check-r.md`: "Read-back shape must match write-back shape"; "`identical()` on two reader results tests the reader, not the file"; "CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests"; "`sort()` and `order()` collate by `LC_COLLATE`..."; "`match()` treats NA as a matchable VALUE..."; "`data.frame()` recycles a scalar against a zero-length column"; "Rscript reads a script as it runs...". 7 read, 129 not read.
- `code-check-shell.md`: "A `pgrep -f` waiter matches a waiter's command line, so it never exits". 1 read, 76 not read.
- `code-check-spatial.md`: none apply to this diff. 0 read, 101 not read.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms`, table rows skipped. 14 read, 25 not read.

index, diff and changed files read from file (the two R scripts were read from the checkout).

## Findings

- **[severity: security]** planning/active/task_plan.md:38 ; planning/active/progress.md:96 : local machine detail in public-repo text.
  - **Rule:** none

No bug or fragile finding in the two scripts or `checks.csv`.

## What was checked and held

Run in scratch copies, without printing through Chrome.

- `check_outputs.R`, full run on a copy with no `out/web/`: `checks.csv` 74 rows re-read, 98 kept, 0 changed; `checks_quarto.csv` 116 re-read, 13 kept, 0 changed; both files byte-identical to the checkout's.
- `write_checks()` driven directly: missing file, header-only file, no row matched, one value changed, a change to and from `NA`. Each gave the expected file and listing. A subset merged into each committed result file left its md5 unchanged.
- The cut `probe_typst_columns.R` makes (lines above `^pdfs <- sort`) evaluates and defines `check_pdf()` and `check_overprint()`; nothing above it writes.
- The comments the diff wrote or changed in both scripts match the code.
- `probe_caption_low.R`: the new `again` line read against the sentence the probe writes and the prose ahead of the table; not run (it prints through Chrome).

Private text in the added lines, searched for home paths, host names, private repository names and local machine detail: the finding above. A private repository name also appears at planning/active/task_plan.md:20, planning/active/progress.md:32 and planning/active/review-plan.md:10; not raised as a finding, since the same name is already tracked on origin/main. Home-relative checkout paths at planning/active/progress.md:13 and :17 are likewise a form already tracked on origin/main.
