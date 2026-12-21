# Which looks the look prototype builds
Type: grilling
Branch: 20 Art direction and style guide
Status: closed
Blocked by: 20-01 Art direction: earlier decisions
Needs from other branches: none
Sources: 01-stage1-answers.md R2-9; plans/v2/00-state/L-paper-trail.md X5 (the look contradiction; "Needs the user (D37)"); ledger D35, D37, D38

## Question
The user decided the look is picked from a prototype: the same scene in 2-3 looks built from real free and Polyfork models (R2-9). Which 2-3 looks does the prototype (20-03) build? Earlier statements to choose from or set aside:
- Keep as built: the look the game has today (the crisp pixel look, A below)
- A: Crisp pixel graphics, 270 lines, square pixels, 48 shades, dot pattern (D35, 2026-11-09).
- B: More realistic, like an Elder Scrolls game, PS1 era (D37, undated, GodsGame HANDOFF).
- C: Stylized low-poly, like the KayKit and Polyfork models (offered in R2-9).
- D: Another look the user names.

## Facts it rests on
- D35 source: `docs/DECISIONS.md` line 362 in GodsGame, 2026-11-09 ("replaces the soft PS2 look").
- D37 source: GodsGame `HANDOFF.md` lines 41-43, undated.
- The retro filter that goes with A is on by default in code (`game/scripts/autoload/retro_look.gd:57`); see 22-02.
- Lane H section 4 and ledger contradiction X-D35/D37/D39: UNCLEAR, needs the user.

## Resolution
Closed 2026-12-20 (D223). "A: crisp pixel (today)", "B: realistic PS1 era". The look prototype (20-03, built after planning, D187) builds the same scene in two looks: A, crisp pixel as today (270 lines, square pixels, 48 shades, D35), and B, realistic PS1 era like an Elder Scrolls game (D37). Stylized low-poly (C) is not built.
