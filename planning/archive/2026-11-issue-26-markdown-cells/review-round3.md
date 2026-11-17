# Code-check round 3 (#26): the mechanism behind rounds 1 and 3, and where it reaches

## Checklist read

- `code-check-r.md`: read "Tests that silently do not run"; "A `skip_if_not()` skips only its own
  `test_that()` block"; "One very long table cell hangs paged.js, and it presents as a Chrome
  timeout"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "A
  `function(...)` mock hides arguments the real callee no longer accepts"; "A `pkg::` call in a
  test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared"; "`\<` and `\>`
  are word boundaries in R's default regex, not escaped `<` and `>`". Index lines of the rest
  scanned; about 150 headings not read in full (DBI, arrow, duckdb, spatial, dates, and other
  tools the diff does not use).
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows skipped). No
  standalone-rule section read in full; none names a tool this diff uses.
- `code-check-shell.md`: 0 headings read in full (the diff has no shell). All headings unread.
- `code-check-spatial.md`: 0 headings read in full (no spatial code). All headings unread.

## Verdict: Clean

No new defect. Both places the mechanism reaches are handled: one is fixed and has a test that
fails on the old code, the other is a documented limit whose doc sentence matches what kableExtra
does.

## The mechanism

`chf_pandoc_escape()` changes a cell's **child structure**: the cell's content becomes one
`<span>` element where kableExtra wrote one text node. Each kableExtra post-processor holds its
own model of a cell. Some model it as a DOM node: they set attributes, read text through
`xml_text()` (which sees through a span), add children, or remove the whole node. Those are
unaffected. Others model a cell as **one string, its markup the same as its text**. Only those
can break, and they break in two ways:

- **(W1) writing back through xml2's `xml_text<-`,** which replaces the **first descendant text
  node**, whatever element holds it (measured: `<td><b>X</b> tail</td>` becomes
  `<td><b></b> tail</td>`). This assumes the first text node is the cell's text. Round 1's defect:
  with the space outside the span, the first text node was the space.
- **(W2) serialising the cell's children with `as.character(xml_contents())` and treating the
  markup as text** (splitting it, then re-parsing it as a new cell). Round 3's defect, in
  `header_separate()`.

A function in neither class cannot be broken by the span. A third class, new cells built from a
caller's string, is outside the escape entirely (text added after `chf_kable()` returns). It is
documented.

## How the enumeration was made

I dumped every function in the installed kableExtra 1.4.0 namespace (171 functions) and grepped
each for every xml2 call that writes content or structure (`xml_text(...) <-`, `xml_contents`,
`text()`, `xml_set_text`, `xml_replace`, `xml_add_child`, `xml_add_sibling`), every reader
(`xml_text`), and every string regex over the HTML. Hits that write content:
`column_spec_html_cell` (`xml_text<-`, `xml_add_child`), `header_separate_html`
(`xml_contents`, `xml_replace`), `group_rows_html` and `htmlTable_add_header_above` (new rows),
`footnote_html` (new tfoot). Readers: `get_xml_text` (called by `read_table_data_from_xml`, which
`collapse_rows` uses), `magic_mirror_html`, `column_spec_html_cell`. String regex over the HTML:
`add_footnote` only (the others edit a style attribute, a column name, a temp-dir path, or a
string before `kable()`). So W1 has one site and W2 has one site. Nothing else in kableExtra
writes to the content of an existing cell.

End-to-end check (pandoc 3.9.0.2, `rmarkdown::html_document`): `chf_kable()` on `- a`, `1. b`
and `| c`, then `column_spec(1, link =, image =)`, `add_indent(1)` and `collapse_rows(2)`. Result:
no list or line block, each text printed once, rows intact. I also ran `column_spec(link =)`
after `row_spec()`, `column_spec(italic =)` and chf_kable's own `footnote()` and
`column_spec(width_min)`. Each of those re-serialisations kept the span as the cell's only
child (xml2 adds no whitespace around a single inline child), so the round-1 fix still holds
after them.

## Enumeration

