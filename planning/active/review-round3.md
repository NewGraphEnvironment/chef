# /code-check branch, round 3 (#9)

Reviewed at e517f96 against be21036 (`git diff be21036...HEAD`). Ran the code in a detached
worktree, since removed; the checkout was not touched apart from this file.

## Checklist read

- **code-check.md** (38 H3s): read the prose of all 14 under `## Mechanisms`. Read in full:
  "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is
  not the property", "Verification that reads its own output" (opening), "A guard's scope,
  escape hatches, and remedies", "One fact derived twice", "A fix lands in one of two callers
  that share a harness". The other 7 mechanisms were read from the index only, along with
  24 headings outside the mechanisms.
- **code-check-r.md** (121 H3s): read "Cross-function consistency for label/string
  normalization", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check`
  if `pkg` is undeclared", "Under `R CMD check`, tests run from a temp dir against the
  INSTALLED package", "`$` on a list partial-matches…", "Tests that silently do not run".
  116 not read.
- **code-check-shell.md** (71): none apply, since the diff has no shell. 71 not read.
- **code-check-spatial.md** (94): none apply. 94 not read.

## Probes run (worktree at e517f96, bookdown 0.47, DT 0.34.0, htmlwidgets 1.6.4, knitr 1.52)

- `devtools::document()` leaves nothing changed, so `man/` matches the roxygen.
- `test-chf_caption.R` gives 42 expectations, 0 failed, 0 skipped, 0 errors. `test-chf_dt.R`
  gives 75, 0, 0, 0. The render tests ran.
- `tools:::.check_packages_used_in_tests()` prints nothing.
- Label rule against bookdown's own regexes, using `"(#tab:été)"` and `"@ref(tab:été)"`:
  - The numbering regex is TRE `[-/[:alnum:]]`, in `parse_fig_labels`, which passes no
    `perl`. It matches the non-ASCII label.
  - The reference regex is PCRE `[-:[:alnum:]]`, in `resolve_refs_html`, which uses
    `perl = TRUE`. It does not match, under both en_US.UTF-8 and C.
  - So the docs' "numbered but unreachable" claim for non-ASCII labels holds.
- `chf_label_ok()`'s `^[A-Za-z0-9-]+$` refuses é, Å, æ and š and accepts `t` under C,
  en_US.UTF-8, et_EE.UTF-8, da_DK.UTF-8 and en_US.ISO8859-1. The range is ASCII-only in every
  locale tried.
- Two `chf_dt(caption_text =)` tables in one gitbook chunk (`tagList(chf_dt(...), chf_dt(...))`)
  render as `"Table 1.1: First."` and `"Table 1.1: Second."`. Both get the same number, and
  nothing warns.

## Findings

