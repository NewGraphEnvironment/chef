# Code check, round 1: branch diff against origin/scaffold (#54)

## Checklist read

- **code-check.md**: read the prose of all 14 H3s under `## Mechanisms` ("A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "A shared working tree, and what generators leave in it", "A wrapper's exit is not the work", "Zero-length, empty, and unset are three different things", "The probe is broken before the world is", "Written data outlives the fix", "Serialization loses meaning silently", "One fact derived twice"), skipping table rows and evidence blocks. Index only for the 29 other headings (Rules that stand alone, Security, Spreadsheets and PDFs); none names a tool or shape this diff uses beyond "Documentation Staleness", read from the index.
- **code-check-r.md**: read in full "Tests that silently do not run", "A `skip_if_not()` skips only its own `test_that()` block", "`expect_gt()` and friends take no `info` argument", "`$` on a list partial-matches, so a longer sibling key answers for a missing one", "`paste()` with a zero-length argument returns length ONE, not zero", "`strsplit()` drops a trailing empty field, so a trailing separator vanishes", "One very long table cell hangs paged.js, and it presents as a Chrome timeout", "`\<` and `\>` are word boundaries in R's default regex, not escaped `<` and `>`", "`sub()` takes one replacement, not one per element", "A library call that dispatches on a global option is not a pure function", "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks". The index for the other 118; "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared" was checked against DESCRIPTION from its index line (xml2, knitr, kableExtra are Imports; withr and pdftools are Suggests).
- **code-check-shell.md**: no sections read (0 of ~110). The diff has no shell.
- **code-check-spatial.md**: no sections read (0 of ~140). The diff has no spatial code.

## Findings

- **[severity: fragile]** R/chf_kable.R:523-531 (`chf_style_cells()`): the walker misses a cell's existing `style` attribute when it spans a line or is written in capitals, and adds a second `style="min-width: ...; "` after it. The browser uses the first attribute and drops the duplicate, so col_width_min's minimum (and #50's floor) is lost on that cell without any warning. Two causes. The pattern `(\sstyle\s*=\s*)(["'])(.*?)\2` runs with `perl = TRUE`, where `.` does not match a newline. And `\sstyle` is case-sensitive, while HTML attribute names are not. Such a cell can only come from a cell under `escape = FALSE`, which is the "bare" shape the identity guard covers, and kableExtra's `column_spec()` merges both correctly. So on those inputs this is a regression from what column_spec() wrote. Probed on HEAD (`pkgload::load_all()` in a detached worktree):
  - `chf_style_cells("...<td style=\"color:red;\n font-weight:bold;\">b</td>...", 2, style = "min-width: 1in; ")` gives `<td style="color:red;\n font-weight:bold;" style="min-width: 1in; ">`.
  - `<td STYLE="color:red;">` gives `<td STYLE="color:red;" style="min-width: 1in; ">`.
  - Through `chf_kable(d, escape = FALSE, col_width_min = 2)` with a cell `<td style="color:red;\n x:y;">q`, chef writes `x:y;" style="min-width: 1.0in; ">q`, while `kableExtra::column_spec(..., 2, width_min = "1.0in")` writes `x:y;min-width: 1.0in; ">q`.
  - Fix: start the pattern with `(?is)` (or use `[\s\S]*?`). The class branch at :535 has the same case-sensitivity, but nothing in production passes `cls`.
  - **Rule:** code-check-r.md "`\<` and `\>` are word boundaries in R's default regex, not escaped `<` and `>`" (its `perl = TRUE` `.` paragraph) ; code-check.md "A fixture that cannot reach the failure mode" (the identity guard's `bare` case has a one-line, lower-case style)

## Considered and not raised

- A col_width_min column whose `width_min` chef cannot read in px (a `%`) gets no chef floor on its body cells. Its only minimum is then the caller's percentage, which Chrome may not honour on a table cell, so that column could still narrow toward a letter in a wrapped table. This follows the settled design (the caller's min-width is the body cells' only one), and its Chrome behaviour was not measured here, so it is not raised as a bug.
- `width_min = NULL` now writes `min-width: ; ` where `column_spec()` wrote nothing. The browser drops the invalid declaration, so nothing changes in print.
- `planning/active/task_plan.md` Phase 1 still describes the dropped pick design: "picks a strict subset of the columns", unpicked cells carry no `min-width`, and the stylesheet applying "to `chf-kable-break` cells only". Those boxes are ticked, but the tests that landed check the floor on every cell. This is a planning-record mismatch rather than a code defect; the Validation box "PWF checkboxes match the landed work" is where it gets settled before the archive.
- Checked with no issue found:
  - **Zero-length paths:** `cols` empty, `setdiff(cols, own)` empty, `m` NULL, no body rows, `broken = integer()` in `chf_width_need()`.
  - **Column counting:** the walker, `chf_kable_cells()` and `chf_kable_ncol()` count columns by the same element position.
  - **Footer and nesting:** the footer and nested tables are skipped; on a multi-piece caption the floor goes on the inner table at the body's px (probed: `min-width: 33.33px`).
  - **Floor arithmetic:** `chf_kable_floor()` is monotone and rounds down before `sprintf("%.2f")`, which ignores OutDec.
  - **Old signature:** removing `wrap` from `chf_kable_height()` left no caller passing it by position (tests, probe_browser_fit.R).
  - **Test arguments:** no `info =` reaches an `expect_gt`/`expect_lte`.
