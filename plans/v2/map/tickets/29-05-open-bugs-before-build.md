# Code architecture and health: which open bugs are fixed before building
Type: grilling
Branch: 29 Code architecture and health
Status: closed
Blocked by: Code architecture and health: earlier decisions
Needs from other branches: 11-02 Statuses of the shelved gods: drop or park (status rules for shelved gods); 30-02 define a major bug (the definition of a major bug)
Sources: 00-state/N-bugs.md "The open pure bugs" (summary) and the table rows SCALE-1, SCALE-2, SCALE-3, SCALE-5, SCALE-6, SCALE-8, TEST-1, TEST-2, TEST-3, BL-1, RISK-1, RISK-4, B11, B14b; 00-state/L-paper-trail.md section 3

## Question
Which open bugs are fixed as code work before a piece is built (D159), and which wait for the system they sit in? The open pure bugs are listed in 00-state/N-bugs.md. The question states the choice per bug: fix now, or fix with its branch. Bugs on the design side (for example SCALE-1 and SCALE-2 caps) are not in this ticket; they go to branch 23.

## Facts it rests on
- Open pure bugs: SCALE-1, SCALE-2, SCALE-3, SCALE-5, SCALE-6, SCALE-8, TEST-1, TEST-2, TEST-3, BL-1, plus latent RISK-1, RISK-4, B11, B14b (00-state/N-bugs.md summary).
- SCALE-2, SCALE-3, SCALE-5, SCALE-6, SCALE-7 and SCALE-8 are UNCHECKED: not re-read (00-state/N-bugs.md "Unchecked list").
- Audit fixes already in place: 6c4b096, eabcdda, cdc94fc, 9849baa (00-state/N-bugs.md notes).

## Resolution
Closed 2026-12-21 (D463), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all eleven". Open bugs are fixed with the system they sit in.
