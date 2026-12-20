# Progression and meta: earlier decisions
Type: grilling
Branch: 04 Progression and meta
Status: closed
Blocked by: none
Needs from other branches: none
Sources: 02-breadth.md (branch 4: "Rework. Keep levelling and gifts; decide what counts across modes; clear out or wire the unread tables"); ledger rows below; 00-state/C-data.md sections 2-4

## Question
Keep as built (first option): each ledger row stays as it is today.

Re-confirm, keep, change or drop each earlier decision about levelling, healing, gifts, and runs.

Ledger rows:
- D73 and D83: picks before a run are race and class; the build is chosen during a run. (HOLDS for the valley)
- D74: each class has one signature move (Barbarian shoulder charge, Rogue roll into stealth, Guardian parry on dodge, Lancer lunge). (HOLDS; built for the Guardian on 2026-11-17)
- D76: runs reset; deaths do not end them. (HOLDS for the valley; refined by D77)
- D77: falling wakes you at the last shrine you rested at, at full health; a fight in progress starts over. (HOLDS)
- D78: level-ups wait for a shrine; resting at a shrine offers one upgrade menu per level waiting. (HOLDS for the valley)
- D79: xp_curve_exponent 1.4 to 1.7; no healing for standing around; healing from potions (3, refilled at shrines), food drops and godly gifts. (HOLDS for the valley)
- D97: bestiary of every creature discovered across runs. (HOLDS for the valley; kills in play do not count for the bestiary on valley runs, see the counts ticket)
- D106: races and weapon classes give no stats in the arena. (HOLDS for the arena; valley race stats overtaken by the merge rule)
- D133: progression and unlocks between runs were out of the old demo. (UNCLEAR for 2.0; reopened by the 2.0 plan)

## Facts it rests on
- Level-up options are read by arena/arena.gd:500 and the valley (C-data.md section 2).
- Godly gift rows: godly_gifts 94 rows; duo_godly_gifts 20 rows (C-data.md section 2).
- Stage 2 answer for branch 4: keep levelling and gifts; decide what counts across modes; clear out or wire the unread tables.

## Resolution
Closed 2026-12-20 (D211). "Keep as built". Earlier progression decisions kept as built: D73/D83 (minus the class pick, D204), D78, D79, D97, D106; D74, D76, D77 stay overtaken; D133 is answered by 04-06.
