# Production and workflow: earlier decisions
Type: grilling
Branch: 33 Production and workflow
Status: closed
Blocked by: none
Needs from other branches: none
Sources: 00-decisions-ledger.md section 9 (D7-D10, D12, D150-D153) and D11, D14; 02-breadth.md row 33

## Question
Go through each earlier decision about how work is run. Keep, change or drop each:
- D7: push `valley-mode` to GitHub as a backup, no merge.
- D8: CLAUDE.md is rewritten after Stage 0.
- D9: old branches are cleaned up after Stage 0 checks; the user picks from the list; nothing deleted before.
- D10: planning rules (no assumptions, multiple-choice questions with an Other box, no design or balance call by Claude).
- D11: no gameplay decisions during code-fix work.
- D12: multi-part requests run as parallel sessions, each writing session in its own worktree.
- D14: commit after each working step.
- D150-D153: the 2.0 plan approval, Stage 0 start, the user's play timing, and planning files written only under `plans/v2/`, each committed after each step.

## Facts it rests on
- Rows listed above in 00-decisions-ledger.md section 9 and 1 to 2.
- 2.0 has no milestones yet (02-breadth.md row 33; the Stage 2 question text).

## Resolution
Closed 2026-12-21 (D241). "Keep as built". Earlier workflow decisions kept as built: D7, D8, D9, D10, D11, D12, D14, D150-D153.
