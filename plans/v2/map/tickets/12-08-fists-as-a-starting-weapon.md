# Fists as a starting weapon
Type: grilling
Branch: 12 Races and the player's look
Status: closed (duplicate)
Blocked by: none
Needs from other branches: 09-06 Fists and the starting kit (the starting weapon list and weapon classes)
Sources: plans/v2/00-state/L-paper-trail.md row 40 (HANDOFF.md open question: fists in the valley starting pick); plans/v2/00-state/C-data.md (weapons table, fists row)

## Question
Keep as built (first option): the starting pick stays as the code does it today (09-06 checks it).

Should fists be one of the choices in the starting weapon pick? Choose:
- yes, fists stay in the starting pick;
- no, fists leave the starting pick (the row stays in the data, or is removed).

## Facts it rests on
- The weapons table has a fists row, GameData.FISTS (game/scripts/autoload/game_data.gd:37) (C-data.md).
- The starting pick reads weapon_options(), which returns every non-sidearm weapon unless a filter drops it; whether a filter drops fists is unchecked (C-data.md section 3).
- Race rows leave weapon_options blank, so no race restricts weapons (C-data.md).

## Resolution
Same question as 09-06 Fists and the starting kit, which holds it. (main session review, 2026-12-19)
