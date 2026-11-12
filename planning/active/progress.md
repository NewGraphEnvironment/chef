# Progress — Pick the table engine (#1)

## Session 2026-11-12

- Synced CLAUDE.md conventions on `scaffold` (`1868973`) and pushed
- Plan-mode exploration — phases approved by user
- Created branch `1-pick-the-table-engine-render-one-long-ta` off origin/scaffold (user: issue 1 branches from scaffold, not main)
- Scaffolded PWF baseline from issue #1 with approved phases
- Next: start Phase 1
- Plan review (Plan agent) landed after the first full run; findings and dispositions in `review-plan.md`
- Phases 1–4 first landed as three commits; code-check round 1 found an 88-character URL in two
  comments whose path names a project. The branch was unpushed, so those commits were rebuilt
  from the baseline on a table without URL comments, with every run repeated (19:59–20:24Z)
  and round 1's checker fixes in. The commits below are the rebuilt ones.
- `/code-check branch` against `origin/scaffold` (the PR's base): round 1 spawned 19:51Z,
  six findings, all real (`review-round1.md`)
- Round 2 (20:27Z): six findings, two inside round 1's fixes; added the `wrap` diagnostic
  (overflow-wrap alone stops the hang, breaks ids) — `4e21a98`
- Round 3 (20:43Z): flextable lost row 197446 under rows-whole; claims scoped; wrapped-id runs
  marked unreadable after an id-join attempt produced false ids — `16f01eb`
- Round 4 (21:01Z): enumeration of ~95 claims, one wrong (gt_visible), fixed with the
  threshold comment and findings.md figures; loop ended by enumeration
