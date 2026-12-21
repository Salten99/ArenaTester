# World, setting and tone: where lore text appears and the opening clip
Type: grilling
Branch: 02 World, setting and tone
Status: closed
Blocked by: World, setting and tone: earlier decisions
Needs from other branches: none
Sources: 02-breadth.md (branch 2: "Light: text only. Lore in menus, descriptions and short in-game text; no cutscenes."); 00-state/E2-world.md section 2 (opening_clip.gd); 00-state/C-data.md section 4 (free text with no reader)

## Question
Keep as built (first option): lore text appears where it does today, and the valley's opening clip stays as built (an 18-second walk with no fight).

1. Which places carry lore text in 2.0? Choose any: start menu, god and race pick screens, item and weapon descriptions, loading screen, short lines in the world, a one-time text card at the start of a run.
2. The valley's opening clip: an 18-second walk with no fight, the village burning. Keep it as it is, keep it as a text card with no camera move, or remove it? (The breadth answer says "no cutscenes".)
3. Which text is shown in game and which stays in data only (for example the notes fields that no code reads)?

## Facts it rests on
- scripts/valley/opening_clip.gd: a short clip, at most 18 seconds (LENGTH, line 10), any key skips it, then the village elder sends the player on (header lines 3-6). The user's decision is dated 2026-11-08 in the file header. (E2-world.md section 2)
- Free text with no reader: vfx_sfx_notes, combo_notes, look_notes, races.culture_inspo, notes columns and others (C-data.md section 4).
- Breadth answer for branch 2: "Light: text only" (02-breadth.md).

## Resolution
Closed 2026-12-21 (D250). "Remove it". The valley's opening clip (the 18-second walk through the burning village) is removed: the run starts straight away. Removed when the valley is built (D187).
