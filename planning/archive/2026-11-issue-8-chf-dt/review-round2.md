# Code-check review, round 2 (#8, chf_dt)

Reviewed 2026-11-13 against `branch2.diff` (branch `8-chf-dt-the-interactive-table-on-dt-repla`
vs merge-base with `origin/scaffold`, HEAD `ac765d0`). R 4.5.2, DT 0.34.0. All probes ran in a
detached scratch worktree, which has since been removed; the checkout was not edited.

## Checklist read

- `code-check.md`: the prose of all 14 Mechanisms H3s (A guard that fails toward pass; A fixture
  that cannot reach the failure mode; A proxy is not the property; Verification that reads its own
  output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that
  share a harness; Restore the bug and prove the guard fires; A shared working tree, and what
  generators leave in it (skimmed); A wrapper's exit is not the work; Zero-length, empty, and unset
  are three different things; The probe is broken before the world is; Written data outlives the
  fix; Serialization loses meaning silently; One fact derived twice). 24 of 38 headings not read
  (stand-alone, security and spreadsheet rules: none touch this diff).
- `code-check-r.md`: A library call that dispatches on a global option is not a pure function;
  `sprintf("%g", x)` writes `Inf` and `NA` into SQL as bare words...; Verify a float-formatting fix
  in its consumer, not through `as.numeric()`; Tests that silently do not run; Under `R CMD check`,
  tests run from a temp dir against the INSTALLED package; A `pkg::` call in a test passes
  `devtools::test()` and fails `R CMD check` if `pkg` is undeclared; Base name shadowing in formal
  args; `expect_false(identical(x, y))` cannot fail when the two are different types. 113 of 121
  not read.
- `code-check-shell.md`: index only; 71 of 71 full sections not read (the diff has no shell).
- `code-check-spatial.md`: index only; 94 of 94 full sections not read (the diff has no spatial
  code).

## The round-1 fix, checked

`chf_css_size()` now writes a number with `sprintf("%.15g", x)`.

- **Every numeric input the check admits.** Probed: `11L` -> `11px` (sprintf takes an integer for
  `%g`), `10.5`, `12.75`, `10`, `0.1 + 0.2` -> `0.3px`, `1/3` -> `0.333333333333333px`,
  `.Machine$integer.max` -> `2147483647px`. Values at or past 1e15 and below 1e-4 come out in
  exponent form (`1e+15px`, `1e-05px`, `1.79769313486232e+308px`, `4.94065645841247e-324px`).
  Exponent notation is a valid CSS `<number>`, and the characters it adds (`e`, `+`, `-`) cannot
  close the single-quoted JS string, so the injection guard still holds. No realistic type size
  reaches exponent form.
- **Session options.** Under `options(OutDec = ",", digits = 1, scipen = -9)` the output is
  `10.5px`, `11px`, `1000000px`: sprintf reads none of them. Only a `Sys.setlocale("LC_NUMERIC",
  "de_DE.UTF-8")` turns it into `10,5px`, which R itself warns is unsupported; not a finding.
- **Can the new test fail?** Yes. With the exact prior line restored from `HEAD~1` in the scratch
  worktree, `test-chf_dt.R` reported `failed = 2, error = FALSE` in "a fractional size is written
  the same whatever OutDec and digits say" and 0 elsewhere; with HEAD it reported 0 failures, 0
  errors, 0 skips across all 10 blocks (`NOT_CRAN=true`, `test_file()` after `load_all()`).

The diff itself is clean.

## Findings

- **[severity: fragile]** R/chf_kable.R:101 (outside this diff, on `scaffold`) — the sibling
  that shares `chf_font()` still writes a fractional size with a decimal comma. `chf_kable()` hands
  `font` to `kableExtra::kable_styling(font_size =)`, and kableExtra builds the CSS with
  `paste0(font_size, "px")`. On R 4.5.2, `as.character()` and `paste0()` follow `OutDec`, so
  `options(OutDec = ","); chf_kable(data.frame(a = 1), font = 10.5)` emits
  `style="font-size: 10,5px; ..."`, which browsers drop. This is the defect round 1 fixed in
  `chf_dt()`, left in the other caller of the same option. Integer sizes, including the defaults 9
  and 11, are unaffected. The fix sits in chef rather than kableExtra: pass
  `sprintf("%.15g", font)` (or `chf_css_size()`'s number branch, less its `px`) from
  `chf_kable()`. Out of scope for #8; worth an issue.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"
