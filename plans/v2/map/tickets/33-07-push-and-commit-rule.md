# Production and workflow: when to push
Type: grilling
Branch: 33 Production and workflow
Status: closed
Blocked by: Production and workflow: earlier decisions
Needs from other branches: none
Sources: 00-state/L-paper-trail.md section 4 row X1 (origin/valley-mode is 0ec2280, local is 8fdcb77); 00-plan-for-the-plan.md Part 2 H1 and Part 6 (the open question: whether to push after every planning step); 00-state/STATE.md section 5

## Question
When does `valley-mode` get pushed to GitHub: after every planning step, after every ten closed tickets, or only at milestones? Current state: the plan says the backup push is done, but the remote branch is at an older commit than the local branch. The user decides the rule. The push itself is not part of this ticket.

## Facts it rests on
- `origin/valley-mode` is at 0ec2280; local valley-mode is at 8fdcb77 (00-state/L-paper-trail.md section 4, X1).
- D7 (push as backup) is recorded; the remote does not yet match (00-decisions-ledger.md row D7).

## Resolution
Closed 2026-12-21 (D275). "Take all four". valley-mode is pushed to GitHub at every map check (about every 10 closed tickets).
