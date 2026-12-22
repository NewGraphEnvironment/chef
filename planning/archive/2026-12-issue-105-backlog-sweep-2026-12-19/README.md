## Outcome

The 2026-12-19 backlog sweep, built on 2026-12-20. `planning/backlog.md` places all 6 open issues again: #80 (lt from CRAN, now that lt 1.0 is there) is move 13 (umbrella #106, batch 17), and #78 and #103 (two fixes in the research harness's result files) are move 14 (umbrella #107, batch 18), both model `sonnet`. #12 and #36 stay singles, and nothing closes but this sweep's own issue. `lanes` prints `FREE 13 14`, and the next move is #106. The code check's first round found three sentences that gave a reason without testing it: the proof named for #103 passed on the unfixed probe, the two fixes of batch 18 were said to share a setup they do not, and batch 17 was told to wait on a package repository the check does not depend on alone. The plain facts beside them held. A proof written into a batch is run against the unfixed code before it is written. `planning/backlog.md`, #106 and #107 carry the corrected text; the report and draft kept here do not.

## Measurement

- `probe_caption_low.R none before=3 cases=row1_tall_unmarked,row1`, unfixed, reads `again` TRUE for both prints, though the closing sentence prints only in `row1`. So this pair is the proof for #103: FALSE and TRUE once fixed.
- `check_outputs.R`, unfixed, in a fresh clone drops the 98 web rows of `checks.csv` and the 13 of `checks_quarto.csv`, adds the six kableExtra rows from #10, and changes no re-read row (`review-round1.md`, `review-round2.md`).
- Posit Package Manager served lt 0.5 on 2026-12-19 and 1.0 on 2026-12-20, so batch 17 waits on nothing.

Closed by: the pull request for branch 105-backlog-sweep-2026-12-19
