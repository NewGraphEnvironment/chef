# Code check, round 5: closing the review of #54 (branch diff against da1cda5), HEAD ee2e356

## Checklist read

- **code-check.md**: I read the prose of all 14 H3s under `## Mechanisms`, skipping the table rows and evidence blocks: "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "A shared working tree, and what generators leave in it", "A wrapper's exit is not the work", "Zero-length, empty, and unset are three different things", "The probe is broken before the world is", "Written data outlives the fix", "Serialization loses meaning silently", "One fact derived twice". I read the rest from the index only.
- **code-check-r.md**: I read in full "`\<` and `\>` are word boundaries in R's default regex, not escaped `<` and `>`" (including the `perl = TRUE` `.` paragraph), "`nzchar(NA)` is TRUE — non-empty checks silently pass NA" and "`tryCatch(warning = )` DISCARDS the value the expression produced", the last for the decode's failure path. I read the rest from the index.
- **code-check-shell.md**, **code-check-spatial.md**: indexes only. The diff contains no shell and no spatial code.

## Clean

The round-4 fix holds, and no non-contrived defect remains.

### 1. Verification of the round-4 fix (R/chf_kable.R:531–539)

Every probe ran in a detached worktree of HEAD with `pkgload::load_all()`. The worktree has been removed and the checkout was never touched. Libraries: libxml2 2.14.4 (via xml2).

Calling `chf_style_cells(<td style="V">, 1, style = "min-width: 1px; ")` directly. "Decoded" is what xml2 reads back from chef's output, standing in for the browser.

