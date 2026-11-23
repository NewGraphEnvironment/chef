# #68 Going public: release, README, ecosystem row and a private-reference sweep

**Outcome (first PR, into `scaffold`):** chef is written public-safe. `.claude/visibility` reads
`pre-public`; `CLAUDE.md` is rebuilt, its project section worded for before and after v0.1.0;
every tracked text file was swept for local paths, host and login labels, private links and
private repo names, and each hit rewritten (history kept, by the owner's decision). The README
installs from `main`, shows a pinned install and links the site's home and Reference; the site
deploys from `main` only. Issue and PR bodies were swept on GitHub: four rewritten, one comment
deleted, a second run at 0 current hits; the old revisions are listed for the owner privately.

**Not done here, owed:** Phase 4 (the v0.1.0 release PR, `scaffold` into `main`, cut by hand),
the commit-message re-scan over `main` after it, then the flip (`/claude-md-init --public-clean`
on `main`, then the owner's visibility change) and the owner's deletion of old revisions.

## Measurement

- `devtools::check()`: 0 errors, 0 warnings, 1 note (future file timestamps: unable to verify
  current time); tests, examples and the vignette ran.
- `private_refs.sh` on the branch: added 0; its 3 standing bare lines are compressed bytes in
  three tracked PDFs, accepted as noise.
- `/code-check branch`: 3 rounds, ended by enumeration (79 private repo names over every added
  line, 0 hits). Round 1: scaffold deploys end at this merge, not at v0.1.0. Round 2: round 1's
  own findings file named sweep hits beside the private list.

## Evidence

`review-plan.md`, `review-round1.md` to `review-round3.md`, `review-verdict.md` in this directory.
