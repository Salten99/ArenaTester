# Races and the player's look: earlier decisions
Type: grilling
Branch: 12 Races and the player's look
Status: closed
Blocked by: none
Needs from other branches: none
Sources: plans/v2/00-decisions-ledger.md D4, D29, D30, D37, D72, D73, D83, D102, D106, D110; plans/v2/00-state/E1-player.md section 9 (elemental avatar); plans/wayfinder/tickets/08-elemental-avatars.md; plans/v2/00-state/C-data.md (races); plans/v2/02-breadth.md row 12

## Question
Keep as built (first option): each decision stays as the ledger says today.

Each earlier decision about races and the look of the player is listed below with its source. Keep, change or drop each one.

Decisions to re-confirm:
- Race active skills are dropped (D4, HOLDS).
- The dwarf is the only race you can start as (D72, for the valley build).
- Same four classes for every race; only the models change (D102).
- Races give no stats in the arena (D106, the arena rule).
- Four races set aside: owl, elephant, dragon, fennec (D110).
- Two picks on the start screen, race and class, in the valley (D73, D83). The arena has no race pick.
- Elemental avatar: a human-shaped body made of the element, on the shared body and rig; the element shows through a skin shader and the aura particles; the glowing head ball stays (plans/wayfinder/tickets/08-elemental-avatars.md, resolved 2026-11-24).
- Grown-up people, realistic proportions, replacing the compact look (D30). Its status is overtaken for the look, and the 2.0 look is in branch 20.

## Facts it rests on
- The avatar's body and rig are the user's player_body.glb on the KayKit Rig_Medium skeleton (ticket 08).
- START_RACE is "dwarf" and PLAYABLE_RACES is ["dwarf"] (plans/v2/00-state/C-data.md; game/scripts/flow/run_director.gd:205).
- Race stat columns are shown on the start screen only, never applied (C-data.md item 2).

## Resolution
Closed 2026-12-20 (D194). "Keep as built". Earlier race and look decisions kept as built: D4, D72, D102, D106, D110, D73/D83 and the elemental avatar (ticket 08) hold; D30 stays overtaken (the 2.0 look is branch 20's).
