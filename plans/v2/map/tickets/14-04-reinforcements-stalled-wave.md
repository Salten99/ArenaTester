# Reinforcements while a wave stalls
Type: grilling
Branch: 14 Waves, encounters and bosses
Status: closed
Blocked by: Waves, encounters and bosses: earlier decisions; Wave tuning: check the readers and the stall path
Needs from other branches: none
Sources: 00-state/N-bugs.md row SCALE-8 (UNCHECKED); 00-state/E2-world.md section 2

## Question
While a wave stalls (its enemies are not reaching the player), what should the timed reinforcements do? The choices are: Keep as built: one reserve token every 12 s, as the code adds it today; keep adding one reserve token every 12 s; stop adding while the wave is stalled; cap the reserve; or other.

## Facts it rests on
- Every `wave_ramp_every` (12.0 s) of one wave, one basic or basic_alt joins the reserve, with a 50% chance (`endless_arena.gd:587-591`, `RunRng.chance(50)`) (E2 section 2).
- The ramp runs on physics ticks since fix eabcdda (N row A19b-3).
- SCALE-8 says the reserve grows one token per 12 s while a wave stalls. Not re-read today; the task ticket checks it (N row SCALE-8).
- `battle_size := 35` is the number on the field; the rest wait in the reserve (E2 section 2).

## Resolution
Closed 2026-12-21 (D255). "Cap the reserve". Play's stalled-wave reserve keeps growing (one token per 12 s, 50% chance) up to a cap in combat_tuning.tres that the user tunes.
