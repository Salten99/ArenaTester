# Valley fight shape
Type: grilling
Branch: 14 Waves, encounters and bosses
Status: closed
Blocked by: Waves, encounters and bosses: earlier decisions; Wave tuning: check the readers and the stall path; Encounter families and their modes
Needs from other branches: none
Sources: 00-state/E2-world.md section 2 (`encounter_system.gd:16-56`); 00-decisions-ledger.md D89; 00-state/N-bugs.md row B1

## Question
What shape does a valley fight take in 2.0: how many waves, how each wave grows, how large the largest wave is, and whether a mini boss ends it? The choices are: Keep as built: the 3-wave shape with 1.5 growth, as the code runs it today; keep the 3-wave shape with a 1.5 growth; use the listed wave sizes instead of a growth factor; keep both and say which is read; or other.

## Facts it rests on
- `wave_count := 3` (`combat_tuning.gd:1141`); `wave_growth := 1.5` (`1144`); first wave 4 to 12 (`first_wave_min` and `first_wave_max`, `1148` and `1151`); `max_wave_size := 28` (`1136`); `wave_overlap := 0.25` (`1132`); `final_battle_on_field := 500` (`1120`) (E2 section 2).
- `wave_sizes [8, 14, 22, 30, 40]` (`1161`). Whether any code reads it is unchecked (E2 section 2; the reader task answers it).
- D89 (ledger): 3 waves, each 1.5 times the one before, then a mini boss. Status UNCLEAR for 2.0.

## Resolution
Closed 2026-12-21 (D256). "Keep as built". Valley fight shape kept as built: 3 waves, each 1.5 times the last (first 4-12, largest 28), then a mini boss (D89 holds); Play keeps its wave_sizes list for its wave count.
