# Plan review of #85 (Plan agent, 2026-12-03)

Read-only review of `task_plan.md` against #85, #68 and the files. Written here by the session,
with private names put in words. Each finding's verdict follows it.

## Blocker

None. `--public-clean`'s `[skip ci]` step does nothing off the default branch (`ci_skip.sh` checks
the branch), so the PR keeps its checks. `.claude/visibility` is already tracked, so `.gitignore`
is left alone. `.Rbuildignore` already lists `^\.claude$`, and no `comms/` exists. The skill's
closing "git push" does not apply here, since a ruleset protects `main`. **Verified**, and the PR
goes through `/gh-pr-push`.

## Gap

1. chef is on the conventions repo's private-name lists (the floor and its human-word partition).
   After the flip that repo's tests fail, and public repos' scans read `chef#N` as private.
   **Taken:** owed after the flip, before move 4.
2. `.github/workflows/pkgdown.yaml:11-12` and `dev/dev.R:12-13` carry the `scaffold` history in
   comments. **Taken:** reproduced with `command grep` and added to Phase 3.
3. No `.gitignore` line for `.claude/settings.local.json`. **Declined:** outside the move's work list.
4. The push scan treats the conventions repo's name as a word to read, never refused. **Taken:** an
   explicit grep of the branch's planning additions before the push.

## Ordering

Phase 3 before Phase 4 is right. Gap 1 lands before move 4 opens. **Taken.**

## Assumption

1. "Nothing outside `CLAUDE.md` names `scaffold`" was wrong (Gap 2). Pages serves from `gh-pages`,
   so deleting `scaffold` is safe. **Corrected.**
2. The commit-scan counts in the plan are right. **Verified** by the Phase 2 scan.
3. Drop the repo's own name from the private list (it is listed while chef is private).
   **Taken:** the scan dropped it.
4. pkgdown also deploys on a published release and on a dispatch. **Taken.**
5. Status should hold on both sides of the flip: "written as public". **Taken.**

## Scope

Filing the drift-sync commit-message issue in the conventions repo is harmless, and no open issue
matches it. **Kept.** No re-sweep of issue and PR bodies; the reviewer's probe found nothing.
**Agreed.**

## Acceptance

Grep the text above the marker, not a line range. Grep the planning additions for the conventions
repo's name. Phase 1 is done: `git ls-remote --heads origin` lists `gh-pages` and `main`.
**Taken.**
