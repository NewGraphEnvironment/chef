# Code-check round 2: branch 105-backlog-sweep-2026-12-19

Reviewed at e2a118a, diff `fdbb39e...HEAD`, 2026-12-20, with the bodies of #106 and #107 as edited at 15:25 UTC. Runs were made in scratch clones; nothing in this checkout but this file was written.

## Checklist read

- `code-check.md`: the prose of all 14 H3s under `## Mechanisms`, table rows and evidence blocks skipped, and "Documentation Staleness". 24 of 39 not read in full.
- `code-check-r.md`: "Read-back shape must match write-back shape", "pak Behavior", "Reproducibility", "CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests", "`load_all()` refuses an installed dependency below the `Imports:` floor, so measure old-against-new from a frozen worktree"; the rules, not all the evidence, of "Two repos pinning the same remote at different tags is an unsolvable install" and "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent". 129 of 136 not read in full.
- `code-check-shell.md`: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "A verification command can be shadowed by a shell function or alias". 75 of 77 not read in full.
- `code-check-spatial.md`: none apply (no spatial code in the diff). 101 not read in full.
- The index's headings and first sentences were read from the copy `CLAUDE.md` carries; every index heading was confirmed present there by script.
- The diff file is byte-identical to `git diff fdbb39e...HEAD`. The scripts, `planning/backlog.md` and the round 1 file were read from the tree, and the other planning files from the diff, not from `changed`.

index, diff and changed files read from file, with the substitutions above

## Claims checked

| # | claim (`planning/backlog.md`, #106, #107) | source read or run | verdict |
|---|---|---|---|
| 1 | 6 open issues on 2026-12-19, #103 unplaced, #105 the sweep's own | REST list: those six, plus #106 and #107 filed since; `unplaced` prints only #105 | holds |
| 2 | singles' activity: only move 12's edits to two bodies | `updated_at` of #12, #36 (2026-12-18), #78 (12-01), #80 (12-15); no comments on them | holds |
| 3 | `again` is set from any "again"; the probe's prose holds "against" | `probe_caption_low.R` lines 229 and 78; the table's own text holds neither word | holds |
| 4 | `again` TRUE in all 49 rows of `results_caption_low.csv` | read | holds |
| 5 | two sibling results files carry `again`; no research page reads it | `_cases.csv` and `_fork.csv`, 42 rows each, 2 FALSE; searched `research/*.md`. `probe_page_layout.R` has a column of the same name, but its prose holds no "again", so it lacks the defect | holds |
| 6 | **changed sentence:** `none before=3 cases=row1_tall_unmarked,row1` gives FALSE then TRUE after the fix, TRUE before it | ran it unfixed: TRUE, TRUE. Ran it with the closing sentence matched: FALSE, TRUE. "After the table:" is absent from the first PDF and present in the second | holds; the proof fails on the unfixed code |
| 7 | that run needs a temporary output file | a subset run without `out=` stops (lines 59-60) | holds |
| 8 | it prints through Chrome, alone on the machine | script header, line 44 | holds |
| 9 | `check_outputs.R` rewrites both files whole, so rows drop | unfixed run in a fresh clone: `checks.csv` 166 to 74 rows, `checks_quarto.csv` 129 to 116 | holds; that proof also fails on the unfixed code |
| 10 | a merge by `file` keeps the 98 and 13 web rows and the row order | prototype merge in a clone: every old row unchanged and in place, only the six kableExtra rows added | holds |
| 11 | a machine without a Quarto install drops their rows | the 116 Typst PDFs are committed, so only the 13 gitignored web rows drop. Wording follows #78 and the proof names the right rows | imprecise, harmless |
| 12 | `file` is unique in both files; six #10 PDFs have no row; a merge adds them by default | read; the same run | holds |
| 13 | `write_row()` keeps the rows it did not write | `run_engines.R` lines 139-161 | holds |
| 14 | `probe_typst_columns.R` cuts at the first `^pdfs <- sort` line | lines 39-41; no other script sources `check_outputs.R` | holds |
| 15 | `rows_split()` finds "After the table:" | `helper-render.R`, the `closing` block | holds |
| 16 | **changed sentence:** row 18 and #107 "Why here": two one-script fixes, read by no package code | searched the tree: tests and docs name the scripts, none runs them | holds |
| 17 | lt 1.0 on CRAN 2026-12-19, imports `xfun (>= 0.64)` | the CRAN tarball's `DESCRIPTION` | holds |
| 18 | lt 1.0 carries what `chf_lt()` uses | its `NEWS.md`; chef's `chf_lt`, `chf_lt_output`, `chf_caption` and `chf_output` tests, the vignette and the examples all pass with lt 1.0 and xfun 0.64 from CRAN and the new `DESCRIPTION` | holds |
| 19 | lt's GitHub head moved on the same day | commit "start the next version", 2026-12-19; head is 1.0.1 | holds |
| 20 | `pak::pkg_deps()` on the branch resolves lt 1.0 from CRAN | run on `deps::.` with the edit: lt 1.0, standard. Without it: lt 1.0.1 from GitHub | holds; the proof tells the two apart |
| 21 | **changed sentence:** Posit Package Manager served 0.5 on 2026-12-19, lists 1.0 on 2026-12-20, beside CRAN | its dated snapshots for noble: 12-19 has 0.5, 12-20 and latest have 1.0; `use-public-rspm: true` in the shared workflow | holds |
| 22 | **changed sentence:** nothing to wait for before the push (#106 and section 17) | follows from 21 | holds |
| 23 | `NEWS.md` opens with 0.4.2; `DESCRIPTION` has the `Remotes:` entry and both floors | read | holds |
| 24 | `research/table-functions.md`'s Imports line is the one to update | line 43; the other mentions in `research/` and `NEWS.md` are dated history | holds |
| 25 | both forwarder issues say chef installs lt from GitHub | both open bodies (fpr#143, staticimports#23) | holds |
| 26 | `CITATION.cff` is rewritten on the merge | `update-citation-cff.yaml`: push to `main` touching `DESCRIPTION` | holds |
| 27 | Moves rows, `## Order` rows, sections and lanes | `list` shows 13 and 14 open, `next` gives #106, `lanes` prints `FREE 13 14` | holds |
| 28 | the file and the two issue bodies agree | compared sentence by sentence: touches, proofs, the gate, the constraint on `pdfs <- sort` | holds |
| 29 | nothing private in the public text | the diff's added lines searched by script for host, private-repo and local-setup words: no hit; both umbrella bodies read; the two repos named are public | holds |

Not run: the full `R CMD check` and the print tests with lt 1.0. Section 17 makes the check its own acceptance.

## Clean

No issues found.
