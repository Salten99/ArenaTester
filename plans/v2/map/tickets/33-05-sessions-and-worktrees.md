# Production and workflow: sessions, worktrees and branches
Type: grilling
Branch: 33 Production and workflow
Status: closed
Blocked by: Production and workflow: earlier decisions
Needs from other branches: none
Sources: 00-state/M-branches-tools.md section 3 (worktrees and dirty counts); 00-decisions-ledger.md D12; 02-breadth.md row 33 ("keep the session habits")

## Question
Are the session habits kept as they are for 2.0: one session per task, one worktree per writing session, commits after each step? Choices: keep as is, keep worktrees only for code work, or change the rule for planning files (which are written on `valley-mode`). The user chooses.
Keep as built: one session per task, one worktree per writing session, and commits after each step.

## Facts it rests on
- Worktree list: 8 agent worktrees and about 9 named worktrees; dirty entries of 1,142 and 1,836 in several (cause unchecked) (00-state/M-branches-tools.md section 3).
- Planning files are on `valley-mode` (00-plan-for-the-plan.md Part 2 H4).

## Resolution
Closed 2026-12-21 (D274). "Take all four". Session habits kept: one session per task, a worktree per writing session, commit after each step.
