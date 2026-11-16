# Code check, round 3 (#10)

## Checklist read

- code-check.md: 8 of the 14 H3s under `## Mechanisms`, prose read in full (table rows skipped): "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "A shared working tree, and what generators leave in it". Not read: the other 6 Mechanisms H3s ("A wrapper's exit is not the work" onward), all 13 "Rules that stand alone" and the Security and Spreadsheets/PDFs sections. Their index lines name no tool or shape this diff uses.
- code-check-r.md: the index only. No full section read, because no index line names a shape the round-2 fix or this round's findings depend on. I checked the index-level shapes against the code: `strsplit()` trailing field, `[[`/`[` on named vectors, `paste()` zero-length, `sub()` replacement, `\<`/`\>`, `on.exit()`, "One very long table cell hangs paged.js". None of them applies. The other ~150 headings were not opened.
- code-check-shell.md, code-check-spatial.md: index only. Nothing in the diff is shell or spatial. No headings read.

## Findings

- **[severity: bug]** R/chf_kable.R:235-285 (`chf_kable_width()`), with `chf_unbreakable()` at 298-334. pandoc runs its whole Markdown reader over the text of every cell in the kable's raw HTML (`markdown_in_html_blocks`), not just the abbreviation join of the `smart` extension. A cell that begins with a list marker comes out of pandoc as a list. The `<ul>`/`<ol>` padding (40 px) is then laid out inside the cell. chef measures the text as knitr wrote it, so it reads that column 30 to 116 px narrower than Chrome lays it out. This is the direction that suppresses the warning and the `chf-kable-wrap` class on a table that can hang `chrome_print()`. Measured end to end: each value went through `knitr::kable(format = "html")`, then `kableExtra::kable_styling()`, then a `pagedown::html_paged` render with pandoc 3.9.0.2. Headless Chrome 157 then measured the min-content width of every `td`'s content at 12 px Helvetica, set beside `chf_unbreakable()` + `chf_text_px()` on the same cell. The probe is in the scratchpad (`p3/probe.R`) and is not committed.

  | cell as written | pandoc writes | Chrome px | chef px | chef − Chrome |
  |---|---|---|---|---|
  | `-` | `<ul><li></li></ul>` (a bullet in place of the dash) | 40.0 | 4.0 | −36.0 |
  | `+` | `<ul><li></li></ul>` | 40.0 | 7.0 | −33.0 |
  | `- x`, `* note`, `+ 5` | `<ul><li>…</li></ul>` | | | −40.0, −40.0, −39.7 |
  | `1. Culvert replaced`, `1) one`, `(1) one` | `<ol>` | | | −40.0 |
  | `a) gravel`, `i. one` | `<ol>` lower-alpha / lower-roman | | | −40.7, −40.0 |
  | `2019. Next`, `10. x` | `<ol start="2019">`, `<ol start="10">` | | | −34.7, −29.3 |
  | `1.`, `2. ` | empty `<ol>` | 40.0 | 10.0 | −30.0 |
  | `- - -`, `* * *` | three nested `<ul>` | 120.0 | 4.0 | −116.0 |

  Each affected column is wider by that amount, so several such columns add up. For scale, the nearest table that printed cleanly sits 29 px under the limit. The fixture cannot reach this: the bundled tables (`inst/testdata/pscis_assessments.csv`, `research/table-engine/table.csv`) hold 1560 cells each, and none starts with a list marker. The reports' own NA placeholder, `knitr.kable.NA = '--'` (56 uses across the local report repos), is not hit. pandoc turns it into an en dash, which reads 1.3 px narrower than chef measures, so chef errs wide by that much. The same input also changes what the table prints: a `-` cell shows a bullet, and `1. Culvert` loses its `1.` into a list marker. That part predates the branch (`fpr_kable()` writes the same HTML). It is a decision about the HTML more than about the model. If the kable's HTML reached pandoc as a raw block (```` ```{=html} ````), pandoc would not touch the text, and the abbreviation join could come out of the model as well. Bookdown's `(#tab:)` numbering would need re-checking before taking that route.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A fixture that cannot reach the failure mode"

## The mechanism

I confirm your reading, with one correction. chf_kable_width() measures the kable's HTML as knitr wrote it, as a stand-in for the HTML Chrome lays out. Two external systems sit between those two artifacts, and each defect in rounds 1 to 3 is a place where chef's model of one of them was calibrated on the one bundled table and failed on input that table does not contain.

The correction is to the scope of the pandoc member. It is not "pandoc's `smart` extension and any other rewriting". pandoc parses each cell as Markdown: block structure (lists, which is this round's finding), inline markup (emphasis, code, sub/superscript, strikeout, links, math, citations, backslash escapes), autolinks, and `smart` (quotes, dashes, ellipses, abbreviations). `smart`'s abbreviation join is one member of about a dozen.

The other external transformations hold up well. On 54 strings of two marks in sequence, which the 288-string probe never tried, the break model reads 43 within 0.8 px of Chrome. It reads 9 wide (+3 to +10 px: the M stand-in, a soft hyphen beside a hyphen, `abc?-def`) and 2 narrow: `--abc` (pandoc's dash, −6.7 px) and `-été` (−4.0 px). R's Latin-1 Helvetica metrics agree to within 0.4 px on accented, symbol and capital-letter text.

## Enumeration: every transformation between `knitr::kable()`'s HTML string and Chrome's glyphs

"p3" is my end-to-end probe, described in the finding (kable → kableExtra → `pagedown::html_paged` / pandoc 3.9.0.2 → Chrome 157, 12 px Helvetica, min-content per cell). Diffs are chef − Chrome at 12 px. A negative diff means chef reads narrow, which is the dangerous direction.

| member | modelled? | measured how | agree? |
|---|---|---|---|
| knitr's HTML escaping (`&`, `<`, `>`) and xml2's entity decoding | yes (xml2 decodes) | p3: `a&b`, `A&B-C`, `<5`, `>10` | yes (0.0) |
| `<br>` in a cell (escape = FALSE) | yes (as `\n`, no join across it) | round-2 test; pandoc 3.9.0.2 on `e.g.<br>Ford` and `e.g.\nFord` | yes. One exception: `e.g. <br>Ford`, with a space before `<br>`, is joined by pandoc (`e.g.&nbsp; <br>`), so chef reads it 3.3 px narrow. Trivial. |
| HTML white-space collapse, tabs, double spaces | yes | p3: `dbl  space`, `tab\there`, `Mr.  Twospaces` | yes (−0.9 at most) |
| pandoc block Markdown in a cell: list markers `-` `+` `*` `1.` `1)` `(1)` `a)` `i.` `2019.` | **no** | p3 (table in the finding) | **no: −29 to −116 px** (the finding) |
| pandoc block Markdown, other: `#`, `>` (escaped), indented code, `***`, `---`, `[ ]` | no | p3 | yes. `# 5`, `#5`, `> 5`, `    code`, `***` and `[ ] todo` stay text (0.0). `---` becomes an em dash (0.0). |
| pandoc inline: emphasis, strong, strikeout, sub/superscript, links | no | p3: `*emph*`, `**bold**`, `~~strike~~`, `H~2~O`, `m^3^/s`, `[a](b)` | no, but chef errs wide: +8 to +28 px |
| pandoc inline: code spans (monospace) | no | p3: `` `code_value_long` `` | no: −6.9 px (rare in data) |
| pandoc inline: backslash escapes, math, citations, bare URL and e-mail autolinks | no | p3: `a\_b`, `\*x`, `$x^2$`, `\(x\)`, `@smith2020`, `x [@smith2020]`, URL, e-mail | yes or wide: −0.6 to +3.3 px. Citations stayed literal because there is no bibliography. With citeproc they become author-year text that breaks at spaces, which errs wide. |
| `smart`: abbreviation join (80 abbreviations) | yes | R1/R2 tests; p3: `St. (Mary)`, `e.g. 'x'`, `e.g. -5`, `No. 5`, `fig. 3a`, `Fig. 3`, `e.g., foo`, `(Ltd.) Electrofishing`, `"Ltd." foo` | yes (≤0.5 px). pandoc has no letter lookahead, so `St.&nbsp;(Mary)` is joined, and chef joins it too. The list was taken from 3.9.0.2 only; RStudio's bundled pandoc 3.6.3 was not checked. |
| `smart`: quotes and apostrophes (`"` `'` to curly) | no | p3: `Smith's`, `O'Brien's`, `"Ford"`, `'quoted'`, `abc-'def'` | yes (−0.8 to +0.4 px) |
| `smart`: `--` and `---` to en and em dash | no | p3: `2019--2020`, `a---b`, `range 5--10`, `--abc`, `--` (the NA placeholder) | mostly wide (+1.3 to +28 px, because Chrome breaks after the dash). One narrow case: `--abc`, which becomes `–abc` and is kept whole by Chrome, reads −6.7 px. |
| `smart`: `...` to an ellipsis | no | p3: `etc...`, `Wait...`, `abc...def` | `…` at the end of a word reads −2.0 px. Mid-word reads +14.7 px. |
| kableExtra `kable_styling(font_size)` | yes (`chf_font_px`) | tests; results_table_width.csv | yes |
| kableExtra `column_spec(width_min)` | yes (body cells, content box) | results_table_width.csv rows 17-18 | yes (+0.7 to +0.8 px) |
| kableExtra `footnote()` | yes (tfoot is excluded) | code reading | yes |
| kableExtra styling a caller adds after `chf_kable()` returns (`row_spec(bold =)`, `add_indent()`, `cell_spec()`), and inline `<b>`/`<strong>`/`<code>` with escape = FALSE | no (the width is measured before any of it, and `xml_text()` drops tags) | not measured | unknown. Bold and indented text would read narrow. This is not stated among the documented limits. |
| browser defaults: bold `th`, 1 px padding, 2 px border-spacing | yes | results_table_width.csv (`cell_pad_px`, `border_spacing`) | yes |
| Chrome line breaking at spaces and single marks | yes (ICU + 4 corrections) | results_breaks.csv, 288 strings | yes (288/288) |
| Chrome line breaking on mark sequences (`?-`, `)-`, `/-`, `-/`, `+-`, `//`, `-.`, `]-[`, `12:30-13:45` …) | yes (same rule) | p3, 54 strings (`p3/vals.txt`) | 43 of 54 within 0.8 px. Narrow: `-été` (a word-initial hyphen before a non-ASCII letter) is kept whole by Chrome, while chef's `\p{L}` splits it (−4.0 px, rare) and `--abc` (pandoc's dash, −6.7 px). Wide: `abc?-def`, `abc\u00ad-def` (+4.0 px) and the M stand-ins |
| non-ASCII spaces (thin space, ZWSP) | partly (ICU breaks there; the glyph is measured as "M") | p3: `x y`, `x​y` | wide (+8 to +10 px) |
| ICU version under stringi | implicit | `stringi::stri_info()`: ICU 71.1 (Unicode 14), system ICU, on this machine | calibrated on 71.1 only. A CRAN stringi binary bundles a newer ICU (Unicode 15.1, with LB20a and a new LB15). The test "runs break where Chrome breaks" would catch a difference on whichever platform runs it. Not measured elsewhere. |
| R's Helvetica AFM metrics, Latin-1, hyphen as a soft hyphen | yes | round-2 test (31.125 px); p3: `Électrofishing`, `10°C`, `µS/cm`, `±0.5`, `12×5`, `WWWWWWWWWW` | yes (≤0.4 px) |
| characters outside Latin-1, measured as "M" | yes (as a stand-in) | p3: `abc–def`, `abc’-def` | wide (+3.3, +7.3 px). `—` and `…` are narrow (accepted). |
| Chrome hyphenation (`hyphens: auto`, no `lang`) | assumed none | results_breaks.csv (probe sets `hyphens: auto`) | yes |
| font family actually used | assumed Helvetica | results_table_width.csv `font_family`. Note that pagedown's own `default-fonts.css` sets Old Standard TT / Palatino for the body, so the Helvetica assumption holds only where the report's CSS sets it for the table, as the test page does. | documented assumption |

No other defect was found in the round-2 fixes. The `<br>` to `\n` change, the split at spaces before ICU, the `[/+!|}]` carry, the en-dash rule, the word-initial hyphen split and the soft-hyphen metric all do what their comments say, on the probe population and on the 54 new sequence strings, apart from the `-été` residual above.
