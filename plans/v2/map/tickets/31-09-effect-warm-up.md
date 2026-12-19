# Performance budgets: effect warm-up
Type: task
Branch: 31 Performance budgets
Status: closed (duplicate)
Blocked by: none
Needs from other branches: 23-03 Placeholder effects: which are replaced first (which effects 2.0 keeps)
Sources: 00-state/L-paper-trail.md section 2 row 40 ("effect warm-up", open, branch 31); 00-state/L-paper-trail.md row 27 (particle pools)

## Question
Measure whether the first use of an effect causes a hitch (shader compile or first mesh build), and by how much. Output: a list of effects with a first-use cost. The question of whether to warm them up up front is for the user after the numbers.

## Facts it rests on
- Old ticket 40 is open (00-state/L-paper-trail.md section 2 row 40).
- Effects build a new mesh on each call for some effects (00-state/N-bugs.md SCALE-3, UNCHECKED).

## Resolution
Same task as 23-09 Warm up every effect while the arena loads, which holds it. (main session review, 2026-12-19)
