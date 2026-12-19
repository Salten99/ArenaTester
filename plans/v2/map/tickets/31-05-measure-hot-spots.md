# Performance budgets: measure the known per-frame hot spots
Type: task
Branch: 31 Performance budgets
Status: open
Blocked by: none
Needs from other branches: none
Sources: 00-state/N-bugs.md rows SCALE-3, SCALE-5, SCALE-6 (UNCHECKED: allocation per call and per frame); 00-state/N-bugs.md "Unchecked list"

## Question
Measure the three known allocation and lookup hot spots and report the cost per frame: the ring, burst, bolt, blood and blood-pool mesh builds in `combat/vfx.gd`; the `_snake_tube` arrays during Ice Snake; the `find_bone("upperarm.l")` call per frame per model. Output is numbers, not a fix.

## Facts it rests on
- SCALE-3 build a new mesh each call; SCALE-5 about 2,300 arrays per frame during Ice Snake; SCALE-6 a bone lookup per frame per model (00-state/N-bugs.md; all UNCHECKED).
- Headless frame tests exist for 40 enemies and field battles (00-state/I-performance.md).

## Resolution
(empty until closed)
