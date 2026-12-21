# Performance budgets: physics interpolation
Type: prototype
Branch: 31 Performance budgets
Status: closed
Blocked by: none
Needs from other branches: 06-01 earlier decisions (movement feel the change must keep)
Sources: 00-state/L-paper-trail.md section 2 row 41 ("physics interpolation", open, branch 31); 00-state/N-bugs.md A19b-3 (wave ramp moved to physics ticks)

## Question
Does 2.0 use physics interpolation, so movement looks smooth at a higher frame rate than the physics tick? Choices: use it, do not use it, or try it in a prototype scene and decide from the look. The prototype shows the choice; the user decides.

## Facts it rests on
- Old ticket 41 is open and sits in branch 31 (00-state/L-paper-trail.md section 2).
- The wave ramp runs on physics ticks, so seeded runs match across frame rates (00-state/N-bugs.md A19b-3, FIXED eabcdda).

## Resolution
Closed 2026-12-21 (D469), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all thirteen". Physics interpolation is tried in a prototype scene at build start.
