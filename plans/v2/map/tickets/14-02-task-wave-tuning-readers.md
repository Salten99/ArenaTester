# Wave tuning: check the readers and the stall path
Type: task
Branch: 14 Waves, encounters and bosses
Status: closed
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
Findings accepted by the user, 2026-12-20 ("Close all"). Closed.
(empty until closed; the reader table and the stall answer go here)

## Findings
(Read-only check, 2026-12-19. No Godot run, no edits. Line numbers in `game/scripts/...` unless noted.)

**1. Does a reserve token keep growing while a wave is stalled? Yes, with one condition.**
- The ramp: `EndlessArena._physics_process` (`arena/endless_arena.gd:581-589`) adds `_wave_time += delta` only while `waves.running`; at `wave_ramp_every` (12 s) it subtracts 12 and appends one token to `waves.reserve` (the roster's `basic`, or `basic_alt` on a 50% chance). There is no cap and no check of how many are alive or in reserve. `_wave_time` resets to 0 only when a new wave starts (`_on_wave_started`, `:629`). While the wave is cleared and waiting (`waves.running` false, the `wave_gap` pause) it does not tick.
- The drain: `WaveDirector._physics_process` (`arena/wave_director.gd:141-153`), every 0.25 s, spawns up to `REINFORCE_PER_CHECK` (3, `:15`) tokens from `reserve` while fewer than `battle_size` are alive; in the endless arena `battle_size` is `ON_FIELD` = 8 (`endless_arena.gd:41, 153`), not the tuning's 35.
- So: if fewer than 8 foes are alive, a new token is pulled out within a quarter second, so reserve stays near 0 and the alive count rises toward 8. If 8 or more foes stay alive (for example ones that cannot be killed or reached), nothing is drained and the reserve grows by one every 12 s (5 a minute) without limit. Either way the wave cannot clear while any token is in reserve: `left += reserve.size()` (`wave_director.gd:154`) and the clear needs `left <= 0` in the arena (non-last wave: `floori(_wave_size * overlap)` with `overlap` = 0.0 on the endless arena, `wave_director.gd:220`; the last wave also 0). I found no timeout or stuck-enemy recovery in these two files (the enemy unstuck code at `enemy.gd:~1195` is separate and not examined).
- Matches N row SCALE-8 (one token per 12 s).

**2. Wave tuning values and their readers (by literal name; defaults in `scripts/combat/combat_tuning.gd`; `tuning/combat_tuning.tres` sets none of these names):**
| value (default, line) | read by |
|---|---|
| `wave_count_mult` 3.3 (:837) | `arena/endless_arena.gd:99` (wave size = ceil((START_SIZE 4 + GROWTH 1 x index) x mult)); tests `tests_arena.gd:513`, `tests_regressions.gd:367` (a saved/restored list) |
| `wave_gap` 5.0 (:841) | `endless_arena.gd:203` and `:651` (timer before the next wave); tests `tests_arena.gd:544`, `tests/valley/valley_runner.gd:581` |
| `wave_health_mult` 0.8 (:834) | `endless_arena.gd:158` (hit damage per unit); test `tests_arena.gd:541` |
| `wave_ramp_every` 12.0 (:839) | `endless_arena.gd:587-588`; test `tests_regressions.gd:458-459` |
| `battle_size` 35 (:635) | `arena/arena.gd:420` (`_one_battle`, the valley fight setup); `wave_director.gd:153` as the fallback when the director's own `battle_size` is 0 (the endless arena sets its own 8, so 35 is not used there); the director resets to 0 at `:256`; tests `valley_runner.gd:416, 907` |
| `wave_count` 3 (:1141) | `world/encounter_system.gd:55, 59` (valley fights); test `valley_runner.gd:898` |
| `wave_growth` 1.5 (:1144) | `encounter_system.gd:56, 61`; test `valley_runner.gd:901` |
| `first_wave_min` 4 (:1148) / `first_wave_max` 12 (:1151) | `encounter_system.gd:57`; test `valley_runner.gd:900` |
| `max_wave_size` 28 (:1136) | `encounter_system.gd:61` |
| `wave_sizes` [8,14,22,30,40] (:1161) | `arena/arena.gd:528` only: `index + 1 >= wave_sizes.size()` decides victory in `Arena._on_wave_cleared` (the non-encounter branch, `arena.gd:521-533`). The endless arena overrides `_on_wave_cleared` (`endless_arena.gd:641`), so this line does not run in Play or Test. Only its size is read, never the numbers inside |
| `wave_overlap` 0.25 (:1132) | `arena/arena.gd:383` (sets `waves.overlap` for a valley fight); the endless arena leaves `overlap` at 0.0 |
| `final_battle_on_field` 500 (:1120) | `valley/valley.gd:658, 670-672` (valley final battle) |
No value in the list is without a reader. Which ones the endless arena (Play/Test) actually uses: `wave_count_mult`, `wave_gap`, `wave_health_mult`, `wave_ramp_every` (plus the 8 `ON_FIELD` constant instead of `battle_size`). The other eight are read only by valley/encounter code (`encounter_system.gd`, `arena.gd` encounter path, `valley.gd`) or, for `wave_sizes`, by a branch the endless arena overrides.
Related, not asked: the other pacing values `time_between_waves` (2.0, `combat_tuning.gd:1164`) are used by `arena.gd` in the valley path; `boss_when_left` at `wave_director.gd:157`.
