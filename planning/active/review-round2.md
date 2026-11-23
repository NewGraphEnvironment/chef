# /code-check branch, round 2 (#68), 2026-11-23

Base `origin/scaffold` at ce54e04, head 0c33f17. CLAUDE.md read above its marker only.

## Checklist read

- **code-check.md**: the prose of the fourteen H3s under `## Mechanisms` (A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice), the later ones skimmed for anything this diff's shapes touch. Also Documentation Staleness. Not read: the other 23 headings (Rules that stand alone, Security, Spreadsheets and PDFs): the diff uses none of their tools.
- **code-check-r.md**: index only (130 headings not read in full); the diff changes no R code, only comments in `dev/dev.R` and a README install line with no `Remotes:` involved.
- **code-check-shell.md**: index only (73 not read); the diff holds no shell code (the resume block in `progress.md` is a note of git commands).
- **code-check-spatial.md**: index only (96 not read); nothing spatial.

## Method

- Round 1's fix: read `.github/workflows/pkgdown.yaml` (push `[main]`, pull_request, release published, workflow_dispatch), flows' `r-pkgdown.yaml@v1` (deploy step `if: inputs.deploy && github.event_name != 'pull_request'`, `clean: true`, `rm -f CLAUDE.md`), CLAUDE.md lines 45-62 and `dev/dev.R` 11-14. All three now date the end of the `scaffold` deploy to #68's merge into `scaffold`, say a merge into `scaffold` publishes nothing until v0.1.0, and keep "public and unlisted while the repo is private" in the present. That matches the YAML, and stays true after v0.1.0 (worded as history) and after the flip (a conditional that no longer applies). The "dispatch ... once this file is on main" clause matches GitHub's rule that `workflow_dispatch` needs the file on the default branch. The fix is correct.
- Swept the tracked tree (`git grep -I`, excluding `*.pdf` and CLAUDE.md) for home paths in slash and dashed form, `/private/tmp`, login and host labels, `claude.ai` links, the conventions and notes repos by name, and every name in the org's private-repo list (80), as whole words. Read every changed line in `planning/archive/`.

## Findings

- **[severity: security]** `planning/active/review-round1.md:15` — round 1's own findings file, committed in 0c33f17, lists the words its private-repo sweep matched ("Hits: ...") and says they came from matching "every name in `gh repo list NewGraphEnvironment --visibility private`". Checked against that list today: all six words it names are the exact names of private repositories in the organisation. Each occurrence elsewhere in the tree is an ordinary word (a CSS unit, an English word, a convention heading), which is why the sweep let them stand, but this one line pairs the words with the statement that they are private repo names, so it publishes six private repo names at the flip. Not covered by "commit history keeps old text": the file is in the tree at HEAD. `private_refs.sh` reported 0 added before this file existed, and its bare-name list evidently does not carry these names, so nothing mechanical catches it. Remedy: describe the hits in words ("six short names, each matched only as a common word, a CSS unit or a convention heading"), with no list; check this file too before committing it, since it is in the same directory.
  - **Rule:** none

No other issues. The README's install and pin lines need the package on `main` and the `v0.1.0` tag (Phase 4), as round 1 found; the archive rewrites read true in context; the plan files describe private notes and repos in words.
