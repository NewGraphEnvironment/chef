# Code-check round 3: branch 105-backlog-sweep-2026-12-19

Reviewed at 90539eb, diff `fdbb39e...HEAD`, 2026-12-20, with the bodies of #106 and #107 as edited at 15:25 UTC. Runs were made in scratch clones; nothing in this checkout but this file was written.

## Checklist read

- `code-check.md`: under `## Mechanisms`, table rows skipped, in full: "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "A shared working tree, and what generators leave in it", "A wrapper's exit is not the work", "Zero-length, empty, and unset are three different things", "One fact derived twice". In part (my output was cut short): "A guard that fails toward pass", "Restore the bug and prove the guard fires", "The probe is broken before the world is". By index line only: "Written data outlives the fix", "Serialization loses meaning silently", and the other 25 of 39.
- `code-check-r.md`: "Read-back shape must match write-back shape", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "`identical()` on two reader results tests the reader, not the file", "CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests", "`pagedown::chrome_print()` in a test leaves Chrome's scratch directories in `$TMPDIR`", "chromote waits on a private event loop, and a throw inside a paged.js hook hangs `chrome_print()`", and part of "pak Behavior". 129 of 136 by index line only.
- `code-check-shell.md`: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", and part of "`gh` CLI". 75 of 77 by index line only.
- `code-check-spatial.md`: none apply (no spatial code in the diff). 101 by index line only.
- The index's headings and first sentences were read from the copy `CLAUDE.md` carries. The diff file is byte-identical to `git diff fdbb39e...HEAD`. The changed files were read from the tree and git, not from `changed`.

index, diff and changed files read from file, with the substitutions above

## The mechanism behind the earlier findings

A sentence that says why or how something holds (a proof, a cost, a blocker, a cause) was written from a neighbouring source, such as an issue's wording, one batch member or one package repository, and never run or checked against the whole set it speaks for. The facts beside those sentences (counts, versions, line contents) were measured and held.

The set it can reach is every sentence the diff wrote. Each is listed below. "Reasoned" marks a why, how, proof or remedy, which was run where it can be run.

## Claims checked

