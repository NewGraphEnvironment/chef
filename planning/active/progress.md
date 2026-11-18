# Progress — Retest Quarto with Typst for the long table on Quarto 1.9 or later, as a book (#4)

## Session 2026-11-17

- Plan-mode exploration — phases approved by user
- Created branch `4-retest-quarto-with-typst-for-the-long-ta` off origin/scaffold
- Scaffolded PWF baseline from issue #4 with approved phases
- Next: Phase 0 (machine-setup issue and session; wait for RStudio 2026.11.0 here)
- Phase 0: filed the machine-setup issue for the RStudio 2026.11.0 pin (Quarto 1.10.19), and started a separate Opus session to plan it (2026-11-17 22:11 UTC)
- Measured: this machine runs RStudio 2026.01.0+392 (Quarto 1.8.25); the other runs 2026.05.1+225 (Quarto 1.9.37). This run waits on this machine.

## Session 2026-11-18

- RStudio 2026.11.0+203 landed on this machine at 23:48 UTC (2026-11-17): Quarto 1.10.19, Typst 0.15.1, Pandoc 3.10.
- First book renders failed (orange-book needs an author); with one, the book compiles. Found that RStudio's Quarto cannot run juice, and that juice, when it runs, drops a long table. Owner chose the grid as-is with juice-on spots.
- Forked quarto-cli and orange-book (issues on, `upstream-draft` label), filed three drafts there and #36 to send them later.
- Grid started 00:00 UTC.
