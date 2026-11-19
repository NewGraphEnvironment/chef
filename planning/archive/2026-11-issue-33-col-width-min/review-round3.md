# Code-check round 3, #33 (branch 33-chf-kable-a-col-width-min-outside-the-ta, 7c7355b...07a91f6)

## Checklist read

- **code-check.md**: I read the prose of all 14 H3s under `## Mechanisms`, without the table rows or evidence blocks: A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice. Not read: 24 (the standalone rules, Security, and Spreadsheets and PDFs: no tool or shape there that this diff uses).
- **code-check-r.md**: read 8: `tryCatch()` nests its handlers; `system2(stdout = TRUE)` warns on a non-zero exit; A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check`; Under `R CMD check`, tests run from a temp dir against the INSTALLED package; `paste()` with a zero-length argument; `expect_gt()` and friends take no `info` argument; A `skip_if_not()` skips only its own `test_that()` block; `tryCatch(warning = )` DISCARDS the value. Judged from the index only (the line names nothing this diff uses): 114.
- **code-check-shell.md**: read 0. The diff has no shell. Not read: 72.
- **code-check-spatial.md**: read 0. The diff has no spatial code. Not read: 94.

## Mechanism

Rounds 1 and 2 are both instances of **"One fact derived twice"** (code-check.md), which "A guard's scope, escape hatches, and remedies" also covers as a guard compared against a vendored witness. The fact is "which column indices `column_spec()` can style". kableExtra owns that fact. chef derives a second copy by reading the HTML itself, so the check is a re-implementation of a third party's behaviour. Each place where chef's reading can differ from kableExtra's is a place the copy can drift. The remedy the convention prescribes, "read it from that artifact or the code stops on divergence", is here in the form of the test "the column count is the last column column_spec() accepts". That test asks the real `column_spec()` and fails if a kableExtra release counts differently. That test is the currency check on the witness.

Below is every place the mechanism reaches, checked against kableExtra 1.4.0 (`column_spec`, `column_spec_html`, `read_kable_as_xml`, `dfs`, `xml_tpart`) and xml2 (`xml_child`, `read_xml.character`):

| point | kableExtra 1.4.0 | chef `chf_kable_ncol()` / `chf_check_col_width_min()` | agree? |
|---|---|---|---|
| parser and options | `read_html(as.character(x), options = c("RECOVER","NOERROR"))` | `read_html(paste(html, collapse = "\n"), options = c("RECOVER","NOERROR"))` | yes. `read_xml.character` takes only a single string (`check_string`), and `out` is always length 1 here, so `paste()` is the identity. NOBLANKS and HUGE are missing from both. |
| which table | `dfs(doc, "table")`: the first `<table>` in a pre-order walk, `<head>` included | `(//table)[1]` (document order) | yes (pre-order = document order) |
| which tbody | `xml_tpart(table, "tbody")`: a `tbody` that is a direct child | `/tbody[1]`, a direct child | yes for one tbody. With two tbodies, `xchildren[[which(...)]]` indexes recursively and errors for every column (probe `two_tbody`: "subscript out of bounds" at j = 1). Same "fails whatever the column" class as #41; see Notes. |
| rows | `xml_children(tbody)`: element children | `tbody[1]/*` | yes |
| cells | `xml_child(row, j)` = `xml_children(row)[[j]]`: element children, error past the end | `xml_length()` (only_elements = TRUE) | yes |
| rule over rows | every row in `all_contents_rows` for every j, so the largest j that is safe = min over rows | `min(n)` over rows that have cells | yes. Empty rows are left out deliberately (#41, accepted). |
| group header rows | `attr(kable_input, "group_header_rows")` left out | not handled | yes in practice: nothing in `chf_kable()` sets that attribute before `column_spec()` |
| include_thead | `chf_kable()` passes the default `FALSE`, so thead is never indexed | thead is read only in the fallback used for the message | yes |
| HTML vs LaTeX | `attr(kable_input,"format")`: pipe/markdown go through `md_table_parser`; html; latex; anything else warns and returns unchanged | `identical(attr(out,"format"), "html")`, read after `kable_styling()` | yes. `kable_styling()` has already turned pipe/markdown into html or latex. I probed `format = "pipe"`/`"markdown"`: counted, stops at 4 of 3. LaTeX `column_spec()` accepted 99 and 2.5, and chef stops only on 2.5 (deliberate). `"simple"`/`"rst"`: kableExtra warns and returns, chef checks only that the values are whole numbers, so nothing fails. |
| where the check reads `out` | `column_spec()` reads `out` after `footnote()` | check reads it after `kable_styling()` + `chf_pandoc_escape()`, before `footnote()` | yes. `footnote_html` adds a `<tfoot>` and leaves tbody alone, and serializing the recovered DOM and parsing it again kept every cell count the same in every probed shape (table below). |

**Differential probe.** I ran `chf_kable(shape, escape = FALSE, footnote_text = NULL | "n", col_width_min = j)` for j in 1..6, in paged and web, twice: once with the real check and once with the check replaced by a no-op (an unlocked internal binding, so the real `column_spec()` decides). The script is in the scratchpad: `/private/tmp/claude-501/-Users-airvine-Projects-repo-chef/bd06eac0-d161-4a83-a0da-e33b3f2e0631/scratchpad/r3/probe1.R`. Shapes: plain, span_every_row, td_every_row, td_one_row, th, nested table, split_row, two_tbody, tr_in_cell, close_table, `<p><table>`, tfoot_in_cell, thead_in_cell, caption_cell.

- **chef stops where `column_spec()` would succeed:** never, across 14 shapes × 2 footnote states × 2 outputs × 6 columns.
- **chef passes where `column_spec()` fails:** only at j = 1 in three shapes, where `column_spec()` (or chef before it) fails for every column:
  - `two_tbody`: the recursive `[[` in `xml_tpart`.
  - `tr_in_cell`: a body row with no cells.
  - `close_table`: `chf_kable()` errors "`x` must be a single string" even with `col_width_min = NULL`. That error is pre-existing and outside this diff.

  Each is the "fails whatever the column" class #41 holds.

**Same mechanism elsewhere in the diff.** The macOS test's list of Chrome scratch-name prefixes is a second copy of what Chrome writes. I compared it with the per-user temp dir on this machine:

| names in the dir | count | matched by the test's regex |
|---|---|---|
| `com.google.Chrome.<6>` | 1,441 | yes |
| `.com.google.Chrome.<6>` | 1,390 | yes |
| `scoped_dir<6>` | 643 | yes |
| `com.google.Chrome.chrome_chrome_url_fetcher_.<6>` | 425 | yes |
| `com.google.Chrome.chrome_chrome_Unpacker_BeginUnzipping.<6>` | 17 | yes |

None of the other names in the dir is a Chromium name. pagedown's `find_chrome()` on macOS is hard-coded to Google Chrome. `PAGEDOWN_CHROME` could point at another Chromium, and `MAC_CHROMIUM_TMPDIR` would redirect it all the same. The helper's `/tmp/chef-` prefix and the test's `^chef-` pattern come from one `tempfile("chef-", tmpdir = "/tmp")`, and `list.files("/tmp")` follows the `/private/tmp` link. They agree.

**Other checks**
- `tools:::.check_packages_used_in_tests()` on the source tree reports nothing; withr, kableExtra and knitr are declared.
- `expect_error()` and `expect_identical()` both accept `info =`.
- `withr::defer()` inside the `if` block registers on the helper's frame.

## Notes (not findings)

- `two_tbody` is a fourth shape in which `column_spec()` fails for every column. It comes from kableExtra's `xml_tpart()`, which indexes recursively with `[[` when a table has two `<tbody>` children. #41's body names zero rows, a caption of several pieces, and empty rows; it could add this shape. `chf_kable()` reaches it only through a cell under `escape = FALSE` that contains `</tbody><tbody>`. The error is kableExtra's own, not chef's, which matches the accepted scope of #41.
- `close_table` (a cell under `escape = FALSE` that closes the table) makes `chf_kable()` error "`x` must be a single string" even with no `col_width_min`. The error comes from code this branch does not touch.

## Clean
No issues found.