| own style V (as written) | chef writes | decoded (browser) | verdict |
|---|---|---|---|
| `a:&quot;b&quot;` | `a:&quot;b&quot;; min-width: 1px; ` | `a:"b"; min-width: 1px; ` | holds (sep added) |
| `font-family:&#39;x&#39;` | `…&#39;x&#39;; min-width…` | `font-family:'x'; min-width…` | holds |
| `a:b&#59;` | `a:b&#59;min-width: 1px; ` | `a:b;min-width: 1px; ` | holds (no sep, already closed) |
| `a:b&#x3b;`, `a:b&semi;` | no sep | `a:b;min-width…` | holds |
| `a:b&amp;` | `a:b&amp;; min-width…` | `a:b&; min-width…` | holds (the invalid own declaration is dropped, chef's kept) |
| `a:b&nbsp;` | `a:b&nbsp;; min-width…` | `a:b ; min-width…` | holds |
| `a:b;&nbsp;` and raw `a:b; ` | `…; ; min-width…` | `a:b; ; min-width…` | holds. TRE `[[:space:]]` and PCRE `\s` both do not match U+00A0 (probed), so sep is added. NBSP is not CSS whitespace either, so without the sep the property would have read ` min-width`. |
| `&nbsp;` alone | `&nbsp;; min-width…` | ` ; min-width…` | holds |
| `a:b&lt;` | `a:b&lt;; min-width…` | `a:b<; min-width…` | holds |
| `a:b&#10;` | `a:b&#10;; min-width…` | `a:b\n; min-width…` | holds |
| `a:b;&#32;` | no sep | `a:b; min-width…` | holds |
| `" "`, `""`, `"\t"` | no sep | `  min-width…` / `min-width…` / `\tmin-width…` | holds |
| `a:b;`, `a:b ;\n`, `a:b&#59; ` | no sep | closed | holds |
| single-quoted `'a:&quot;b&quot;'` and `'a:"b"'` | sep added | `a:"b"; min-width…` | holds |

End to end through `chf_kable(escape = FALSE, col_width_min = 2, width_min = "1in")`, in a web context. These are the shapes xml2 actually hands the walker. Each cell's own `<td>` gets a correctly separated `min-width: 1in`, and the decoded style is valid:
- `font-family:'Segoe UI',"Gill Sans"` (round 4's case) is written as `…&quot;Gill Sans&quot;; min-width: 1in; `.
- `content:"<b";font-family:'A B'`, `content:'a<b';x:"y"`, `background:url(a?x=1&y=2);content:"<b>"`, `font-family:"<b"` and `x:"<i"` all work. In each, xml2 writes `<` as `&lt;`, so the decode never sees a raw `<`.

**Identity with `kableExtra::column_spec()`** where the own style ends in `;`:
- The test file `test-chf_kable.R` ran with `NOT_CRAN=true`: 102 tests, 0 failed, 0 errors, 1 skipped. The skip is the Chrome print test "a paged print leaves nothing in the temp directory". "on a table column_spec() can style, col_width_min writes what it writes" passes with 12 expectations.
- I also probed four shapes containing entities through the same `read_html` comparison: `font-family:"A";x:'b';`, `x:&amp;y;`, `a:b&#59;` (xml2 hands this over already decoded, as `a:b;`) and `b:"c";\n`. All four are identical to column_spec(), in both content and attributes.

**Mutation:** I replaced the decode gate with `if (FALSE)`, which restores round 3's encoded test. The suite then goes red in exactly one block, "cells are styled by position, past nested tables and the footer" (1 failure, 0 errors). The added fixture does reach the defect.

**The decode cannot throw or change behaviour on input xml2 cannot parse:**
- `read_html("<p>" … "</p>")` recovers on everything I gave it: a bare `&`, `&#0;`, `&#xD800;` and `&#99999999;` (all become U+FFFD), a stray `</p>`, `<!--`, `<?`, `]]>`, `<b>` and `<br>`. None raised an error or a warning.
- The only error is invalid UTF-8 ("input string 1 is invalid UTF-8"). The same input already stops in `kable_styling()` before the walker runs: `chf_kable()` errors identically with and without `col_width_min`. The decode adds no new failure.
- A latin1-marked input string decodes correctly (`&quot;Café&quot;` gets `; `).
- `xml_text()` of a whole document never returns NA. A value made only of whitespace that NOBLANKS strips decodes to `""`, which gives the same verdict as `" "`: no sep.

**Text context vs the browser's attribute context.** The decode wraps the value in `<p>`, so it is decoded as text, while the browser decodes it as an attribute value. The two differ only for a named entity with no `;` followed by an alphanumeric or `=`. xml2's serializer never writes one: it writes `&amp;`, `&quot;`, `&lt;` and `&gt;`, terminated. I observed that `&#39;` and `&#59;` reach the walker already decoded. Every libxml2 HTML parser, HTML4 included, knows these four entities, so the verdict does not depend on the libxml2 version.

**Agreement I (round 4's finding)** now holds in both directions. In the round-4 case the decoded style is `font-family:'Segoe UI',"Gill Sans"; min-width: …; `. `chf_kable_height()`'s `own_min` split on `;` reads the floor from it, and the browser applies the same floor.

### 2. Contrived, recorded and not raised

These are new on this axis. Each needs the caller's own CSS to be malformed already:
- an own style ending in an unclosed string (`font-family:"Gill`) or an unclosed comment (`a:b /*`), which swallows chef's declaration;
- an own style ending in a CSS escape `\`, where the `\` escapes chef's `;`.

The browser would discard the caller's last declaration in these cases anyway.

The accepted-contrived list from the brief, and round 4's contrived #5, #18 and #19, are unchanged.

## Enumeration

**Method.** I parsed `R/chf_kable.R` with `getParseData()` and kept every `SYMBOL_FUNCTION_CALL` on a line that `git diff -U0 da1cda5 HEAD` adds (242 lines), from round 4's 13-function set {gsub, sub, grepl, grep, regexpr, gregexpr, regexec, strsplit, regmatches, startsWith, endsWith, trimws, nzchar} plus {read_html, xml_text}.

**Count: 26.**
- 24 are in round 4's set: round 4's 23, plus the new `grepl("&")` at :534.
- 2 are the new decode calls, `read_html` and `xml_text` at :535.
- 20 carry a pattern (round 4's 19 + :534). The other 6 are helpers or decoders: `regmatches` :530, `nzchar` :539, `trimws` :539 and :816, `read_html` :535, `xml_text` :535.
- The diff removes no call. Its one removed line that matches these names is a comment.

Lines after :533 moved by +6. I mapped round 4's table to HEAD ee2e356 as follows; each verdict carries over unchanged unless noted:

| # (round 4) | HEAD line | call | verdict |
|---|---|---|---|
| 1 | :488 | `regexpr` table start | holds |
| 2 | :492 | `gregexpr` tag walker | holds; tag text in a comment or `<script>` is accepted-contrived |
| 3 | :501 | `startsWith` | holds |
| 4 | :502 | `sub` tag name | holds |
| 5 | :527 / :529 / :530 | `grepl` / `regexec` / `regmatches` own style | holds; valueless `style` is contrived |
| 6 | :539 | `nzchar(trimws(own_style))` + `grepl(";[[:space:]]*$", own_style)` | **now holds** on the entity-ended shapes that were round 4's finding (section 1); NBSP probed |
| 7 | :543 | `sub(">$", "")` | holds |
| 8–12 | :552–:556 | `gsub` ×5 in `chf_html_attr()` | holds |
| 13 | :614 | `strsplit(r, "")` | holds |
| 14 | :783 | `grepl("chf-kable-wrap")` | accepted-contrived |
| 15 | :810 | `strsplit(k$style, ";")` | holds |
| 16 | :811 | `grep("^…min-width…:")` | holds |
| 17 | :815 | `sub("^[^:]*:")` | holds |
| 18 | :816 | `sub("!important")` + `trimws` | holds; `! important` is contrived |
| 19 | :810–:816 | "last declaration" | contrived as listed |
| **20 (new)** | :534 | `grepl("&", p[4], fixed = TRUE)`, the decode gate | **holds.** Every entity needs `&`. With no `&`, the raw value is the decoded value: xml2 never leaves a raw `<` in an attribute (probed), and HTML does not normalise attribute whitespace. A bare `&` is always serialized as `&amp;`. The gate is a cost shortcut, not a filter that can change the verdict: decoding a value with no `&` returns it unchanged. |
| **21 (new)** | :535 | `xml2::read_html(paste0("<p>", p[4], "</p>"))` | **holds.** Recovers on every input (section 1). Its only error, invalid UTF-8, is pre-empted by `kable_styling()`. Text context vs attribute context: equivalent on what xml2 serializes. |
| **22 (new)** | :535 | `xml2::xml_text()` of the document | **holds.** Returns `""` rather than NA. One text node within `<p>`. NOBLANKS strips only text that is all whitespace, which gives the same verdict. |

Agreements A–H and J carry over unchanged. Agreement **I** (`sep` vs the browser and `own_min`) now **holds**, as section 1 shows. New agreement **K**, between the decode in text context (:535) and the browser decoding the attribute: **holds** on xml2-serialized input, as section 1 and row 21 show.

**Complete.** All 26 calls on added lines are classified: the 20 pattern-bearing calls, the 4 helpers and the 2 decoders, with 11 agreements (A–K). The only calls round 5 adds are the round-4 fix's three (#20–22). None introduces a defect, and the round-4 finding is closed.
