# Asset production plan: the blocked Round 3 weapon rebuild
Type: grilling
Branch: 28 Asset production plan
Status: closed
Blocked by: none
Needs from other branches: 32-02 the Sculta compiler (the Sculta decision); 09-03 Which classes stay in 2.0 and what each one is (which weapon classes and picks the game needs)
Sources: 00-state/L-paper-trail.md section 1.1 ("Round 3 weapon rebuild blocked", branches 9, 28, 32); 00-state/M-branches-tools.md section 4 (9 weapons that do not match their references, `docs/archive/sculta/review.md`)

## Question
The Round 3 weapon rebuild is blocked by the missing Sculta compiler.
Keep as built: the nine weapons that do not match their references stay as they are, and the rebuild does not start. Once branch 32 decides on the compiler, does the user want the rebuild done, dropped, or done with the Polyfork picks instead? The question states the three choices only.

## Facts it rests on
- There is no `.sculta` to `.glb` compiler in this repo; 68 `.glb` outputs already exist in `mockups/sculta/new_glb/` (00-state/F-art.md section 1 and 8).
- 9 weapons do not match their references, per `docs/archive/sculta/review.md` (00-state/M-branches-tools.md section 4).

## Resolution
Closed 2026-12-21 (D307). "Take all six". The Sculta Round 3 weapon rebuild is dropped (D248); the Polyfork picks are used instead.
