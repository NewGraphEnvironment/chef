# Code-check round 1: branch 105-backlog-sweep-2026-12-19

Reviewed at 394969c, diff `fdbb39e...HEAD`, 2026-12-20. Runs were made in scratch clones; nothing in this checkout but this file was written.

## Checklist read

- `code-check.md`: the prose of all 14 H3s under `## Mechanisms`, table rows skipped, and "Documentation Staleness". 24 of its 39 headings not read in full.
- `code-check-r.md`: "pak Behavior", "Reproducibility", "Read-back shape must match write-back shape", "Two repos pinning the same remote at different tags is an unsolvable install", "`R CMD build` ships every top-level directory not in `.Rbuildignore`", "CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent". 129 of 136 not read in full.
- `code-check-shell.md`: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's". 76 of 77 not read in full.
- `code-check-spatial.md`: none apply (no spatial code in the diff). 101 not read in full.
- The index's headings and first sentences were read for all four files from the copy `CLAUDE.md` carries (every index heading confirmed present there). The diff file is byte-identical to `git diff fdbb39e...HEAD`; the changed files were read from the tree and that diff.

## Claims checked

| # | claim (`planning/backlog.md`, #106, #107) | source read or run | verdict |
|---|---|---|---|
| 1 | 6 open issues on 2026-12-19; #103 the one unplaced, #105 the sweep's own | REST issue list: #12, #36, #78, #80, #103, #105, plus #106 and #107 filed since | holds |
| 2 | singles had no activity but move 12's edits to two bodies | `updated_at`: #12 and #36 2026-12-18; #78 2026-12-01; #80 2026-12-15 | holds |
| 3 | `probe_caption_low.R` sets `again` from any "again"; its prose holds "against" | lines 229 and 78 | holds |
| 4 | `again` TRUE in all 49 rows of `results_caption_low.csv` | read | holds |
| 5 | `check_outputs.R` rewrites both CSVs whole from disk | its last block; run in a fresh clone: 98 and 13 rows dropped | holds |
| 6 | six committed kableExtra PDFs from #10 have no row | `git ls-files` against `checks.csv`; added in 49fe09d (#10); the run adds exactly those six | holds |
| 7 | lt 1.0 on CRAN 2026-12-19; requires `xfun (>= 0.64)` | CRAN `DESCRIPTION` | holds |
| 8 | lt's GitHub head has moved to the next version | its `DESCRIPTION`: 1.0.1 | holds |
| 9 | lt 1.0 carries `filter = "auto"`, `@scope`, a pager `Inf`, `download = list(formats =)` | the CRAN tarball's `R/interactive.R`, `lt.js`, `NEWS.md` | holds |
| 10 | `chf_lt()` uses those four | `R/chf_lt.R` 162-164 and its `lt_css()` calls | holds |
| 11 | `DESCRIPTION` has `Remotes: yihui/lt`, `lt (>= 0.5.32)`, `xfun (>= 0.63)` | read | holds |
| 12 | `NEWS.md` opens with 0.4.2 | read | holds |
| 13 | `research/table-functions.md`'s Imports line names `Remotes: yihui/lt` until lt 0.6 | line 43; no other present-tense statement of it outside `planning/` | holds |
| 14 | both forwarder issues say chef installs lt from GitHub | both open bodies | holds |
| 15 | Posit Package Manager served lt 0.5 on 2026-12-19 | its 2026-12-18 snapshot has 0.5; today `latest` has 1.0 for source and noble | holds as dated |
| 16 | the shared check workflow installs from Posit Package Manager | `use-public-rspm: true` | holds, but it also has CRAN (finding 3) |
| 17 | until it lists lt 1.0 "the check cannot resolve the new floor" | `setup-r` source, the 2026-12-18 run log, a pak solve | **false**, finding 3 |
| 18 | `CITATION.cff` is rewritten by the citation workflow on the merge | the workflow ran on the last push to `main` | holds |
| 19 | a commit on lt's head failed chef's check on 2026-12-15 | #80's body | holds |
| 20 | `file` is unique in both CSVs | 166 and 129 rows, no duplicate | holds |
| 21 | 98 web rows and 13 web rows | read; confirmed by the run | holds |
| 22 | a fresh worktree has no web pages; a re-read row may change | `out/web` is gitignored; in the run 0 re-read rows changed in either file | holds |
| 23 | `write_row()` in `run_engines.R` keeps the rows it did not write | lines 139-158 | holds |
| 24 | `probe_typst_columns.R` cuts at the first `^pdfs <- sort` line | lines 39-41; `check_outputs.R` line 249 | holds |
| 25 | `rows_split()` finds "After the table:" | `helper-render.R` 272-278 | holds |
| 26 | no research page reads `again`; two sibling results files carry it | searched `research/*.md`; `_cases.csv` and `_fork.csv`, 42 rows each | holds |
| 27 | both scripts are read by no package code | searched `R`, `inst`, `tests`, `data-raw`, `vignettes`: comments only | holds |
| 28 | both fixes "need the same harness setup (pdftools, the committed PDFs)" | `probe_caption_low.R` read and run | **false for #103**, finding 2 |
| 29 | #103's fix is "proved by one subset run" showing `again` TRUE where the sentence prints | the unfixed probe run on a subset | **does not prove it**, finding 1 |
| 30 | six rows added can be removed later; a merge by key adds them by default | follows from claim 6's run | holds |
| 31 | Touches paths of both sections | each exists; `lanes` on a clone prints `FREE 13 14` | holds |
| 32 | rows 13 and 14: umbrellas, batch numbers, issue counts, state, lanes | `list` and `next` on a copy: next is #106; no stand-in number left in the file | holds |
| 33 | #78 and #80 left Singles; #12 and #36 stay | read | holds |
| 34 | nothing private in the public text | diff and both umbrella bodies searched for hosts, home paths and private repo names; the repos named are public | holds |

