## Checklist read

- Index: read in full (headings and first sentences of `code-check-r.md`, `code-check-shell.md`, `code-check-spatial.md`, `code-check.md`).
- `code-check-r.md`: "Read-back shape must match write-back shape"; "`on.exit()` at a script's top level never fires"; "`R CMD build` ships every top-level directory not in `.Rbuildignore`"; "`paste()` with a zero-length argument returns length ONE, not zero"; "`identical()` on two reader results tests the reader, not the file"; "CSV whitespace"; "`sort()` and `order()` collate by `LC_COLLATE`"; "`vapply(..., USE.NAMES = FALSE)`"; "One very long table cell hangs paged.js"; "`pagedown::chrome_print()` in a test"; "`tryCatch(warning = )`"; "`match()` treats NA as a matchable VALUE"; "`data.frame()` recycles a scalar"; "Rscript reads a script as it runs". 14 read, the rest not read.
- `code-check-shell.md`: "A `pgrep -f` waiter matches a waiter's command line"; "A verification command can be shadowed by a shell function or alias". 2 read, the rest not read.
- `code-check-spatial.md`: none apply. 0 read.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms`, table rows skipped. The other H3 not read.

index, diff and changed files read from file (the two R scripts and the planning files were also read from the checkout).

## Clean

No issues found.

## What was checked

- `write_checks()`, evaluated from the script's own source and run on scratch copies of `checks.csv`: two changed columns over two rows, several in one row (the change listing printed both), and an unchanged subset (file byte-identical).
- The cut `probe_typst_columns.R` makes: `write_checks()` is defined above it and nothing above it writes.
- `again`: the matched text is the closing sentence the probe writes; no other text the probe writes holds it. The committed results' counts (49 rows all TRUE in `results_caption_low.csv`; FALSE only at `before=0` in the two siblings) agree with the header comment. The probe was not run.
- Comments the diff wrote or changed in both scripts, including "run_engines.R's runs only" (the other probes write under subfolders of `out/`, not `out/*.pdf`): they match the code.
- Planning claims: the web-row counts, the six added files and the six scratch proofs agree with the code and committed files. The two planning sentences changed earlier read as accurate; none of the branch's commits holds an earlier wording of them.
- Private text in the added lines, searched for home paths, host names, private repository names and local machine detail: nothing beyond the accepted tradeoffs.
