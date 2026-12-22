# Check which combat feel gaps are built, and whether the Cleave ring is gone
Type: task
Branch: 8 Core combat
Status: closed
Blocked by: none
Needs from other branches: none
Sources: L-paper-trail ticket 05 (build state unchecked; four gaps); ticket 22 (Cleave ring dropped); E1-player.md 2.4 (ring code unchecked)

## Question
Task (AFK): for each of the four combat feel gaps from ticket 05 (1 move freely, 2 hit harder, 3 lunge into hits, 4 elemental hits on every weapon), say in code whether it is built, partly built or missing, with file and line. Also check whether cleave.gd (235 lines) still has the ring code that council 2026-12-18 dropped, and list the cleave_* values in use. The user uses this list in the grilling tickets below.

## Facts it rests on
- Ticket 05 lists the four gaps as the build order (L-paper-trail ticket 05, OPEN, build state unchecked).
- cleave.gd exists; cleave_released() at player.gd:985 (E1 2.4).
- element_hit_share 0.3 (combat_tuning.gd:205) suggests gap 4 is partly built (E1 2.12, unchecked).

## Resolution
Findings accepted by the user, 2026-12-20 ("Close all"). Closed.

## Findings
(Read-only check, 2026-12-19. Ticket text: `plans/wayfinder/tickets/05-combat-feel-gaps.md`, which says all four were built 2026-11-25. Checked against code now.)

**The four gaps**
1. **Move freely: built.** `attack_move_factor` 0.7 (`game/scripts/combat/combat_tuning.gd:113`), `heavy_move_factor` 0.35 (:115), `dodge_stamina_cost` 15 (:120); used at `scripts/player/player.gd:479` (move factor by state) and `:315` (dodge gate; a dodge can start from any state except DODGE, so cancel works). Test: `test_move_freely` in `tests/test_runner.gd:23`.
2. **Hit harder: built.** `weapon_damage_mult` 1.3 (`combat_tuning.gd:197`, applied `player.gd:1024` to non-spell weapon hits); knockback `knockback_light` 5.5 (:35, was 4) and `knockback_heavy` 14.5 (:36, was 11), i.e. about x1.35; `hitstop_light` 0.055 / `hitstop_heavy` 0.12 (:8, :10); `shake_light` 0.16 / `shake_heavy` 0.45 (:26-27); `camera_kick` 0.2 (:656); `light_arc_degrees` 95 (:192); `swing_reach_bonus` 0.9 (:194). Test: `test_hit_harder` (`test_runner.gd:23`).
3. **Lunge: built for light swings only.** `_lunge_to_target()` at `player.gd:940-954` (called from the light swing at ~:936), values `hit_lunge_m` 1.6 and `hit_lunge_stop` 1.3 (`combat_tuning.gd:200-201`). I did not find a call from the heavy start (`_start_heavy`, `player.gd:957`). Ticket 05 also only says "a light swing carries you". No test with "lunge" in its name found by grep (not checked deeper).
4. **Elemental hits on every weapon: built.** `_element_hit()` at `player.gd:1057-1070` deals `element_hit_share` (0.3, `combat_tuning.gd:205`) of the hit's damage in the god's element, with the element's status when one exists (`player.gd:1067-1068`), as an ABILITY-kind hit with no launch. It returns early when the god has no element (`el == ""`) or share <= 0. No test name containing "element_hit" found by grep.

**Cleave ring: gone.** `game/scripts/combat/cleave.gd` is 235 lines. A search for "ring", "radial", "shockwave" in it finds nothing. What it does: aim a line (world slowed), release, hit enemies on the line (`release()` lines 91-111) and split cleavable props along the plane (`split()` from line ~125). The only ring-like thing in the heavy path is `ElementFx.area(element(), impact, 2.0)` in `player.gd:1019`, which is the god's heavy explosion (older, user 2026-11-08), not part of Cleave. Council 2026-12-18 decision recorded in `plans/wayfinder/tickets/22-cleave.md:18` ("drops the ring").

**cleave_* values in use** (all in `combat_tuning.gd`; `combat_tuning.tres` has no overrides for any cleave_ name, so these defaults apply):
| value | default | line | read at |
|---|---|---|---|
| cleave_aim_scale | 0.05 | 171 | cleave.gd:50 |
| cleave_freeze | 0.1 | 173 | cleave.gd:103, 111 |
| cleave_reach | 9.0 | 175 | cleave.gd:72, 106, 116 |
| cleave_width | 1.2 | 176 | cleave.gd:106, 108 |
| cleave_damage_mult | 2.5 | 178 | cleave.gd:110 |
| cleave_tilt_per_px | 0.25 | 180 | cleave.gd:61 |
| cleave_half_life | 8.0 | 182 | cleave.gd:197 |
| cleave_glow | Color(1, 0.55, 0.15) | 183 | cleave.gd:33, 227 |
Other constants in cleave.gd: `CLASSES := ["Blade","Twin","Heavy"]`, `MAX_HALVES := 6` (lines 10-11). `Cleave.usable()` reads the weapon's `weapon_class` text (line 43-44). Player side: `cleave_released()` at `player.gd:985`.
