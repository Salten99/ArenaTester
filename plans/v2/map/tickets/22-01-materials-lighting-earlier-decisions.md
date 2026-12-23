# Materials, shaders, lighting and atmosphere: earlier decisions
Type: grilling
Branch: 22 Materials, shaders, lighting and atmosphere
Status: closed
Blocked by: none
Needs from other branches: none
Sources: TICKET-RULES rule 1; ledger D35, D37, D39, D40; ticket 26 council decision (2026-12-18); ticket 11 resolution (2026-12-18)

## Question
Each earlier decision in this branch, with its date. For each: keep, change or drop.
- D35 Crisp pixel graphics: 3D drawn at 270 lines, square pixels, 48 shades, light dot pattern (2026-11-09). See 20-02 for the look.
- D37 Target look realistic, PS1 era (undated). See 20-02.
- D39 The valley's retro screen filter: O toggles it; the arena dropped it (2026-12-18 and 2026-11-09). See 22-02.
- D40 Warm grade is a target, studied from Small Magic (2026-12-18; recorded as UNCLEAR in the ledger).
- Ticket 26 council decision (2026-12-18): WorldEnvironment first (sun, fog, glow, tonemap, colour adjustments); a custom tone-curve pass only if the look falls short. Keep?
- Ticket 11 resolution (2026-12-18): the style is a warm grade with each god's element colours, and gold and indigo for Cleave. Keep?

## Facts it rests on
- Ledger rows in `plans/v2/00-decisions-ledger.md` section 3.
- `plans/wayfinder/tickets/26-warm-grade.md` and `11-effects-style.md`, resolution text.

## Resolution
Closed 2026-12-21 (D231). "Keep as built". Earlier lighting decisions kept as built: D39, D40, WorldEnvironment first with a custom tone pass only if needed, a warm grade with each god's colours (gold and indigo for Cleave); D35 and D37 go to the look prototype (D223).
