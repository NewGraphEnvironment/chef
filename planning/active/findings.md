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


## Errors Encountered

| Error | Resolution |
|-------|------------|
