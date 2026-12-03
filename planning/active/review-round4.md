# Code check round 4 (#88): enumeration of claims

## Checklist read

- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies, read in full; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice). Their evidence tables were not read. Not read: the 25 H3s under Rules that stand alone, Security and Spreadsheets and PDFs, beyond their index lines.
- `code-check-r.md`: read 3 (Under `R CMD check`, tests run from a temp dir against the INSTALLED package; A `data-raw/` script must load the source tree, not the installed package; CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests). Not read: 133.
- `code-check-shell.md`: read 0 of 77 (the diff has no shell).
- `code-check-spatial.md`: read 0 of 101 (index lines only; the build drops geometry with `sf::st_drop_geometry()` and does nothing spatial).

## Enumeration

Measured 2026-12-03 in a detached worktree at 24d7841 (since removed), with `pkgload::load_all()`. The set is every `+` line of the diff that is prose, a comment, a string shown to a reader or a `stopifnot`/`expect_*` condition, grouped into 85 claims, plus the copies elsewhere in the repo of facts the branch changed.

| # | claim (file:line, brief) | source of truth | verdict |
|---|---|---|---|
| 1 | NEWS.md:3 "120 stream inventory sample sites" | the CSV, read back | holds: 120 |
| 2 | NEWS.md:3 "`fiss_sample_sites.csv`, 11 columns" | the CSV | holds: 11 |
| 3 | NEWS.md:3 "under the Open Government Licence – British Columbia" | catalogue API `package_show?id=stream-inventory-sample-sites` | holds: `license_title` "Open Government Licence - British Columbia" |
| 4 | NEWS.md:3 PSCIS "the catalogue lists as Access Only" | catalogue API `pscis-assessments` | holds: "Access Only" |
| 5 | NEWS.md:3 "The examples, README and Get started article read it" | grep of `system.file("testdata"` | holds: chf_kable/chf_lt/chf_lt_output examples, README.Rmd and chef.Rmd read fiss; no reader of the PSCIS file left outside tests |
| 6 | NEWS.md:3 tests "check chef's estimates against browser measurements of those rows" | tests | holds: test-chf_kable.R:449, :957, :974; `read_pscis()` called 63 times |
| 7 | R/chf_font.R:19-20 "11 columns ... fit ... up to about 11 px" | `chf_kable_width()[["page"]]` | holds: crosses 589 px at 11.13 px (582.8 px at 11, 607.2 at 11.5) |
| 8 | R/chf_font.R:20-21 "a larger size lets words break mid-word to fit" | `chf_kable_fit()` | holds: page width over 589 px warns and adds `chf-kable-wrap`; the test warns at 12 px |
| 9 | R/chf_font.R:22-23 citation of `research/table-pdf-sizing.md` "Type scale" | that section | holds for the caption sentence it follows (16 px kableExtra caption) |
| 10 | R/chf_kable.R examples `[1:5, c(1:3, 5, 7)]` | the CSV | holds: id, gazetted name, survey date, channel width, gradient |
| 11 | R/chf_kable.R example footnote "Channel width in m, gradient in percent." | catalogue column comments | holds: "in metres"; "as a percentage" |
| 12 | R/chf_kable.R, R/chf_lt.R, R/chf_lt_output.R captions and ids | the CSV | holds |
| 13-16 | man/chf_font.Rd, chf_kable.Rd, chf_lt.Rd, chf_lt_output.Rd | roxygen | holds: same text |
| 17 | README alt "stream inventory sample sites, eleven columns wide, its rows kept whole" | man/figures/README-paged.png, viewed | holds: Table 1.1, 11 columns, rows whole |
| 18 | README caption "first page of a 120-row table" | provenance file, PNG | holds |
| 19 | README "a few of the bundled sample sites, with no scroll box" | README.Rmd chunk | holds: `[1:3, ...]`, `scroll = FALSE` |
| 20 | README.md printed rows (17305 PHILLIPS RIVER 2000-09-06 18.07 2.33; 17306 ... 13.60 5.67; 17423 MALLARD CREEK 1998-08-22 2.42 10.75) | CSV rows 1-3 | holds |
| 21 | README Data: link `stream-inventory-sample-sites`, OGL | catalogue API | holds |
| 22 | testdata_fiss.R:3-4 record `e616864b-...`, `WHSE_FISH.FISS_STREAM_SAMPLE_SITES_SP`, OGL | catalogue API | holds: id and object_name match |
| 23 | testdata_fiss.R:8 long, wide (11 columns), cells of 600+ characters | CSV, provenance | holds: 11 table pages, 11 columns, 3 comments of 600+ |
| 24 | testdata_fiss.R:8-10 fits at 9 px and not at 12 px, "as chf_font()'s documentation says" | widths | holds: 485.2 / 631.6 |
| 25 | testdata_fiss.R:10-12 13 columns "need 603 px or more at 9 px" | planning/active/findings.md width table | holds per findings (620.5; 602.6 with comment words of 12 characters or fewer); not re-measured, since the dropped columns are not bundled |
| 26 | testdata_fiss.R:28 AGENCY_NAME used to leave out the author's surveys, then dropped | code, findings (45 sites) | holds |
| 27 | testdata_fiss.R:36 "The catalogue writes line breaks as CRLF; read.csv() drops the CR" | probe: `write.csv` of "x\r\ny" | holds: the file keeps 1 CR, `read.csv()` returns none (nchar 3) |
| 28 | **testdata_fiss.R:41 "A measurement outside these ranges is one of the layer's placeholders (99999, 999, -1)"** | the live layer, 68,842 rows, through bcdata | **does not hold**: POOL_DEPTH has 4,149 values over 20 (681 distinct; 30 ×90, 25 ×60, 40 ×53); SURVEYED_LENGTH has 718 zeros; CHANNEL_WIDTH has 31 zeros and values from 0.01 to 0.09; GRADIENT has 104.33, 116.43 and 130 |
| 29 | testdata_fiss.R:50-51 URL / email / word-over-30 rationale | CSV | holds: 0 URLs, 0 emails, longest word 19 |
| 30 | testdata_fiss.R:56 the names the figures' split check reads | vignette_paged.R `read_fiss()` | holds: the same transform |
| 31 | testdata_fiss.R:62-63 shortest 600+, the median, the longest up to 1,500, "about the PSCIS table's longest (1,495), so its row fits a page at 9 px" | fixture; CSV; test 3 | holds: PSCIS max 1,495; picked 601 / 713 / 1,391; no tall-row warning at 9 px |
| 32 | testdata_fiss.R:64 the rest are the first sites by id with a comment under 600 | CSV | holds: sorted by id |
| 33 | testdata_fiss.R:64-67 a row with no word of its own beyond the next row's and the header's leaves the pool | `rows_split_blind()` | holds for rows 1-119; the last row is never examined (finding 2); the artifact holds (row 120 has 38 words the header lacks) |
| 34 | testdata_fiss.R:67-68 a split moving only shared words goes unseen (#89) | issue #89 title | holds |
| 35 | testdata_fiss.R:82-83 checks run on the file "read back the way the examples read it" | probe | holds: `identical()` of the examples' read and the script's read is TRUE; 0 non-ASCII bytes |
| 36 | testdata_fiss.R:83-84 the widths are the header with its widest row, "which chf_kable() warns on" | chf_kable.R `chf_kable_fit()` | holds: `chf_width_need(m)[["page"]]` |
| 37 | testdata_fiss.R stopifnot: 120 rows, 11 columns, no NA, three of 600+, no blind row | CSV | holds |
| 38 | testdata_fiss.R stopifnot `width(9) < 589, width(12) > 589` | widths | holds: 485.2 / 631.6 |
| 39 | vignette_paged.R:3 "the bundled 120 stream sample sites" | CSV | holds |
| 40 | vignette_paged.R:23 read from the source tree, with the names a report prints | code | holds |
| 41 | **vignette_paged.R:61 "id_fiss and cols_text_fiss come from the helper, as the table's build reads them"** | grep of data-raw | **does not hold for `id_fiss`**: testdata_fiss.R reads `cols_text_fiss` only |
| 42 | vignette_paged.R:64-65 caption and intro sentence | PNG | holds: "Table 1.1: Stream inventory sample sites.", "Table 1.1 lists the sites." |
| 43 | vignette_paged.R provenance field `cols` | provenance file | holds: 11 |
| 44 | inst/testdata/README.md "120 ... with a site comment" | CSV | holds: 0 empty |
| 45 | inst/testdata/README.md "surveyed 1997 to 2001" | CSV | holds: 1997-08-16 to 2001-10-02 |
| 46 | inst/testdata/README.md "11 columns: the site, its stream, the survey date, the channel measured there and the surveyor's comments" | CSV names | holds |
| 47 | inst/testdata/README.md "Three comments are 600 characters or longer" | CSV | holds: 3 |
| 48 | inst/testdata/README.md source, `WHSE_FISH...SP`, "retrieved 2026-12-03", OGL | API; the CSV's last commit (f018c26, 2026-12-03) | holds |
| 49 | inst/testdata/README.md "Produced by data-raw/testdata_fiss.R" | repo | holds |
| 50 | five probes now read `research/table-engine/table.csv` | md5 | holds: same md5 as the fixture (the former bundled file) |
| 51 | **probe_type_scale.R:10-11 "the bundled test table (research/table-engine/table.csv, 120 rows)"**, with the unchanged copies probe_caption_low.R:8 and probe_lt_gaps.R:6 ("bundled PSCIS test table") | `.Rbuildignore` (`^research$`), inst/testdata | **does not hold**: no PSCIS table is bundled after this branch; 120 rows, 13 and 9 columns hold |
| 52 | fixtures/README.md "120 ... assessed since 2019, 13 columns" | fixture | holds: 2019-06-04 to 2025-04-01, 13 |
| 53 | fixtures/README.md "Three assessment comments are 600 characters or longer" | fixture | holds: 3 |
| 54 | fixtures/README.md source and "retrieved 2026-11-12" | deleted testdata_pscis.R:3-4 | holds |
| 55 | fixtures/README.md "many of them check chef's width and height estimates against Chrome's measurements ... and which hung" | test-chf_kable.R | holds: :435-480, :957, :974 |
| 56 | fixtures/README.md "same file as research/table-engine/table.csv, built by make_table.R" | md5; make_table.R:59 | holds |
| 57 | helper-render.R:21 "The 120-row PSCIS test table (fixtures/README.md)" | fixture | holds |
| 58 | helper-render.R:43-44 caption and intro "which the PSCIS tests match" | test-chf_kable.R:1149-1152, :1215 | holds |
| 59 | helper-render.R `stopifnot(!grepl("'", caption))` | callers | holds: neither caption has one |
| 60 | helper-render.R:226-227 the defaults are the PSCIS table's | code | holds |
| 61 | helper-render.R:227-228 a split is seen only through words of the earlier row that the next row and the header lack, in the part that moved | `rows_split()` `only_prev`, `above` | holds |
| 62 | **helper-render.R:228-230 "rows_split_blind() gives the rows with no such word anywhere"** and the claim that testdata_fiss.R builds the table "with none" | helper-render.R:246 | **does not hold for the last row**: `seq_len(nrow - 1)` never examines it, while `rows_split()` checks the last row against the header alone; the artifact holds (38 words) |
| 63 | helper-render.R:231-232 shared-word splits go unseen (#89) | #89 | holds |
| 64 | helper-render.R:233 "The example table's (inst/testdata/fiss_sample_sites.csv), for the data-raw scripts" | data-raw | holds |
| 65 | test-chf_lt.R:730 "The test table's own names, which cannot wrap" | fixture | holds, as before |
| 66 | test-testdata.R:1 header comment | repo | holds |
| 67 | test-testdata.R test 1: title and its 5 expectations | CSV | holds; passes |
| 68 | test-testdata.R test 2: title "up to 11 px, as chf_font() says" and its 4 expectations | widths | holds: 485.2, 582.8, 607.2, 631.6; passes |
| 69 | test-testdata.R test 2 comment "which chf_kable() warns on" | `chf_kable_fit()` | holds |
| 70 | test-testdata.R test 3: title and comment "neither too wide nor too tall" | `chf_kable_fit()` width and height checks | holds; passes (NOT_CRAN=true) |
| 71 | chef.Rmd: what the table holds | CSV | holds |
| 72 | chef.Rmd `stopifnot(nrow == 120, ncol == 11)` and "120 rows and 11 columns" | CSV | holds |
| 73 | chef.Rmd provenance `rows` and `cols` checks | provenance file | holds: 120 / 11 |
| 74 | chef.Rmd `stopifnot(n_pages == 11)` and "on 11 pages" | provenance `table_pages: 3-13` | holds |
| 75 | chef.Rmd captions, `\@ref(tab:sites)` and the `sites` label | Rmd | holds |
| 76 | chef.Rmd closing source sentence | API | holds |
| 77 | provenance `commit: f018c26` | `git diff f018c26 HEAD` | holds: since then only comments in helper-render.R and testdata_fiss.R changed; CSV unchanged |
| 78 | provenance `chef: 0.2.0`, `pagedown: 0.25` | DESCRIPTION; installed | holds |
| 79 | provenance `pdf_pages: 13`, `table_pages: 3-13` | the article's check; PNGs on the branch (6e4eded) | consistent; not re-rendered |
| 80 | copy: research/table-pdf-sizing.md:49, the 13-column table fits to about 9.75 px | PSCIS fixture, measured | holds: 9.81 px, the PSCIS table, not the bundled one |
| 81 | copy: chf_kable.R:337 "the 13-column test table at 11 px printed 44 pages" | the PSCIS fixture | holds: "test table" is still PSCIS |
| 82 | copy: CLAUDE.md | grep | no copy of a changed fact |
| 83 | copy: planning/active/progress.md Phase 2 (604, 720, 1,398; 1998-07-30) | a0ddf64's CSV; the round-1 entry | holds as a dated log: in-memory counts at a0ddf64, which the round-1 entry corrects (601 / 713 / 1,391) |
| 84 | copy: progress.md round 2 "read by both data-raw scripts" | grep | `id_fiss` is read by one; planning text, same fact as #41 |
| 85 | #88 and #89 cited by the branch | `gh issue view` | holds: both titles are about this work |

Set size: 85 claims. 81 hold, and 4 do not (#28, #41, #51, #62).

## Findings

- **[severity: fragile]** data-raw/testdata_fiss.R:41: "A measurement outside these ranges is one of the layer's placeholders (99999, 999, -1)" is a claim about the source layer, and the layer contradicts it. Read live on 2026-12-03 (68,842 sites), the values outside the ranges include 4,149 POOL_DEPTH values over 20 in 681 distinct values (most often 30, 25 and 40, which look like centimetres, not placeholders), 718 SURVEYED_LENGTH zeros, CHANNEL_WIDTH zeros and values from 0.01 to 0.09, and GRADIENT values of 104.33, 116.43 and 130. The filter only narrows a sample, so the shipped CSV is unaffected (its POOL_DEPTH maximum is 2.71). But the sentence tells a reader that the ranges remove only placeholders, while they also remove real values and values in other units.
  - **Rule:** code-check.md, "A guard that fails toward pass" ("A comment stating a property is an unexecuted claim ... execute it over the population it quantifies over"); code-check.md, "A guard's scope, escape hatches, and remedies" (a literal that is a fact about a third party is read from the artifact).
- **[severity: fragile]** tests/testthat/helper-render.R:246 (claimed at :228-230, and relied on at data-raw/testdata_fiss.R:64-66 and in its read-back `stopifnot`): `rows_split_blind()` loops over `seq_len(nrow(tab) - 1)`, so it never examines the last row. Yet its comment says it "gives the rows with no such word anywhere", and the build says the table has none. `rows_split()` does check the last row: on the page after the last table page, `first_row` is NA, so the row is compared with the header alone. It is blind there exactly when every one of its words is in the header, and `rows_split_blind()` cannot report that case. Today's table holds (row 120 has 38 words the header lacks), so this is the guard's scope being narrower than its sentence, not a defect in the CSV.
  - **Rule:** code-check.md, "A guard's scope, escape hatches, and remedies" (pin scope against its source of truth: here `rows_split()`'s own last-row branch).
- **[severity: fragile]** data-raw/vignette_paged.R:61: "id_fiss and cols_text_fiss come from the helper, as the table's build reads them". The build (data-raw/testdata_fiss.R) reads `cols_text_fiss`, through `rows_split_blind()`, and never reads `id_fiss`, which only vignette_paged.R reads. So the stated reason does not hold for `id_fiss`. The same wording is in planning/active/progress.md, round 2 ("read by both data-raw scripts").
  - **Rule:** code-check.md, "A guard that fails toward pass" (a comment stating a property is an unexecuted claim).
- **[severity: fragile]** research/table-engine/probe_type_scale.R:10-11, a line this branch changed, says "the bundled test table (research/table-engine/table.csv, 120 rows)". The unchanged copies at research/table-engine/probe_caption_low.R:8 ("prints the bundled table") and research/table-engine/probe_lt_gaps.R:6 ("the bundled PSCIS test table") say the same. After this branch no PSCIS table is bundled: `inst/testdata/` holds the FISS table, `research/` is `^research$` in `.Rbuildignore`, and the PSCIS copy is a test fixture. A reader of these probes is told they print the package's bundled table, which is now a different table.
  - **Rule:** code-check.md, "Documentation Staleness"; code-check.md, "Written data outlives the fix" ("When a derived value changes, enumerate every artifact quoting it").

Index, diff and changed files read from file.
