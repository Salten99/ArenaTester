# Wave tuning: check the readers and the stall path
Type: task
Branch: 14 Waves, encounters and bosses
Status: open
Blocked by: none
Needs from other branches: none
Sources: 00-state/E2-world.md section 2 and section 12 (unchecked list); 00-state/N-bugs.md row SCALE-8 (UNCHECKED)

## Question
Read-only check (no Godot run, no edits). Record in Resolution:
1. Does a reserve token keep growing while a wave is stalled (N row SCALE-8: one token per 12 s)? Read `scripts/arena/endless_arena.gd` lines 582-651 (the ramp and the wave gap) and `scripts/arena/wave_director.gd` (the reserve and `REINFORCE_PER_CHECK`, line 15).
2. For each wave tuning value, list which code reads it by literal name: `wave_count_mult`, `wave_gap`, `wave_health_mult`, `wave_ramp_every`, `battle_size`, `wave_count`, `wave_growth`, `first_wave_min`, `first_wave_max`, `max_wave_size`, `wave_sizes`, `wave_overlap`, `final_battle_on_field`. Mark any with no reader as having no reader.

## Facts it rests on
- Arena count: `ceil((START_SIZE + GROWTH x index) x wave_count_mult)` with `wave_count_mult := 3.3` (`combat_tuning.gd:837`). Wave 1 = 14, wave 2 = 17 (E2 section 2).
- Reinforcements: `wave_ramp_every := 12.0` (`combat_tuning.gd:839`); `REINFORCE_PER_CHECK := 3` per quarter second (`wave_director.gd:15`); `wave_gap := 5.0` (`combat_tuning.gd:841`) (E2 section 2).
- Valley encounter tuning values (`encounter_system.gd` and `combat_tuning.gd:1120-1161`). Whether `wave_sizes` is read at all is unchecked (E2 section 2).

## Resolution
(empty until closed; the reader table and the stall answer go here)
