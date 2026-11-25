# /code-check branch, round 3 (#68), 2026-11-23

Base `origin/scaffold` at ce54e04, head 2f9b774. CLAUDE.md read above its marker only.

## Checklist read

- **code-check.md**: the prose of the fourteen H3s under `## Mechanisms`. Read in full: A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things (opening). Opening paragraphs only: The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice. Also Documentation Staleness. Not read: the other 23 headings; the diff uses none of their tools.
- **code-check-r.md**: Reproducibility; pak Behavior; Two repos pinning the same remote at different tags is an unsolvable install. 127 not read: the diff changes no R code, only comments in `dev/dev.R` and README install lines (no `Remotes:`).
- **code-check-shell.md**: index only, 73 not read in full. The diff holds no shell code; the resume block in `progress.md` is a note of git commands.
- **code-check-spatial.md**: index only, 96 not read; nothing spatial.

## Method

- Read both patches; read `planning/active/` in full (task_plan, findings, progress, review-plan, review-round1, review-round2) and every changed line in `planning/archive/` (word diff for the two issue-33 files).
- Private-name sweep, run independently of the session's, against today's `gh repo list NewGraphEnvironment --visibility private` (80 names, the same list the session used), using the system `grep` by absolute path (the shell's `grep` is a wrapper):
  - every line the branch adds, outside CLAUDE.md plus CLAUDE.md above its marker: as a whole word; as a case-insensitive substring; with `-` and `_` swapped; with them as spaces; with them removed. Only the repo's own name matched as a word. The substring hits were short names inside ordinary words, never a reference.
  - the whole tracked tree (`git grep -I`, excluding `*.pdf` and CLAUDE.md, plus CLAUDE.md above its marker): as a whole word, and as a substring for names of four or more characters. The only matches are ordinary words in their context, the same set rounds 1 and 2 described, plus the marker line (below).
  - every `NewGraphEnvironment/<repo>` in the tree checked with `gh repo view`: all public except chef itself.
  - all nine branch commit messages: no private name as a word, no path, host or login.
- Path, host and login sweep of the tree, including PDFs and PNGs with `git grep -a`: home paths in slash and dashed form, `/private/tmp`, session temp directories, session UUIDs, host labels, the three login names and their per-host forms, private artifact links, and service URLs. No hit outside the two sweep descriptions in round 1's and round 2's files. URL hosts in the tree: public sites, `127.0.0.1` ports in probe output, and example domains.
- `private_refs.sh . ce54e04 HEAD` re-run at 2f9b774: added 0, standing 0, exit 0. Its "standing bare 3 lines" are in the three PDFs under `research/table-engine/out/typst/` (accepted as binary noise).
- Issue numbers the branch adds (#1, #36, #38, #43, #44, #56, #61, #68): the chef ones checked with `gh`, and each title matches the sentence it sits in.
- The workflow prose (CLAUDE.md 42-62, the `pkgdown.yaml` comment, `dev/dev.R` 11-14, README) read against the YAML (`push: [main]`, `pull_request`, `release: published`, `workflow_dispatch`): it matches.

## Clean

No issues found.

## Mechanism

**The shared assumption:** text that describes the change, or the checks run on it, is treated as notes about the work rather than as part of the work. So it is written from what the author knows (the plan's intent, the sweep's raw output) rather than checked against the artifact. It is also written after the check that certified the tree, which never sees it. Round 1: the prose about the deploy was written from the plan ("until v0.1.0"), not from the YAML in the same diff. Round 2: a review file copied the sweep's output into the tree that sweep had just cleared. The candidate framing holds, with one addition: the text is also written after the last guard has run. The only mechanical guard, `private_refs.sh`, matches bare names only on its short list and leaves names that are also English words to a person. A name that is an ordinary word, quoted next to a statement that it is a private repo's name, gets past it.

Where it reaches in this diff, with a verdict:

1. `planning/active/review-round1.md`: **holds.** Line 15 describes the hits by kind, not by name. That narrows a reader's guess but names no repo.
2. `planning/active/review-round2.md`: **holds.** It says how many names there were and names none.
3. `planning/active/review-plan.md`, `findings.md`, `progress.md`, `task_plan.md`: **hold.** The conventions repo, the notes repo and the hosts note appear only in words. The Phase 3 box "`private_refs.sh` on this branch adds 0 (this plan's own files included)" is still true at 2f9b774, but that script cannot see the kind of name round 2 found. The box is accurate, and it is not a check of that kind.
4. Branch commit messages (nine): **hold.**
5. Prose about the workflow change (CLAUDE.md Status, pkgdown and Branches; the `pkgdown.yaml` comment; `dev/dev.R` 11-14; the README install and pin lines): **hold** against the YAML and the plan's Phase 4.
6. Archive rewrites (the conventions repo and the notes repo in words; local paths, temp paths, the login label and the artifact link dropped): **hold.** No form of any of them is left anywhere in the tracked tree.
7. CLAUDE.md's marker line: it names the conventions source, and that is a private repo's name. It is the sync tool's generated marker, below this review's scope. Its fix belongs in the tool, not in this file.
8. **Not yet written, so not checked by anyone:** this file, the `/planning-archive` README and move, the PR body, any fix commit, and the v0.1.0 NEWS and release notes. Each is text about the branch, and each lands after the last sweep. Re-run the substring sweep over the archived directory and the PR body before `/gh-pr-push`, and over the release text at `/gh-pr-merge` 3b. A whole-word sweep is not enough there.
