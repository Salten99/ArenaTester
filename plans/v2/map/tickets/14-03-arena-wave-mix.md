# Arena wave mix and count
Type: grilling
Branch: 14 Waves, encounters and bosses
Status: closed
Blocked by: Waves, encounters and bosses: earlier decisions; Wave tuning: check the readers and the stall path
Needs from other branches: 13-03 Enemy roles in a fight (the enemy roles that fill each slot)
Sources: 02-breadth.md (14: retune the mix); 00-state/E2-world.md section 2; 00-state/N-bugs.md row B1

## Question
Which parts of the arena wave mix does 2.0 change, and to what? The user's breadth answer asks for a retune. B1 kept today's mix on 2026-12-18, so this ticket asks for the new numbers, not a yes or no to the old ones. The parts the user can choose from are: Keep as built: the arena wave mix as the code runs it today; the count formula; the slot rules (shooter, caster, tough, brute, darter, shield, basic); how often a Large unit comes (every 4th wave today); and how often a boss comes (every 5th wave today).

## Facts it rests on
- D175 (2026-12-20): B1, today's wave mix, is reopened; it is the starting point of this retune.
- Count: `ceil((START_SIZE + GROWTH x index) x wave_count_mult)` with `START_SIZE := 4`, `GROWTH := 1`, `wave_count_mult := 3.3` (E2 section 2; `endless_arena.gd:9-53`, `combat_tuning.gd:837`).
- Slot rules (`endless_arena.gd:97-123`): every third enemy shoots (`i % 3 == 2`); caster from wave index 2; tough from index 3; brute from index 1 (`i % 6 == 3`); darter from index 1 (`i % 4 == 3`); shield from index 1 (`i % 4 == 1`); rest basic or basic_alt (E2 section 2).
- Large every 4th wave (`LARGE_EVERY := 4`, `endless_arena.gd:26`); `horde_troll` on every second Large. Boss every 5th wave (`BOSS_EVERY := 5`, `endless_arena.gd:31`) (E2 section 2).
- B1: today's mix kept on 2026-12-18 (N row B1). The baseline table matches the code for waves 1 and 2 only (E2 section 2).

## Resolution
Closed 2026-12-20 (D182). "Tune it after playing" for all three parts. Arena wave mix: today's count formula (14, 17, 20 ...), slot rules, Large every 4th wave and boss every 5th are the starting point; the user retunes them after playtesting the built Play piece. Building Play moves the slot rules, LARGE_EVERY and BOSS_EVERY into combat_tuning.tres so they can be tuned in the Inspector (project rule: feel numbers in the tuning file).
