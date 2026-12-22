## Checklist read

- Index: read in full.
- `code-check-r.md`: "Read-back shape must match write-back shape"; "`identical()` on two reader results tests the reader, not the file"; "CSV whitespace"; "`sort()` and `order()` collate by `LC_COLLATE`"; "`match()` treats NA as a matchable VALUE"; "`data.frame()` recycles a scalar against a zero-length column"; "`as.integer(\"NaN\")`"; "Rscript reads a script as it runs"; "`ifelse()` with an all-NA test". 9 read, 127 not read.
- `code-check-shell.md`: "A `pgrep -f` waiter matches a waiter's command line". 1 read, 76 not read.
- `code-check-spatial.md`: none apply. 0 read, 101 not read.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms`, table rows skipped. 14 read, 25 not read.

index, diff and changed files read from file.

## Clean

No issues found.

## Mechanism behind round 1's finding, and where it reaches

The planning files are a session work log committed to a public repository, so a sentence about how a step went on the machine that ran it can land as published text. It reaches `task_plan.md`, `progress.md`, `findings.md`, `review-plan.md`, the three round records (rounds 2 and 3 are not yet committed) and the PR body still to be written. Searched the planning files for home paths, host names, private repository names and local machine detail: nothing beyond the accepted tradeoffs.

## Attacks on the code that held

Run on scratch copies, nothing printed through Chrome.

- `write_checks()` from the script's own source: all rows re-read, reversed order, zero rows, an unchanged subset, and a web-only subset of `checks_quarto.csv` each left the file byte-identical. Two changed columns in one row, and in several rows, were listed correctly (repeated row names do not stop the listing). A row for a new file went at the end.
- The whole script on a copy holding only two web pages: one existing row replaced in place and its changes listed, one new row appended to `checks_quarto.csv` in the file's column order, every other row kept.
- Retyping: every column but `file` is integer or logical in every branch of `check_pdf()`, `check_web()` and `check_overprint()`, so `as.character()` cannot change a number's spelling and `quote = 1` cannot leave a comma unquoted. Both hold by the present column set, not by a guard.
- `again`: the table data does not hold "After the table", and the other text the probe writes does not either, so only the closing sentence can match. The probe was not run.

## Noted, not raised (follows from an accepted tradeoff)

`run_quarto.R`, `run_book.R` and `run_engines.R` delete an output before rendering it, so after a failed render the checker now keeps that file's earlier row, and the run shows it only in the "kept unread" count. The failure is still recorded in the run scripts' own results files. This is "no run removes a row".
