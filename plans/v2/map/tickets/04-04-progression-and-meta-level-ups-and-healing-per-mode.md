# Progression and meta: level-ups and healing per mode
Type: grilling
Branch: 04 Progression and meta
Status: closed
Blocked by: Modes and flow: which modes stay and what happens to the rest
Needs from other branches: 17-14 Valley mode content: shrines in 2.0, valley only or any mode (whether shrines exist in 2.0, valley-only or in any mode)
Sources: ledger D77, D78, D79; 00-state/C-data.md section 2 (level_up_options read by arena/arena.gd:500); 00-state/D-modes.md section 4 (arena modes end with Try again)

## Question
Keep as built (first option): level-ups wait for a shrine in the valley, and each mode heals as it does today.

Where does a player level up and heal in each mode?
1. Level-ups: wait for a shrine (D78, valley); or happen at once in every mode; or happen at a set point in each mode. Choose one per mode.
2. Healing: potions (3, refilled at shrines), food drops, godly gifts (D79). Which of these apply in Play and Field Battle? Choose per mode.
3. The xp curve (D79: exponent 1.4 to 1.7). Keep the valley's curve for 2.0, or set one curve for every mode. Choose.

## Facts it rests on
- D78 and D79 (ledger): valley rules, HOLDS for the valley build.
- Arena reads level_up_options at arena/arena.gd:500 (C-data.md section 2). Whether the arena has shrines or potions is unchecked here.
- Potion key H is bound but nothing handles it (E1-player.md section 2).

## Resolution
Closed 2026-12-20 (D215). "Keep as built". Level-ups and healing per mode, kept as built: the valley waits for a shrine and heals with potions (3, refilled at shrines), food and godly gifts; Play and Field Battle level up at once (the upgrade menu on the spot) and Play drops a health orb after each wave; one XP curve (exponent 1.4-1.7) for every mode.
