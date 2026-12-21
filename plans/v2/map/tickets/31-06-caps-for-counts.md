# Performance budgets: caps for damage numbers, blood and effects
Type: grilling
Branch: 31 Performance budgets
Status: closed
Blocked by: Performance budgets: a frame budget for each mode
Needs from other branches: 23-03 Placeholder effects: which are replaced first (effect rules (what each effect is)); 18-21 Destruction bench: measured budget (destruction piece count limits)
Sources: 00-state/N-bugs.md SCALE-1, SCALE-2 and Questions for the user item 1 ("is a cap wanted, and what cap"); 00-state/L-paper-trail.md section 2 row 40 (effect warm-up) and row 27 (particle pools)

## Question
Which caps does 2.0 set, and at what numbers? Items: damage numbers on screen (one Label3D and tween per hit, no cap today); blood particles, stains and raycasts per hit (no budget); effect pools; destruction piece count. The user gives each cap number. Claude does not guess the numbers (D144: the user tunes them).

## Facts it rests on
- One Label3D and tween per hit, no cap (`combat/vfx.gd:54`, called from `autoload/combat.gd:162`) (00-state/N-bugs.md SCALE-1, CONFIRMED).
- Blood has per-hit particles, stains and raycasts with no budget (`combat/vfx.gd:78-156`; not re-read in full) (00-state/N-bugs.md SCALE-2, UNCHECKED).
- D144: the user tunes numbers after Claude guesses blanks (00-decisions-ledger.md section 8, row D144).

## Resolution
Closed 2026-12-21 (D468), PROVISIONAL: revisit once its prototype or recording exists (D187). "Take all thirteen". Claude sets starting caps for damage numbers, blood, effects and destruction pieces; the user tunes them (D144).