- **[severity: fragile]** research/table-engine.md:363-365 and NEWS.md:3. These say where the
  caption is numbered, and each states it with the wrong scope.
  - The research bullet ends "so outside a bookdown knit `chf_dt()` uses DT's caption". A
    Quarto knit is outside a bookdown knit, and there `chf_dt(caption_text =)` stops: the gate
    sends Quarto to `chf_caption()`, which stops. The roxygen says so ("In a Quarto knit it
    stops with an error"). The durable research file says otherwise.
  - NEWS says "`chf_dt()` takes `caption_text` and writes that caption", where "that caption"
    is the one bookdown numbers. It then says that anything bookdown cannot number "stops
    with an error instead of leaving a caption unnumbered". Outside a bookdown knit (a plain
    R Markdown page, Shiny, the console), `chf_dt()` deliberately writes DT's unnumbered
    caption, and NEWS never says so. A reader of the changelog would expect the caption to be
    numbered, or an error, everywhere.
  - Both statements are the round-1 scope finding again, this time in the two prose copies
    that were not revised alongside the roxygen.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** R/chf_dt.R:18-21 and 49-51. The roxygen says that in a bookdown knit
  "bookdown numbers it, and a cross-reference to the chunk's label … refers to it". That
  holds for one captioned `chf_dt()` per chunk. Since the label is taken implicitly from the
  chunk, two captioned tables made in one chunk (a loop, or a `tagList`) share a label and
  both read "Table 1.1", with no warning (measured above), and the HTML holds a duplicate
  `id="tab:<label>"`.
  - `chf_caption()` states this limit ("Each label is one table. Two captions with the same
    label both read as the same number."). `chf_dt()`'s restatement of the contract drops it,
    and the user has no visible label to notice the clash.
  - This is the same two-lists shape as round 1's `/` finding. One list (chf_caption's
    limits) has an item that the other (chf_dt's) lacks.
  - Low impact: `chf_kable()`, through `knitr::kable()`'s `kable_caption()`, also uses the
    bare chunk label, so it behaves the same way.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

## Mechanism and its reach

**Mechanism.** `chf_dt()` is a second caller of `chf_caption()`'s contract, and that contract
is written down more than once. It lives in the code, in two sets of roxygen, in NEWS, in the
research file and in the tests. Each copy was written by hand, and each from a neighbouring
fact rather than from the thing itself:

- the label rule came from bookdown's numbering pattern instead of its reference pattern;
- "numbered" was taken to mean "in a knit" rather than "bookdown is knitting";
- the error spoke in `chf_caption()`'s argument names rather than `chf_dt()`'s.

The copies agree only where someone made them agree. All three round-1 findings are a copy
that drifted from the source: a proxy (numbering regex, knit-in-progress, the callee's
vocabulary) standing in for the property (the reference regex, `bookdown.internal.label`,
what the caller can change).

**Reach. The label rule:**

| place | holds? |
|---|---|
| `chf_label_ok()` (R/chf_caption.R), the single predicate both functions call | holds. It is ASCII in every locale tried, and narrower than both bookdown patterns, as the comment says |
| `chf_caption()` error message | holds |
| `chf_dt()` error message (names the chunk, asks to rename it) | holds |
| `chf_caption()` roxygen, Limits and `@param label` | holds. `_`/`.` are not numbered, and `/` and non-ASCII are numbered but unreachable, which I re-measured against bookdown 0.47's regexes |
| `chf_dt()` `@param caption_text` | holds. It now says ASCII letters, digits and `-` |
| NEWS ("A label bookdown cannot number or reference … stops") | holds |
| research/table-engine.md ("chef accepts ASCII letters, digits and `-` only") | holds |
| tests | hold. `test-chf_caption.R` covers `_ . / space é` and others. `test-chf_dt.R` covers `_` through a chunk label, and both reach the same predicate |
| task_plan.md "Decided at the gate" (`[-/[:alnum:]]`) | stale, but this is the accepted tradeoff: the Phase 3 note records the revision beside it |

**Reach. Where the caption is numbered:**

| place | holds? |
|---|---|
| `chf_dt()` gate (`knitr.in.progress` and `bookdown.internal.label`, or `quarto.version`) | holds. It is the same option knitr's `create_label()` reads |
| `chf_dt()` roxygen details (bookdown numbers it; DT's caption elsewhere; Quarto stops) | holds |
| `chf_dt()` `@param caption_text` / details, "numbered by the chunk's label" | holds for one table per chunk. **Does not** hold for two in one chunk (finding 2) |
| `chf_dt()` example comment ("bookdown numbers in a report; at the console it is DT's own") | holds |
| `chf_dt()` code comment (Shiny drops prepended content and has no label) | holds |
| `chf_caption()` roxygen, "Only bookdown numbers the caption …" | holds (accepted tradeoff) |
| `chf_caption()` roxygen "pass `caption_text` to `chf_dt()` instead, which calls `chf_caption()` itself", and `@seealso` | holds in the web book, which is the context of that paragraph. It is unscoped for a plain knit, but no claim there is false |
| research/table-engine.md:363-365 | **does not hold** for Quarto (finding 1) |
| NEWS.md:3 | **does not hold**: it omits that the caption goes unnumbered outside bookdown (finding 1) |

**Reach. Paths in `chf_dt()` that choose between the prepended caption and DT's caption:**

1. `caption_text = NULL`: no caption. The widget is identical to the one with no argument. Holds (tested).
2. Not knitting: DT's caption, as HTML. Holds (tested).
3. Knitting, but neither bookdown nor Quarto: DT's caption. Holds (tested by a plain `knitr::knit`).
4. bookdown knit, label passes: `prependContent(chf_caption(tip_flag = FALSE))`. Holds (tested, and a gitbook render reads "Table 1.1" with both references resolved).
5. bookdown knit, label fails: stops naming the chunk. Holds (tested with `my_table`).
6. Quarto knit: the label check is skipped and `chf_caption()` stops with the Quarto message. Holds (tested).
7. `caption` in `...` together with `caption_text`: stops. Holds for the full name.
   - A partial `cap =` is not caught by the `names(list(...))` check.
   - On path 2/3, R itself errors ("unused argument (cap = …)"), which I measured.
   - On path 4 it would partially match DT's `caption` and add a second caption. That is
     contrived and needs the user to abbreviate an argument, so it is not raised as a finding.

Verdict: two fragile findings, both prose copies of a contract that the code now gets right.
The code paths are clean.

## Triage and enumeration (main session, 2026-11-14)

Finding 1 is inside round 1's fix: the research bullet written for the bookdown gate said DT's
caption is used "outside a bookdown knit", which is false for Quarto. Fixed in research and
NEWS. Finding 2 fixed in `chf_dt()`'s roxygen (one captioned table per chunk). Path 7's
abbreviated `cap =` is accepted: it needs the caller to abbreviate DT's argument.

Because a round found a defect inside a fix, the loop ends on an enumeration. Every
statement of the two facts the mechanism reaches, found by grep over the branch's files and
#9's body (`letters, digits|A-Za-z0-9|alnum|non-ASCII` and `DT's own caption|outside|bookdown
knit|plain R Markdown|Quarto|only bookdown|unnumbered`), with its verdict against the code:

| fact | place | verdict |
|---|---|---|
| label rule | `chf_label_ok()` (R/chf_caption.R), the one check both functions call | source of truth |
| label rule | chf_caption roxygen Limits, `@param label`, error message | holds |
| label rule | chf_dt `@param caption_text`, chunk-label error message | holds |
| label rule | test-chf_caption.R refusals and comment; test-chf_dt.R `my_table` | holds |
| label rule | research/table-engine.md, #9 body | holds |
| label rule | task_plan.md "Decided at the gate" (`[-/[:alnum:]]`) | stale by design; the Phase 3 note records the change |
| where numbered | `chf_dt()` gate (bookdown.internal.label, or Quarto to the stop) | source of truth |
| where numbered | chf_dt roxygen details and example comment | holds |
| where numbered | chf_caption roxygen Limits (Quarto stops; only bookdown numbers) | holds |
| where numbered | chf_caption roxygen "which in a bookdown knit calls `chf_caption()` itself" | fixed now (said it always did) |
| where numbered | NEWS.md | fixed in this round |
| where numbered | research/table-engine.md | fixed in this round |
| where numbered | #9 body | holds |
| where numbered | tests: outside a knit, plain knit, bookdown knit, Quarto knit, bad chunk label | holds, each path mutation-tested |

Nothing in the set sits above its source of truth. The loop ends here.
