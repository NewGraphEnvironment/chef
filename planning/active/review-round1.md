# /code-check branch, round 1 (#68), 2026-11-23

Base `origin/scaffold` at ce54e04, head fa03b8e. CLAUDE.md read above its marker only.

## Checklist read

- **code-check.md**: the prose of all fourteen H3s under `## Mechanisms` (A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice). Also: Documentation Staleness; A link to a repo-hosted artifact must be *tracked*, not merely present. Not read: the other 20 headings (Rules that stand alone, Security, Spreadsheets and PDFs): nothing in this diff uses their tools.
- **code-check-r.md**: Reproducibility; pak Behavior; Two repos pinning the same remote at different tags is an unsolvable install. Not read: about 140 headings; the diff touches no R code beyond comments in `dev/dev.R`.
- **code-check-shell.md**: none read in full (index only); the diff holds no shell code. The resume block in `planning/active/progress.md` is git commands in a parked note, not a script.
- **code-check-spatial.md**: none read (index only); nothing spatial in the diff.

## Method

- Read both patches and every changed file above.
- Private-reference sweep of the tracked tree (`git grep -I`, excluding `*.pdf` and CLAUDE.md, whose part above the marker was checked separately): home paths in slash and dashed form, `/private/tmp`, login names, host labels, `claude.ai` links, the conventions and notes repos by name, and every name in `gh repo list NewGraphEnvironment --visibility private` (80 names), as a word and, for names of 4 or more characters, as a substring. Hits: `mm`, `trap`, `logic`, `spoke`, `rpar` (inside `beforeParsed`/`afterParsed`) and `SRED` (the convention heading "Branching for SRED"). Each is a common word, a CSS unit or that heading, not a reference to the repo. Every `NewGraphEnvironment/<repo>` in the tree (chef, DT, flows, fpr, kableExtra, new_graphiti, orange-book, pagedown, quarto-cli) checked with `gh repo view`: all PUBLIC. Branch commit messages: private notes described in words only.
- README links (site, Reference, NEWS, Get started) each answer 200. All 5 exports have `\examples` with no `\dontrun`, so "every function, with a runnable example" holds. DESCRIPTION has no `Remotes:`, so the unpinned and `@v0.1.0` install lines need nothing beyond the tag and a package on `main` (Phase 4).
- Rewritten archive sentences read in context: each still says something true (another repo's notes gained or lacked an entry, a scratch script not kept, a review copy shared), and none contradicts its neighbours.
- progress.md's commit list (aaf172d, da5815b, a6eccd9, 9963dda, 3483b55) matches `git log`.

## Findings

- **[severity: fragile]** `.github/workflows/pkgdown.yaml:11`, `CLAUDE.md:45-46`, `dev/dev.R:11-14`. All three say the `scaffold` deploy ran "until v0.1.0". The YAML in this same diff removes `scaffold` from `push.branches` now (`branches: [main]`), and a push runs the workflow file in the commit it pushes. So the deploys stop when this PR merges into `scaffold`, not at v0.1.0. Between that merge and the release, a merge into `scaffold` (this PR included) publishes nothing, and the site keeps the previous scaffold build, with its `@scaffold` install line. The prose says the site still follows `scaffold`, so a reader who expects a merge to refresh it is misled. The plan keeps that window short (Phases 3 and 4 back to back), which limits the harm but leaves the text wrong. The same paragraph of CLAUDE.md (lines 48-49) also says the site "was public and unlisted while the repo was private", in the past tense, while the repo is still private until the flip, against the plan's "worded for both states". Remedy: date the end of the `scaffold` deploy to #68's merge into `scaffold`, not to v0.1.0, in all three places, and put the private-repo sentence in the present until the flip.
  - **Rule:** code-check.md "Documentation Staleness"

No other issues. The README's install and pin lines will work once Phase 4 puts the package on `main` and pushes `v0.1.0`. The workflow's triggers match its comment. The tree holds no private reference the sweep could find.
