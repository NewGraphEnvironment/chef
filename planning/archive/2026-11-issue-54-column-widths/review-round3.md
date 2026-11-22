# Code check, round 3: branch diff against origin/scaffold (#54), HEAD 2e03e3a

## Checklist read

- **code-check.md**: read the prose of all 14 H3s under `## Mechanisms`, skipping table rows and evidence blocks: "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "A shared working tree, and what generators leave in it", "A wrapper's exit is not the work", "Zero-length, empty, and unset are three different things", "The probe is broken before the world is", "Written data outlives the fix", "Serialization loses meaning silently", "One fact derived twice". I read the index for the other 29 headings. None of their index lines names anything this diff uses.
- **code-check-r.md**: read in full "`\<` and `\>` are word boundaries in R's default regex, not escaped `<` and `>`" (including its `perl = TRUE` `.` paragraph), "`sub()` takes one replacement, not one per element" and "One very long table cell hangs paged.js, and it presents as a Chrome timeout". The other 126 I read from the index only. Rounds 1 and 2 read the remaining headings that apply to this diff (paste zero-length, strsplit, `$` partial match, global options, vapply dimnames, expect_* info, pkg:: in tests), and the code they cover has not changed since.
- **code-check-shell.md**: no sections read (0 of 72). The diff has no shell.
- **code-check-spatial.md**: no sections read (0 of 94). The diff has no spatial code.

## Findings

- **[severity: fragile]** R/chf_kable.R:526-532 (`chf_style_cells()`, merge branch), reached from :340-341 (#50 floor) and :208 (col_width_min). Chef appends its declaration straight onto a cell's existing style, with no separator. A cell under `escape = FALSE` that carries its own style without a trailing semicolon (`<td style="color:red">q`, the usual way to write one declaration) comes out as `style="color:redmin-width: 30.00px; "`. The browser parses that as one invalid `color` declaration and drops it. The cell loses its floor, and it also loses the caller's own colour.
  - Probed on HEAD in a detached worktree (since removed): `chf_kable(d, font = 12, escape = FALSE)` with `chef.width_paged = 300` marks the table wrapped and writes `<td style="color:redmin-width: 30.00px; ">`.
  - On the col_width_min path the output is byte-identical to kableExtra's `column_spec()`, which also `paste0()`s with no separator (checked in `kableExtra:::column_spec_html_cell`). So it is not a regression there.
  - On the #50 floor path it is new: before this branch a wrapped table's cell styles were never touched. A wrapped table now silently strips the caller's own style declaration from such a cell in the paged PDF.
  - Second effect: `chf_kable_height()` (:800) reads `min-width:[^;]*` out of that same string, so the estimate believes the cell holds a 30 px floor that the browser drops. The estimate and the print then disagree about which cells carry a min-width.
  - Every fixture's existing style ends in `;`: knitr's `text-align:left;`, the `multi` case `x:y;`, the `odd` unit case `a:b;`. No test can reach this.
  - Suggested fix: when the existing value, trimmed, is non-empty and does not end in `;`, insert `; ` before chef's declaration. This changes the output only where `column_spec()` writes broken CSS, so the identity cases stay identical. In `chf_kable_height()`, read declarations by splitting on `;` and matching `^\s*min-width\s*:` case-insensitively.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode" ; code-check.md "Verification that reads its own output" (the estimate reads chef's own written text by regex rather than as the consumer, the browser, parses it)

## Mechanism

**The shared assumption:** each text-level matcher the branch adds assumes the HTML it reads has the canonical shape that knitr, kableExtra and xml2 write. In that shape:
- every `<td>`/`<th>` in the text is a real cell, and a row holds only cells;
- every style attribute is a lower-case, quoted, `;`-terminated list of declarations;
- no attribute's value contains text shaped like another attribute.

But a parser decides the outcome: the browser for what prints, and xml2 for kableExtra and for chef's own estimate. Under `escape = FALSE` the caller's text can break the canonical shape, and the regex reading then diverges from the parser's reading. Round 1's defect (capitals, a value over two lines) was one axis of this. The axes are attribute-name case, line breaks in a value, quote style, the declaration separator, attribute values that look like attributes, tag text the parser does not treat as tags, non-cell elements inside a row, and how a declaration is spelled for the reader. Underneath it, three column counters exist and agree only on kable's canonical shape: the walker (th/td tags), xml2 (element position, used by `column_spec()`, `chf_kable_ncol()` and `chf_kable_cells()`) and the browser (HTML5 tree building).

### Regex or string matches the branch adds over caller-shapeable HTML

