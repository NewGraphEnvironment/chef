# Findings — Backlog move 9: go public (#85)

## Issue context

**If we do it:** chef goes public: anyone can install it, our public packages can depend on it, move 4's forwarders can ship, and the repository stops spending the Actions minutes a private repository is billed for. **If we never do:** every CI run keeps costing minutes, and the reports' forwarders stay blocked behind a package their users cannot install.

From `planning/backlog.md`, move 9. Run `/planning-init <this issue>`. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 9.

## Batch 10: Go public

- **Why here:** v0.1.0 and v0.2.0 are released and the repo is public-safe; what is left is housekeeping before the owner flips the visibility, and the flip ends the Actions minutes and releases move 4 (#56).
- **Touches:** `CLAUDE.md`, `.claude/visibility`.
- **Decided at the gate:** nothing left: the owner's answers of 2026-11-23 stand (history left as it is). The visibility flip and deleting old revisions stay the owner's.
- **Work, from #68's status list:** delete `scaffold`; scan the commit messages on `main` for private references and list the hits for the owner, rewriting none; `/claude-md-init --public-clean` on `main`, with the project section reworded for after the release (Status, pkgdown, Branches); after the flip, re-render the ecosystem registry and open move 4.

| issue | title |
|---|---|
| #68 | Going public: release, README, ecosystem row and a private-reference sweep |


## Commit-message scan (2026-12-03)

**Method:** every commit message on `origin/main` at `98d71fb` (417 commits), against the 77 private
repository names GitHub lists for the organisation, the repo's own name dropped (GitHub lists it
while it is private). Three forms, bounded as the merge gate's private-reference scan bounds them:
a GitHub URL naming the repo, `<name>#N`, and the bare name.

**Result:** no URL and no `<name>#N`. The bare-name lines went to the owner in the session report,
not here: the owner decided on 2026-11-23 to leave history as it is, and a list in this file would
publish what it lists.

**History read for scrubs:** `git log -i --grep='real-world\|residue\|neutral\|rename\|scrub\|redact\|anonymi'`
gave three commits, one of which re-pointed planning notes after local paths were taken out. Older
commits' diffs still hold those paths. The tracked tree holds none: `git grep -I -E '/Users/[a-z]|/home/[a-z]' origin/main`,
`CLAUDE.md` excluded, prints nothing. History stays as it is.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| The agent shell's `grep` is a wrapper: a recursive grep for `scaffold` missed `.github/workflows/pkgdown.yaml` and `dev/dev.R` | `command grep` (the Plan review caught the miss) |
| `gh_repo_private_names_for <owner>` hung with no output | Given no file, it reads names from stdin; run it with `< /dev/null` |
| `--public-clean` step 3b: `FileNotFoundError` for its public-settings template | A known defect in the conventions repo: the published copy the step reads from lacks the template. Read the template from the same pinned commit into a temp file and re-ran the whole block; content `{"attribution": {"sessionUrl": false}}` |
