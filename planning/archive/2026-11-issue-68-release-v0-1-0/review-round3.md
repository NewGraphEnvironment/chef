## Checklist read

- code-check.md: the prose of all 14 H3s under `## Mechanisms`, table rows skipped (read in full: "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "A shared working tree, and what generators leave in it", "A wrapper's exit is not the work", "Zero-length, empty, and unset are three different things", "The probe is broken before the world is", "Written data outlives the fix"; "Serialization loses meaning silently" and "One fact derived twice" from the extract). Rules that stand alone, Security, Spreadsheets and PDFs: 0 read in full (the diff adds no code).
- code-check-shell.md: 0 read by heading this round. The commands the plan names (`git mv`, `gh pr list`, `gh pr create --base`, `git rev-list -n1`) were checked against the scripts and skills that run them instead; "`gh` CLI" and "Git plumbing calls whose default answers a different question" were read in round 1 (about 150 not read).
- code-check-r.md: 0 read by heading (no R code in the diff).
- code-check-spatial.md: 0 read by heading (nothing spatial).

Read against the repo and GitHub: the shared `private_refs.sh` and `push_refs_check.sh` in full; `/gh-pr-push` steps 1 to 6b; `/gh-pr-merge` steps 1 (first-release refusals), 2 and 3b (the 250-commit stops, the tracked-files scan), 7 and 9c (the unwait); `/planning-archive` steps 2 to 8 (slug, `git mv`, `git add planning/`). Measured now: 364 commits and 515 files over `origin/main...HEAD`; the closing keywords in those commit messages are one `Fixes #1` (closed); `planning/archive/` holds only the first plan's #68 directory; the old-version grep finds `CLAUDE.md`, one research CSV and the provenance `.dcf`; `private_refs.sh . origin/main HEAD` adds 0 and leaves two English-word names to a human (one and two uses, all in English sense, none in this branch's own files).

## The mechanism

Rounds 1 and 2 found two instances of one assumption: **a tool's quiet answer was read as the property the plan's sentence names, when the tool's population or default is narrower.** `private_refs.sh`'s "added 0" counts only GitHub URLs, `name#N` and the bare-name list. It does not count the private names that are also English words (those print only as "left to a human"), and it does not read `CLAUDE.md`, binary files or commit messages. `/planning-archive`'s default slug assumes a fresh destination, and `git mv` onto an existing directory nests it. Every place in this diff the assumption reaches:

| place | what the text relies on | holds? |
|---|---|---|
| task_plan.md:15, the planning measurement "adds 0" | a dated record over `origin/scaffold`, before this branch's files existed | holds (history) |
| task_plan.md:36, Phase 1 scan | "adds 0" plus reading the left-to-human line | holds (round 1 fix) |
| task_plan.md:42, `push_refs_check.sh` with base `main` | the base given, scanned because HEAD's marker reads `pre-public`, the left-to-human words read; it reads no commit messages, which the owed scan covers before the flip | holds |
| task_plan.md:42, `/planning-archive` slug | named; the destination is absent; step 8's `git add planning/` takes the untracked review files with it | holds |
| task_plan.md:42, `/gh-pr-push` 1 to 6b on their default base | `gh_branch_base` reads `scaffold` before a PR exists; 6b's owed scan finds only this archive | holds |
| task_plan.md:47, `/gh-pr-merge first-release=0.1.0` | no refusal applies on a PR into `main`; step 7 promotes and adds a bullet, so "add no second bullet" is needed; step 7's grep population is as named; the REST cap stops steps 2, 3b and 9c at 364 commits; 515 files is under REST's 3000; the commit messages hold no live closing keyword | holds |
| task_plan.md:48, deploy commit names the `v0.1.0` sha | 9c ticks nothing (#68 is no move) and its unwait keys on the PR's URL, which move 4's wait on #68 does not name | holds |
| task_plan.md:49, `gh pr list --base scaffold` | its default lists open PRs, the population meant | holds |
| task_plan.md:50, commit-message scan | `private_refs.sh` reads no commit messages, so this is a `git log` read; the two known commits are its positive control | holds |
| task_plan.md:51, the flip commit `[skip ci]` | `CLAUDE.md` and `.claude/` only, as round 2 measured | holds |
| task_plan.md:62, Validation | "the public scan by `private_refs.sh` adding 0" | **does not hold** (finding 2) |
| progress.md:12, "adds 0" | a dated log entry, qualified by the round 1 entry at line 20 | holds (history) |
| review-round2.md:16 | quotes the scan's left-to-human tokens | **does not hold** (finding 1) |

Private-name half: NEWS.md, findings.md, progress.md, review-plan.md, review-round1.md, review-round2.md and task_plan.md were grepped as whole words, any case, for each of the 80 names in the org's private repo list, and for hosts, logins and local paths. The R&D tracking repo and the conventions repo are named nowhere. One hit stands, review-round2.md:16. The other hit, a two-letter private name matching inside `YYYY-MM` in review-round1.md:15, is a false positive.

## Findings

- **[security]** planning/active/review-round2.md:16: "lists only `<word> 1 <word> 2` as left to a human" writes out the two private repo names the scan leaves to a human, as the scan's own tokens. They are written as names here, not as English words, and review-round1.md:12 tells the reader what that line lists ("a private repo name that is also a word"). The file is about to be committed and goes public at the flip. The repo rule bars it: every tracked file, `planning/` included, names no private repo. No gate will catch it. `private_refs.sh` and `push_refs_check.sh` do not count these names. Committed, the file raises the left-to-human line from one and two uses to two and three. The carve-out accepted for this release ("those two words over the whole release are English uses") then passes the new uses unread, both at the plan's `push_refs_check.sh` step and at `/gh-pr-merge` step 3b. This is round 1's mechanism: an exemption written for the population that existed then now covers new members it was never checked against. Remedy: write "lists only two English-word names as left to a human, both English uses", and re-read the left-to-human line after the commit instead of carrying the accepted counts forward.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (an exemption list that grows blind as the data grows)

- **[fragile]** planning/active/task_plan.md:62: the Validation paragraph still says the public scan is proved "by `private_refs.sh` adding 0". That is the proxy round 1 removed from Phase 1 (line 36), which now reads "A private name that is also an English word is not counted, only listed 'left to a human', so read that line too". Line 62 is the unfixed copy of the same claim. It matters because the archive README and the PR's Test plan are written from Validation: a session following it records the scan as clean on a count that cannot see finding 1's leak. Remedy: "the public scan by `private_refs.sh` adding 0, with its left-to-human line read".
  - **Rule:** code-check.md "A proxy is not the property"

index, diff and changed files read from file