| # | place | verdict |
|---|---|---|
| 1 | `chf_style_cells()` :488, table start `<(thead\|tbody)\b[^>]*>` | **holds**. kable writes the caption and table attributes before the first thead/tbody, and xml2 escapes `<`/`>` in attribute values. |
| 2 | :492, tag walker `<(/?)(table\|…\|td)\b[^>]*>` | **holds** for attribute values (probed: `title="a<td>b"` arrives as `a&lt;td&gt;b`, and the real cell is styled). **Does not hold** for tag text the parser does not treat as tags: an HTML comment (round 2, accepted as contrived), and by the same reasoning raw text in a `<script>` inside a cell. Contrived. |
| 3 | tag name `sub("^</?([A-Za-z]+).*$", …)` | **holds**. TRE's `.` crosses newlines, and the name is anchored. |
| 4 | :526, own style `(?is)(\sstyle\s*=\s*)(["'])(.*?)\2` | **holds** for case, newlines and either quote (round 1 fix). Unquoted values cannot arrive through `chf_kable()`, because xml2 quotes them. **Does not hold** where another attribute's value contains ` style='…'`. Probed: `<td title="see style='bold'">` becomes `title="see style='boldmin-width: 30.00px; '"`, so the tooltip is altered and the cell gets no min-width. Contrived; not raised. |
| 5 | :531, merge by concatenation | **does not hold** for an existing style without a trailing `;`. This is the finding above. |
| 6 | no-style branch `sub(">$", "", new)` | **holds**. xml2's HTML serializer never writes `<td/>`. |
| 7 | `chf_kable_height()` :774, wrap = `grepl("chf-kable-wrap", html, fixed = TRUE)` | **does not hold** for cell or caption text that contains the class name. Round 2 accepted this; it only affects the estimate. |
| 8 | `chf_kable_height()` :800, own min `min-width:[^;]*` over the xml2-parsed style | **does not hold** in three ways. (a) It reads a min-width inside a broken concatenated declaration (#5, the finding). (b) It misses `MIN-WIDTH:` and `min-width :`, which the browser honours (probed: `MIN-WIDTH: 200px;` reaches `k$style` and is not read). (c) It ignores `!important` precedence when taking "the last one". (b) and (c) are contrived. |
| 9 | `chf_table_class()` (existing; now also called for wrap) | **holds**. It also classes a table nested inside a cell, which is harmless because chef's rules apply to descendants either way. |

### Places two code paths must agree on which cells carry a min-width

| # | paths | verdict |
|---|---|---|
| A | `chf_kable_fit()` `own` (:339) vs `chf_width_need()` `m$cwm` (:632, :647-650) | **holds**. Both use the same predicate: empty when `width_min` is NULL, otherwise `col_width_min` ∩ `seq_len(ncol)`. A percent `width_min` gives no body floor in both the HTML and the model (accepted). |
| B | header floor: walker `head = TRUE, body = FALSE` on every column vs model `header[b] <- pmax(header_char, floor)` for all `b` | **holds**. |
| C | walker column position (count of th/td tags) vs xml2 element position (`chf_kable_cells()`, `chf_kable_ncol()`, `column_spec()`) | **holds** on kable output. **Does not hold** when a row holds a non-cell element. Probed: a cell `1</td><span>s</span><td>q` makes libxml2 keep `<span>` as a `<tr>` child. `column_spec(…, 3)` and `chf_kable_cells()` then put `q` in column 3, but the walker styles `x`. The browser moves the span out of the table, so the walker matches what prints, while the estimate's column for every later cell in that row is off by one. That makes the comment at :477-479 ("as kableExtra's column_spec(), chf_kable_ncol() and chf_kable_cells() count it") and the identity with `column_spec()` false for this shape. Contrived; not raised. |
| D | walker table and sections vs `chf_kable_cells()` | **holds**. Both use the first table with a thead or tbody, every tbody, and neither touches the footer, nested tables, or rows directly under `<table>`. |
| E | `chf_kable_height()` argument floor `floored` (:796) vs HTML `own_min` (:800) | **holds** for a width_min chef can read in px, where both give the same value on the same cells. With `width_min = NULL`, `floored` is empty, which agrees with nothing being written. |
| F | `chf_kable_ncol()` bounds (first tbody) vs walker coverage (every tbody) | **holds**. A shorter later body is styled less, without error. |
| G | wrap decision `need > text_width` (:326) vs the estimate's `grepl` (:774) | **holds** except for #7 (accepted). |
| H | walker output vs browser on one cell's style | duplicate attribute: **holds** (round 1 fix). Missing separator: **does not hold** (the finding). Attribute-value capture: **does not hold**, contrived (#4). |

The one place on this list that is not contrived is the missing separator (#5 / H). Its reach is the same as round 1's finding: a `<td style=…>` written into a cell under `escape = FALSE`. It is a one-declaration style, the commonest way to write one, and on the floor path chef now damages the caller's own style rather than only failing to add its own.
