# Research

What is known, kept current: one topic file per question, revised in place. Git history is
the dated record.

Naming: `<topic>.md`, revised in place, from 2026-11-12. The table research was one file until #71 (2026-11-25) split it by question; `git log --follow table-engine.md` is its dated history.

| file | covers |
|---|---|
| [table-engine.md](table-engine.md) | Which engine (gt, flextable, kableExtra) prints a long, wide table cleanly in the paged PDF and why (#1), and the functions chef built on that choice: `chf_output()`, `chf_kable()`, `chf_dt()`, `chf_caption()` and their forwarders (#6, #7, #8, #9, #19). Harness, probes and PDFs in `table-engine/` |
| [table-paged-size.md](table-paged-size.md) | How big a table prints in the paged PDF: what has to fit the text block, Chrome's width and the estimate that reads it (#10), cell text pandoc turns into a block (#26), row height, and the type scale (#46, #50) |
| [table-paged-breaks.md](table-paged-breaks.md) | How a table breaks across pages: whole rows and the scroll box, a row taller than a page (#13), a table starting low on a page (#34), a table printed twice after a heading and a row beside its page-mates (#38, #66) |
| [table-browser-fit.md](table-browser-fit.md) | Fitting a table from the browser's own layout: what a paged.js handler can measure, how a warning reaches R, where the browser and the estimate part, and the handler chef ships (#47, #48) |
| [table-quarto-typst.md](table-quarto-typst.md) | Whether Quarto with Typst prints the long table, as a page and as a book, and what chef would supply (#3, #4, #36) |
| [chrome-print-temp-files.md](chrome-print-temp-files.md) | Where headless Chrome leaves scratch directories under `pagedown::chrome_print()` on Linux and macOS, why R CMD check reports them on Linux, how chef confines them on each (`MAC_CHROMIUM_TMPDIR` on macOS), and the open Chrome-start timeout (#16, #32) |