## Findings

- **[severity: fragile]** planning/backlog.md:217 (and #107's "Done when") — The proof named for #103 passes on the unfixed probe, so move 14 can tick with the bug still there. #107 asks for a subset run where "`again` [is] TRUE where the closing sentence prints"; the defect is `again` TRUE where the sentence does **not** print. Run unfixed at 394969c, `none B before=0,3 cases=row1_tall_unmarked,row1` gives `again` TRUE in every print that holds "After the table:", which meets the criterion. The print that shows the bug is `none`, `before=3`, `row1_tall_unmarked`: "After the table:" is absent from the PDF text and `again` is TRUE (`rows_split` NA). `before=0` cannot show it, since no "against" prose is printed and the old code already reads FALSE. The proof should require `again` FALSE for `none before=3 cases=row1_tall_unmarked`, beside a TRUE case such as `row1`.
  - **Rule:** code-check.md "Restore the bug and prove the guard fires"
- **[severity: fragile]** planning/backlog.md:73 (and #107's "Why here") — "two one-script fixes that need the same harness setup (pdftools, the committed PDFs)" is false for #103. `probe_caption_low.R` reads no committed PDF: it knits and prints its own, so it needs Chrome, pagedown, bookdown and pkgload, and its header says to run it only while nothing else on the machine prints through Chrome. A session that plans move 14 from this line sets up for reading PDFs only and cannot run #103's proof. pdftools is the only part the two share.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** planning/backlog.md:209 (and #106's "Before pushing") — "or the check cannot resolve the new floor" was never measured and is false. `setup-r` with `use-public-rspm: true` sets two repositories, Posit Package Manager and CRAN, and chef's own run of 2026-12-18 lists both and took xfun 0.64 from `cran.rstudio.com`. With the 2026-12-18 snapshot (lt 0.5) plus CRAN, `pak::pkg_deps()` on a package importing `lt (>= 1.0)` resolves lt 1.0 from CRAN; it fails only with the snapshot alone. The harm is small: the wait it orders is already over (the package manager lists lt 1.0 on 2026-12-20). But the sentence states a blocker that does not exist, and a later session would copy it. Say the wait avoids a source install, or drop it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
