## Outcome

Two fixes to the table research harness, read by no package code. `check_outputs.R` rewrote `checks.csv` and `checks_quarto.csv` from whatever was on disk, so a machine without the gitignored web pages dropped their rows (#78); it now merges by `file`, replaces a re-read row where it stands, adds a new one at the end, lists a re-read value that changed, and writes nothing where the columns differ or a `file` repeats. `probe_caption_low.R` set `again` from any "again" in the pages, which its own prose satisfies through "against" (#103); it now matches the closing sentence. The six kableExtra PDFs from #10, committed but never checked, gained rows, as decided at the plan gate. One consequence to know: the runners delete an output before rendering it, so after a failed render the checker keeps that file's earlier row and counts it only as kept unread.

## Measurement

- A run without the web pages, before the change (2026-12-21): `checks.csv` 166 rows to 74, `checks_quarto.csv` 129 to 116. After it: 98 and 13 web rows kept, no re-read value changed, `checks_quarto.csv` byte-identical, six rows added to `checks.csv`.
- `probe_caption_low.R none before=3 cases=row1_tall_unmarked,row1`: `again` TRUE, TRUE before the fix, FALSE, TRUE after, with the closing sentence absent from the first PDF and present in the second. The committed results were not re-run.

Closed by: the pull request for branch 107-backlog-move-14-the-research-harness-s-r
