## Checklist read

- Index (`index`), for the testthat, chromote and guard headings.
- `code-check.md`: the prose of every H3 under `## Mechanisms` (evidence table rows left out): A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice.
- `code-check-r.md`: Tests that silently do not run; testthat counts an uncaught error under `error`, not `failed`; chromote waits on a private event loop, and a throw inside a paged.js hook hangs `chrome_print()`.

## Clean

No issues found.

Reviewed: `ef17284`.

### What was checked

In a throwaway clone, with `lt` c7f300d installed into a temporary library (the old `lt` is the installed 2a36b63), on macOS.

- The test passes on HEAD with both `lt` builds: 6 expectations, 0 failed, 0 errors, 0 skipped.
- Body padding claim: `lt` removed `padding:1em` from `html_doc()`, and the box's scroll range is 209 px on the old build and 177 px on the new, 32 px apart.
- Linux claim: the failed CI run 49664925011 installed c7f300d and reported cells at -69, -14.08, 38.73, so the box scrolls about 69 px there, under 100 and over the new floor of 20.
- Mutations (a rule added to `chf_lt_freeze()` that makes cells sticky at `left: 0` with no script):

| sticky body cells | result |
|---|---|
| columns 1 to 3 | fails (both the move and the gap assertion) |
| column 1 | fails (both) |
| columns 2 and 3 | fails (both) |
| column 3 | fails (both) |
| header cells of columns 1 to 3 only | passes |

The last row is not a finding against this commit: the old assertion did not read the header either.

Not measured: the new assertion on Linux (the CI run above predates this commit). By the arithmetic of the CI positions, at about 69 px of scroll columns 1 and 2 stuck at 0 would still fail the move assertion; column 3 alone, which starts further right than the scroll reaches, would not have engaged.
