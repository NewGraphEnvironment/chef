# Research

What is known, kept current: one topic file per question, revised in place. Git history is
the dated record.

Naming: `<topic>.md`, revised in place, from 2026-11-12.

| file | covers |
|---|---|
| [table-engine.md](table-engine.md) | Which engine (gt, flextable, kableExtra) prints a long, wide table cleanly in the paged PDF, whether Quarto with Typst does better, as a page and as a book (#3, #4), why, the `chf_` names that follow, and what has to fit a page for a table to print (#10), which cell text pandoc turns into a list or line block (#26), when a row is too tall to keep on one page (#13), how a table starting low on a page keeps its caption (#34), whether chef can fit a table from the browser's own layout and warn from it (#47), the type scale of a table in the paged PDF (#46), and how paged.js lays a table out across a page: a row that fits only without the rows after it, and a table printed twice after a heading (#66, #38). Harness, probes and PDFs in `table-engine/` |
| [chrome-print-temp-files.md](chrome-print-temp-files.md) | Where headless Chrome leaves scratch directories under `pagedown::chrome_print()` on Linux and macOS, why R CMD check reports them on Linux, how chef confines them on each (`MAC_CHROMIUM_TMPDIR` on macOS), and the open Chrome-start timeout (#16, #32) |
