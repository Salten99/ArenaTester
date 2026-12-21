# Production and workflow: clean up the old branches and worktrees
Type: grilling
Branch: 33 Production and workflow
Status: closed
Blocked by: Production and workflow: sessions, worktrees and branches
Needs from other branches: 15-01 earlier decisions (whether the battle work in claude/festive-meitner-b5a1be is kept)
Sources: 00-plan-for-the-plan.md Part 2 H3 and D9; 00-state/M-branches-tools.md sections 1, 2 and 3; 00-state/L-paper-trail.md section 1.2

## Question
Which of the old local branches and worktrees are deleted? Nothing is deleted until the user picks from the lane M list.
Keep as built: every old branch and worktree stays until the user picks it. Candidates: `claude/destruction-council-5ebeb3` (one split commit, overtaken), `claude/festive-meitner-b5a1be` (6 unique patches, paper fights and regiments not in valley-mode), and the ancestor branches with nothing unique. The user picks per branch: delete, keep, or merge the unique patches first.

## Facts it rests on
- `claude/destruction-council-5ebeb3` has one commit not in valley-mode, d1220ee, overtaken by D22 (00-state/M-branches-tools.md section 1).
- `claude/festive-meitner-b5a1be` has 7 commits, 6 unique patches; paper fights and the "your regiments" block are not in valley-mode (00-state/M-branches-tools.md section 2; 00-state/L-paper-trail.md section 1.2).
- The dirty counts on the worktrees are unchecked (00-state/M-branches-tools.md section 3).

## Resolution
Closed 2026-12-21 (D313). "Take all six". Old branches and worktrees stay until paper fights are ported (D257); then the user picks from the list.