| kableExtra 1.4.0 function (after `chf_kable()`) | what it does to an existing cell | with a span as the cell's only child | verdict |
|---|---|---|---|
| `column_spec(link =)` | W1: reads `xml_text(cell)`, appends `<a>` holding that text, then `xml_text(cell) <- ""` | the first text node is the span's whole text, which is emptied, so the text prints once, in the link (`<span></span><a> - a </a>`) | right. Fixed in round 1; the test "a wrapped cell in a linked column prints its text once" fails with the spaces outside the span. The code comment at R/chf_kable.R:333-335 is accurate |
| `header_separate()` | W2: `str_split(as.character(xml_contents(th)), sep)`, rebuilds the th and adds the rest via `add_header_above()` | the split cuts the span tags: with the default sep, `1. Site` gives six rows, two printing `span`; with `sep = "_"`, `1. Site_x` prints a literal `<span> 1. Site` label | documented limit. The roxygen/Rd sentence ("breaks the `<span>` and prints `span` among the labels") holds for both seps |
| `column_spec(image =)` | appends `<img>` | the image goes after the span; text unchanged | right |
| `column_spec(width/bold/italic/monospace/underline/strikeout/color/background/border/extra_css/tooltip/popover)` | attributes only | unaffected | right |
| `column_spec(include_thead = TRUE, ...)` | same as above, on th | same as above (link on a wrapped header behaves like a body cell) | right |
| `row_spec()` (any row, including 0) | `xml_cell_style()`: attributes only | unaffected | right (tested) |
| `add_indent()` | `padding-left` and `indentlevel` attributes | unaffected | right |
| `collapse_rows()` | reads text through `get_xml_text()` (trimmed `xml_text`), sets `rowspan`, removes whole cells | the span is transparent to `xml_text`; a wrapped cell and an unwrapped one with the same text compare equal | right |
| `remove_column()` | removes whole cells | unaffected | right |
| `magic_mirror()` | reads `xml_text` | unaffected | right |
| `add_footnote()` (legacy) | string `sub/gsub` of `[note]`/`[noteN]` over the whole HTML | replaced in place inside the span; tags not matched | right |
| `kable_styling()` again, `kable_paper/classic/classic_2/minimal/material/material_dark` | table attributes; th `style` for `fixed_thead` | unaffected | right |
| `scroll_box()` | wraps the table in a div; th `style` for `fixed_thead` | unaffected | right |
| `footnote()` | adds a new tfoot. Each item starts with `<sup>`, each title is wrapped in `<span style>` by `footnote_title_format()` | existing cells untouched; its own cells start with a tag, so pandoc makes no list | right (chf_kable's `footnote_text` tested) |
| `pack_rows()` / `group_rows()` | inserts a new label row (`<strong>` with the default `bold = TRUE`) | existing cells untouched. With `bold = FALSE, italic = FALSE`, a label starting with a marker prints as a list | covered by "Text added after `chf_kable()` returns is not wrapped" |
| `add_header_above()` | inserts a new header row | existing cells untouched; a marker-led label prints as a list | documented limit |
| `kable_as_xml()` / `xml_as_kable()` | parse and re-serialise | span kept | right |
| `save_kable()`, `as_image()`, `kable_as_image()` | write HTML for a browser or webshot, not pandoc's Markdown reader | the span is inert | right |
| `cell_spec`, `text_spec`, `spec_*`, `linebreak`, `footnote_marker_*`, `kbl`, `xtable2kable` | act on strings or data **before** `kable()`; they read no cell | a `cell_spec()` cell starts with `<span style>`, so it is not wrapped, and pandoc reads it as text | n/a |
| `landscape`, `usepackage_latex`, `use_latex_packages`, `rmd_format`, `auto_index`, `html_dependency_*` | LaTeX, metadata, or helpers | n/a | n/a |

Noted, not a regression: `column_spec(link =)` on an `escape = FALSE` cell whose first text node
is only part of its text (`- <b>x</b>`) prints `x` twice, and a cell holding `&amp;` makes the
`read_xml()` that builds the link error. Both happen identically without the span (kableExtra's
own behaviour), so they are not findings for #26.
