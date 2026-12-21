# Production and workflow: when valley-mode merges into main
Type: grilling
Branch: 33 Production and workflow
Status: closed
Blocked by: Production and workflow: 2.0 milestones
Needs from other branches: none
Sources: 01-brief.md "Limits" (planning stays on `valley-mode`, which merges into `main` when planning ends, right before building); 00-plan-for-the-plan.md Part 2 H4; 00-decisions-ledger.md D1

## Question
When does `valley-mode` merge into `main`: when planning ends (the brief's rule), or at a set milestone? The brief says it merges right before building. Question: confirm that rule, or set a different point (for example, after the first map is built).

## Facts it rests on
- The brief sets the merge point (01-brief.md "Limits").
- `main` is 18 commits behind `valley-mode` and has nothing unique (00-state/M-branches-tools.md section 1).

## Resolution
Closed 2026-12-21 (D477), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all thirteen". valley-mode merges into main right before building starts.
Reopened 2026-12-19: R2-7 tied the merge to "when planning ends, right before building", but building now starts piece by piece (D159). When does valley-mode merge into main?

Earlier note: Decided by the user in Stage 1 (R2-7, 01-stage1-answers.md): valley-mode merges into main when planning ends, right before 2.0 building starts. (main session review, 2026-12-19)