| # | sentence | kind | source checked this round | verdict |
|---|---|---|---|---|
| 1 | Verified: 6 open issues; #103 the unplaced one; #105 the sweep's own | fact | REST issue list: those six, plus #106 and #107 filed on 2026-12-20; `unplaced` on a clone prints only #105 | holds |
| 2 | Verified: the singles' only activity was move 12's edits to two bodies | fact | `updated_at`: #12 and #36 2026-12-18, #78 2026-12-01, #80 2026-12-15; no comments | holds |
| 3 | Verified, section 18, #107: `again` is set from any "again"; the prose holds "against"; TRUE in all 49 rows | fact | `probe_caption_low.R` lines 229 and 78; the CSV; `table.csv` itself holds no "again" | holds |
| 4 | Verified, section 18, #107: `check_outputs.R` rewrites both files whole | fact | its last block; run 9 | holds |
| 5 | Verified, gate: six committed kableExtra PDFs from #10 have no row | fact | `git ls-files` against `checks.csv`: exactly six; the two sampled were added by 49fe09d (#10) | holds |
| 6 | Verified: lt 1.0 on CRAN on 2026-12-19, so #80 waits no longer | fact | CRAN `DESCRIPTION`: published 2026-12-19 | holds |
| 7 | Verified: both forwarder issues say chef installs lt from GitHub | fact | both open bodies read (fpr#143, staticimports#23); both repos public | holds |
| 8 | Verified, section 17, #106 (changed in rounds 1 and 2): Package Manager, beside CRAN, had 0.5 on 12-19 and lists 1.0 on 12-20, so nothing to wait for | reasoned | dated snapshots: 12-19 has 0.5, 12-20 has 1.0; `latest` for source, noble and jammy has 1.0; `use-public-rspm: true`; chef's check log of 2026-12-18 takes lt from GitHub and xfun 0.64 from CRAN's mirror | holds |
| 9 | Section 18, #107 (changed in round 2): a machine without the gitignored web pages drops their rows | reasoned | ran it unfixed in a fresh clone: 98 of 166 and 13 of 129 rows dropped, all web pages, no PDF row; the 116 Typst PDFs are committed | holds |
| 10 | Order row 17, #106: lt's GitHub head, which chef's checks install, has moved to the next version, the same day | reasoned | head is 1.0.1, committed 2026-12-19; `pak::pkg_deps()` on the unedited branch takes lt 1.0.1 from GitHub | holds |
| 11 | Order row 18, #107 "Why here" (changed in round 1): two one-script fixes, read by no package code | reasoned | searched `R`, `inst`, `tests`, `data-raw`, `vignettes`: one comment in a test; true of each member alone | holds |
| 12 | Section 17, #106: lt 1.0 carries what `chf_lt()` uses, the four named | reasoned | `R/chf_lt.R` 162-166 and its `lt_css()` calls; the CRAN tarball's `interactive.R` and `NEWS.md`; `test-chf_lt.R` and `test-chf_caption.R` pass on lt 1.0 and xfun 0.64 (44 tests, 279 expectations, 0 failed, 0 skipped) | holds |
| 13 | Section 17, #106: `xfun (>= 0.63)` stays since lt 1.0 requires 0.64 | reasoned | CRAN `DESCRIPTION`; resolves to xfun 0.64 | holds |
| 14 | Section 17: `NEWS.md` opens with 0.4.2; `table-functions.md`'s Imports line names the `Remotes:` entry | fact | read; line 43 is the only present-tense statement of it outside `DESCRIPTION` and `planning/` | holds |
| 15 | Section 17, #106: done when `pak::pkg_deps()` resolves lt 1.0 from CRAN | proof | ran it with the edit: lt 1.0, standard, from CRAN. Without the edit: row 10. The proof tells the two apart | holds |
| 16 | Section 17, #106: `CITATION.cff` is rewritten on the merge | reasoned | `update-citation-cff.yaml`: push to `main` touching `DESCRIPTION` | holds |
| 17 | #106: a change in lt's head failed chef's checks on 2026-12-15 with no commit in chef | reasoned | #80's body; a check run failed on move 10's branch that day and the next one passed | holds on #80's account; that run's log was not read |
| 18 | #106: #80 waited only on that release | reasoned | #80's body | holds |
| 19 | Section 18, #107: `file` is unique in both files | fact | read: 166 and 129 rows, no repeat | holds |
| 20 | Section 18, #107: `write_row()` keeps the rows it did not write | reasoned | `run_engines.R` 139-161. It also re-sorts its file, and the plan asks separately for the file's own row order | holds |
| 21 | Section 18, #107: proved by a fresh worktree run keeping the 98 and 13 web rows, changed values reported | proof | row 9: it fails on the unfixed code. The same run changed no value in any re-read row | holds |
| 22 | Section 18, #107: `probe_typst_columns.R` cuts at the first `pdfs <- sort` line, so that line stays | reasoned | its lines 39-41 | holds |
| 23 | Section 18, #107: match the closing sentence, as `rows_split()` finds "After the table:" | reasoned | `helper-render.R` 272-278; row 24's run used that match | holds |
| 24 | Section 18, #107 (changed in round 1): `none before=3 cases=row1_tall_unmarked,row1` gives FALSE then TRUE, TRUE before the fix | proof | ran it unfixed: TRUE, TRUE. Ran it with the closing sentence matched: FALSE, TRUE. In the first PDF "After the table:" is absent and "against" present; the second holds "After the table:" | holds; it fails on the unfixed code |
| 25 | Section 18, #107: that run prints through Chrome, alone on the machine, to a temporary file | reasoned | the script's header; a subset run stops without `out=` | holds |
| 26 | Section 18, #107: no research page reads `again`, here or in the two sibling results files | reasoned | no `research/*.md` names the column; the siblings are `_cases.csv` and `_fork.csv`. `probe_page_layout.R` writes a column of the same name, but its prose and table hold no other "again", so it lacks the defect | holds |
| 27 | Gate, section 18, #107: a merge by key adds the six rows unless the code leaves them out; they can be removed later | reasoned | the run in row 9 adds exactly those six | holds |
| 28 | #107 opening: `again` reads TRUE whenever the probe's prose prints | reasoned | `_cases.csv`: FALSE only at `before` 0 for the case whose closing sentence is lost; row 24 | holds |
| 29 | Moves and Order rows 13, 14, 17, 18; section numbers; Touches paths | fact | on a clone `next` gives #106 and `lanes` prints `FREE 13 14`; every path exists | holds |
| 30 | #78 and #80 leave the singles; #12 and #36 stay | fact | read against `fdbb39e` | holds |
| 31 | `planning/backlog.md` and the two umbrella bodies agree | reasoned | compared: touches, proofs, gate, constraint on `pdfs <- sort`, Package Manager sentence | holds |
| 32 | nothing private in the public text | fact | the diff's added lines searched by script for host, home-path, login and private-repo words; both umbrella bodies read | holds |

Not run: the full `R CMD check` and the print tests on lt 1.0 (section 17 makes the check its own acceptance), and the merge by `file`, which is not written yet. Taken from the plan's record, not re-checked: `research_check.sh` flagging no file, and the searches of other repos.

## Clean

No issues found.
