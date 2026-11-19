# Code-check round 2 on #33 (branch diff 7c7355b...67fb099)

## Checklist read

- **code-check.md** (Mechanisms prose, `|` rows skipped): read in full: "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "A shared working tree, and what generators leave in it", "A wrapper's exit is not the work" (first half), "Zero-length, empty, and unset are three different things", "One fact derived twice". Read only by their bold lead sentences: "The probe is broken before the world is", "Written data outlives the fix", "Serialization loses meaning silently". Not read: the "Rules that stand alone", Security and Spreadsheets sections (index lines only, none applies).
- **code-check-r.md**: read "A replacement function on an `xml_missing` node is a silent no-op", "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires", "`tempfile()` lives in the session tempdir, so a path printed in an error names a file R is about to delete", "`expect_gt()` and friends take no `info` argument", "`$` on a list partial-matches, so a longer sibling key answers for a missing one". Also checked against its index line only: "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared" (withr is in Suggests). About 180 headings not read.
- **code-check-shell.md**: none read. The diff has no shell code, only one `system2("getconf", ...)` call.
- **code-check-spatial.md**: none read. Nothing spatial is in the diff.

## What I probed

I built HTML kables the way chf_kable() does before the check (kable, then kable_styling, then chf_pandoc_escape). For each one I compared `chf_kable_ncol()` with the set of columns `kableExtra::column_spec(width_min =)` accepts, using kableExtra 1.4.0. The script is `/private/tmp/claude-501/-Users-airvine-Projects-repo-chef/bd06eac0-d161-4a83-a0da-e33b3f2e0631/scratchpad/r2/probe.R`.

| case | chf_kable_ncol | column_spec accepts |
|---|---|---|
| plain 3 columns | 3 | 1-3 |
| row.names = TRUE | 4 | 1-4 |
| col.names = NULL | 3 | 1-3 |
| one column; one row; bare vector; matrix without names | agree | agree |
| escape = FALSE `<td>` in one row (test fixture) | 3 | 1-3 |
| escape = FALSE `<th>` in a body cell | 3 | 1-3 |
| escape = FALSE nested `<table>` in a cell | 3 | 1-3 |
| escape = FALSE `</tr><tr>` split | 1 | 1 |
| escape = FALSE `colspan` cell in one row | 3 | 1-3 |
| **escape = FALSE `colspan` cell in every body row** | **3** | **1-4** |
| **escape = FALSE empty `<tr></tr>` in the body** | **1** | **none** |

I also ran the new non-print tests on their own: 49 expectations, all pass.

## Findings

- **[severity: fragile]** R/chf_kable.R:243-250 (`chf_kable_ncol()`): the count reads `chf_kable_cells()`, which drops every cell with `colspan > 1` (R/chf_kable.R:475-477). That helper was written for the width estimate. kableExtra 1.4.0's `column_spec_html()` uses `xml_child(xml_child(tbody, i), j)` instead, which indexes every element child of each body `<tr>`, spanning cells included. So the two counts disagree once a body row's cells are not all single-span. This only happens with escape = FALSE HTML, the same input class as the `<td>` fixture the branch already tests.
  - When every body row carries a `colspan` cell, the check undercounts and stops on a column column_spec styles. `chf_kable(data.frame(a = c("x</td><td colspan=\"2\">q", "y</td><td colspan=\"2\">q"), b = 1:2, c = 3:4), escape = FALSE, col_width_min = 4)` stops with "from 1 to 3 ... got 4", yet `column_spec(column = 4)` on the same kable succeeds and writes `min-width`. That is a refusal of valid input that worked before the branch.
  - A body row with no single-span cells (all spanning, or an empty `<tr>`) drops out of `table(k$row[use])` entirely. The check then overcounts and passes a column column_spec rejects, so kableExtra's unhelpful error from #33 comes back.
  - Counting element children per body row, as kableExtra does, makes the two agree on every case above: for example, `min(xml2::xml_length(xml2::xml_find_all(table, "./tbody/tr")))`, with the header fallback kept for no body rows.
  - Low likelihood: it needs hand-written HTML structure in cells.
  - **Rule:** code-check.md "One fact derived twice"

Nothing else found. Specifically:
- The type check correctly rejects NA, NaN, Inf, logical, character, list, factor and Date values, and `numeric(0)` passes as a no-op.
- The check runs after `chf_pandoc_escape()`, which only wraps cell text in a `<span>`, and before `footnote()`, whose `<tfoot>` column_spec does not index. So the ordering is right.
- In the macOS helper, `withr::defer()` runs in the helper's own frame. The socket path under `/tmp/chef-<hex>` is about 63 bytes, under the 104-byte cap. withr is declared in Suggests.
- The research and README text names no host or private repo.
